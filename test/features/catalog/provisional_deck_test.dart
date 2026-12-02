import 'package:aura_deck/core/models/binder_model.dart';
import 'package:aura_deck/core/models/deck_model.dart';
import 'package:aura_deck/core/models/item_model.dart';
import 'package:aura_deck/core/providers/app_providers.dart';
import 'package:aura_deck/features/auth/data/mock_auth_repository.dart';
import 'package:aura_deck/features/auth/providers/auth_providers.dart';
import 'package:aura_deck/features/binder/data/mock_binder_repository.dart';
import 'package:aura_deck/features/binder/data/repositories/binder_repository.dart';
import 'package:aura_deck/features/binder/domain/binder_slot_helper.dart';
import 'package:aura_deck/features/binder/providers/binder_providers.dart';
import 'package:aura_deck/features/catalog/data/catalog_repository.dart';
import 'package:aura_deck/features/catalog/providers/provisional_deck_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  CatalogResult makeCard(
    String name,
    double price, {
    String collectionCode = 'magic',
    String sourceType = 'api_scryfall',
    bool foilHint = false,
  }) => CatalogResult(
    externalId: name.toLowerCase().replaceAll(' ', '_'),
    name: name,
    imageUrl: 'https://example.com/$name.png',
    collectionCode: collectionCode,
    sourceType: sourceType,
    metadata: {if (foilHint) 'foil_hint': true},
    estimatedPrice: price,
  );

  test('ProvisionalDeckController agrega, acumula, actualiza y limpia', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final notifier = container.read(provisionalDeckProvider.notifier);
    notifier.setTitle('Mi Commander');
    notifier.setGameType('magic');

    notifier.addScannedCard(makeCard('Sol Ring', 2.5));
    notifier.addScannedCard(makeCard('Sol Ring', 2.5));
    notifier.addScannedCard(makeCard('Lightning Bolt', 1.25));

    var state = container.read(provisionalDeckProvider);
    expect(state.title, 'Mi Commander');
    expect(state.entries.length, 2);
    expect(state.totalCards, 3);
    expect(state.totalEstimatedUsd, closeTo(6.25, 0.001));

    notifier.updateQuantity(0, -1);
    state = container.read(provisionalDeckProvider);
    expect(state.totalCards, 2);
    expect(state.totalEstimatedUsd, closeTo(3.75, 0.001));

    notifier.updateQuantity(0, -1);
    state = container.read(provisionalDeckProvider);
    expect(state.entries.length, 1);
    expect(state.entries.first.name, 'Lightning Bolt');

    notifier.clear();
    state = container.read(provisionalDeckProvider);
    expect(state.entries, isEmpty);
    expect(state.totalCards, 0);
  });

  test('soporta mezcla Magic/Pokemon, toggleFoil y fromJson legado', () {
    final legacy = DeckCardEntry.fromJson({'name': 'Black Lotus', 'quantity': 1});
    expect(legacy.collectionCode, isNull);
    expect(legacy.externalId, isNull);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(provisionalDeckProvider.notifier);

    notifier.addScannedCard(makeCard('Pikachu', 5.0, collectionCode: 'pokemon', sourceType: 'api_tcgdex'));
    notifier.addScannedCard(makeCard('Pikachu', 5.0, collectionCode: 'pokemon', sourceType: 'api_tcgdex', foilHint: true));
    notifier.addScannedCard(makeCard('Sol Ring', 2.0, collectionCode: 'magic'));

    var state = container.read(provisionalDeckProvider);
    expect(state.entries.length, 3);
    expect(state.entries[0].collectionCode, 'pokemon');
    expect(state.entries[0].externalId, 'pikachu');

    // Toggle foil on normal Pikachu -> merges with foil Pikachu.
    notifier.toggleFoil(0);
    state = container.read(provisionalDeckProvider);
    expect(state.entries.length, 2);
    expect(state.entries.firstWhere((e) => e.name == 'Pikachu').quantity, 2);
  });

  testWidgets('computeFreeSlots y commitProvisionalScansToBinder asignan slots libres y manejan capacidad', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final magicBinder = BinderModel(
      id: 'b-magic',
      userId: 'u-1',
      title: 'Magic Vault',
      family: 'cards',
      collectionCode: 'magic',
      gridFormat: '3x3',
      maxSlots: 3,
      isFreeTier: true,
      theme: 'obsidian_gold',
      isPublic: false,
      createdAt: DateTime.utc(2026),
    );
    final existing = ItemModel(
      id: 'item-0',
      binderId: 'b-magic',
      userId: 'u-1',
      collectionCode: 'magic',
      sourceType: 'api_scryfall',
      name: 'Existing Card',
      imageUrl: '',
      isFoil: false,
      condition: 'NM',
      positionIndex: 0,
      metadata: const {},
      createdAt: DateTime.utc(2026),
    );
    final repo = MockBinderRepository(binders: [magicBinder], items: [existing]);

    expect(computeFreeSlots([existing], 3), [1, 2]);

    late WidgetRef capturedRef;
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        binderRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );

    final notifier = container.read(provisionalDeckProvider.notifier);
    notifier.addScannedCard(makeCard('Sol Ring', 2.0, collectionCode: 'magic'));
    notifier.addScannedCard(makeCard('Pikachu', 5.0, collectionCode: 'pokemon', sourceType: 'api_tcgdex'));

    final added = await commitProvisionalScansToBinder(capturedRef, binder: magicBinder);
    expect(added, 1);

    final itemsAfter = await repo.getItems('b-magic');
    expect(itemsAfter.length, 2);
    expect(itemsAfter.firstWhere((i) => i.name == 'Sol Ring').positionIndex, 1);
    expect(itemsAfter.firstWhere((i) => i.name == 'Sol Ring').sourceType, 'api_scryfall');

    // Pikachu stays in Lista de Escaneo!
    final remaining = container.read(provisionalDeckProvider).entries;
    expect(remaining.length, 1);
    expect(remaining.first.name, 'Pikachu');

    // Fill remaining 1 slot with 2 cards -> throws BinderCapacityException.
    notifier.addScannedCard(makeCard('Arcane Signet', 1.5, collectionCode: 'magic'));
    notifier.addScannedCard(makeCard('Command Tower', 1.0, collectionCode: 'magic'));
    await expectLater(
      () => commitProvisionalScansToBinder(capturedRef, binder: magicBinder),
      throwsA(isA<BinderCapacityException>()),
    );
  });

  test('logout en authStateProvider limpia provisionalDeckProvider automaticamente', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final authRepo = MockAuthRepository(initialUser: MockAuthRepository.demoUser());

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(authRepo),
      ],
    );
    addTearDown(container.dispose);

    container.read(provisionalDeckProvider.notifier).addScannedCard(
      makeCard('Sol Ring', 2.0),
    );
    expect(container.read(provisionalDeckProvider).totalCards, 1);

    await container.read(authStateProvider.notifier).signOut();
    expect(container.read(provisionalDeckProvider).entries, isEmpty);
  });
}
