import 'package:aura_deck/core/models/item_model.dart';
import 'package:aura_deck/core/providers/app_providers.dart';
import 'package:aura_deck/features/binder/data/mock_binder_repository.dart';
import 'package:aura_deck/features/binder/data/repositories/binder_repository.dart';
import 'package:aura_deck/features/catalog/data/catalog_repository.dart';
import 'package:aura_deck/features/catalog/providers/scan_history_provider.dart';
import 'package:aura_deck/features/catalog/providers/scan_queue_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  CatalogResult makeCard(String id, String name, double price) => CatalogResult(
    externalId: id,
    name: name,
    imageUrl: 'https://example.com/$id.png',
    collectionCode: 'magic',
    sourceType: 'api_scryfall',
    metadata: const {'oracle_text': 'Draw a card.'},
    estimatedPrice: price,
  );

  test('ScanHistoryNotifier mantiene ring buffer de 50 y persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(scanHistoryProvider.notifier);
    for (var i = 1; i <= 52; i++) {
      notifier.recordScan(makeCard('c$i', 'Card $i', 1.5));
    }

    final history = container.read(scanHistoryProvider);
    expect(history.length, maxScanHistoryEntries);
    expect(history.first.externalId, 'c52');
    expect(history.last.externalId, 'c3');

    notifier.saveTranslation(0, 'Roba una carta.');
    expect(
      container.read(scanHistoryProvider).first.translatedText,
      'Roba una carta.',
    );

    final restored = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(restored.dispose);
    expect(restored.read(scanHistoryProvider).length, maxScanHistoryEntries);
  });

  test('ScanQueueNotifier aplica cooldown de 1.8s y persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    final notifier = container.read(scanQueueProvider.notifier);
    final t0 = DateTime(2026, 1, 1, 12, 0, 0);
    final card = makeCard('sol_ring', 'Sol Ring', 2.0);

    expect(notifier.enqueue(card, now: t0), isTrue);
    expect(
      notifier.enqueue(card, now: t0.add(const Duration(milliseconds: 900))),
      isFalse,
    );
    expect(
      notifier.enqueue(card, now: t0.add(const Duration(milliseconds: 2000))),
      isTrue,
    );

    final state = container.read(scanQueueProvider);
    expect(state.totalCount, 2);
    expect(state.totalEstimatedUsd, closeTo(4.0, 0.001));
  });

  test('MockBinderRepository.insertItemsBatch asigna posiciones libres y es atomico', () async {
    final repo = MockBinderRepository();
    final binder = await repo.createBinder(
      title: 'Lote Magic',
      family: 'cards',
      collectionCode: 'magic',
      isPublic: false,
      maxSlots: 3,
    );

    final two = List.generate(
      2,
      (i) => ItemModel(
        id: 'batch-$i',
        binderId: binder.id,
        userId: binder.userId,
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'ext-$i',
        name: 'Card $i',
        imageUrl: 'https://example.com/$i.png',
        isFoil: false,
        condition: 'NM',
        estimatedPrice: 1.0,
        positionIndex: 0,
        metadata: const {},
        createdAt: DateTime.now().toUtc(),
      ),
    );

    final inserted = await repo.insertItemsBatch(
      binderId: binder.id,
      items: two,
    );
    expect(inserted.map((e) => e.positionIndex).toList(), [0, 1]);

    final overflow = List.generate(
      binder.maxSlots,
      (i) => ItemModel(
        id: 'overflow-$i',
        binderId: binder.id,
        userId: binder.userId,
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'ov-$i',
        name: 'Overflow $i',
        imageUrl: 'https://example.com/$i.png',
        isFoil: false,
        condition: 'NM',
        estimatedPrice: 1.0,
        positionIndex: 0,
        metadata: const {},
        createdAt: DateTime.now().toUtc(),
      ),
    );

    await expectLater(
      repo.insertItemsBatch(binderId: binder.id, items: overflow),
      throwsA(isA<BinderCapacityException>()),
    );
    expect((await repo.getItems(binder.id)).length, 2);
  });
}
