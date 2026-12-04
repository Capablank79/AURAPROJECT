import 'dart:convert';

import 'package:aura_deck/core/collections/collection_registry.dart';
import 'package:aura_deck/core/models/item_model.dart';
import 'package:aura_deck/core/providers/app_providers.dart';
import 'package:aura_deck/core/services/ml_kit_service.dart';
import 'package:aura_deck/features/binder/data/mock_binder_repository.dart';
import 'package:aura_deck/features/binder/data/repositories/binder_repository.dart';
import 'package:aura_deck/features/catalog/data/catalog_repository.dart';
import 'package:aura_deck/features/catalog/data/http_catalog_repository.dart';
import 'package:aura_deck/features/catalog/domain/scan_card_parser.dart';
import 'package:aura_deck/features/catalog/providers/scan_history_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

  test('ScanCardParser filters out-of-reticle lines, stop-words, and Pokemon noise headers', () {
    const lines = [
      // Outside reticle (top = 0.02 < 0.12)
      RecognizedTextLine(text: 'Background Text', left: 0.2, top: 0.02, width: 0.4, height: 0.03),
      // Pokemon noise header inside top zone
      RecognizedTextLine(text: 'Evolves from Charmander', left: 0.15, top: 0.15, width: 0.4, height: 0.03),
      RecognizedTextLine(text: 'Trainer', left: 0.15, top: 0.18, width: 0.2, height: 0.03),
      // Real card title
      RecognizedTextLine(text: 'Charizard ex', left: 0.15, top: 0.22, width: 0.4, height: 0.04),
      // Bottom zone with stop-word 'THE' and promo number 'SWSH001'
      RecognizedTextLine(text: 'THE POKEMON', left: 0.15, top: 0.72, width: 0.3, height: 0.03),
      RecognizedTextLine(text: 'TG01/TG30', left: 0.15, top: 0.76, width: 0.2, height: 0.03),
    ];

    final match = ScanCardParser.parse(lines, provider: CatalogProvider.tcgdex);
    expect(match.title, 'Charizard ex');
    expect(match.setCode, isNull);
    expect(match.collectorNumber, 'TG01');
  });

  test('ScanFrameStabilizer requires 2 consecutive matching frames', () {
    final stabilizer = ScanFrameStabilizer();
    const frame1 = CardScanMatch(title: 'Sol Ring', setCode: 'CMM', collectorNumber: '399');
    const frame2 = CardScanMatch(title: 'Sol Ring', setCode: 'CMM', collectorNumber: '0399');
    const noise = CardScanMatch(title: 'A');

    expect(stabilizer.ingest(frame1), isNull);
    expect(stabilizer.ingest(frame2)?.title, 'Sol Ring');
    expect(stabilizer.ingest(noise), isNull);
    expect(stabilizer.ingest(frame1), isNull);
  });

  test('HttpCatalogRepository.resolveScanCandidate handles Scryfall exact + 404 fallback and real foil prices', () async {
    final requestedPaths = <String>[];
    final client = MockClient((request) async {
      requestedPaths.add(request.url.path);
      if (request.url.path == '/cards/cmm/399') {
        return http.Response(
          jsonEncode({
            'id': 'sf-sol-cmm',
            'name': 'Sol Ring',
            'set': 'cmm',
            'set_name': 'Commander Masters',
            'collector_number': '399',
            'prices': {'usd': '1.25', 'usd_foil': '4.50'},
            'image_uris': {'normal': 'https://img.scryfall/sol.jpg'},
          }),
          200,
        );
      }
      if (request.url.path == '/cards/bad/999') {
        return http.Response('{"object":"error"}', 404);
      }
      if (request.url.path == '/cards/search') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'sf-bolt-1',
                'name': 'Lightning Bolt',
                'set': 'lea',
                'set_name': 'Limited Edition Alpha',
                'collector_number': '161',
                'prices': {'usd': null, 'usd_foil': '120.00'},
                'image_uris': {'normal': 'https://img.scryfall/bolt.jpg'},
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final repo = HttpCatalogRepository(client: client);
    final exact = await repo.resolveScanCandidate(
      provider: CatalogProvider.scryfall,
      title: 'Sol Ring',
      setCode: 'CMM',
      collectorNumber: '399/436',
      cardLanguage: 'en',
    );
    expect(exact, hasLength(1));
    expect(exact.first.metadata['priceNormal'], 1.25);
    expect(exact.first.metadata['priceFoil'], 4.50);
    expect(exact.first.metadata['foilOnly'], isFalse);

    final fallback = await repo.resolveScanCandidate(
      provider: CatalogProvider.scryfall,
      title: 'Lightning Bolt',
      setCode: 'BAD',
      collectorNumber: '999',
      cardLanguage: 'en',
    );
    expect(fallback, hasLength(1));
    expect(fallback.first.metadata['foilOnly'], isTrue);
    expect(fallback.first.metadata['priceFoil'], 120.00);
    expect(requestedPaths, contains('/cards/search'));
  });

  test('HttpCatalogRepository.resolveScanCandidate caps TCGdex detail fetches to <= 2 after localId filter', () async {
    var detailCalls = 0;
    final client = MockClient((request) async {
      if (request.url.path == '/v2/en/cards') {
        final summaries = List.generate(
          10,
          (i) => {
            'id': 'swsh-$i',
            'localId': '${100 + i}',
            'name': 'Pikachu',
            'image': 'https://assets.tcgdex.net/pika/$i',
          },
        );
        return http.Response(jsonEncode(summaries), 200);
      }
      if (request.url.path.startsWith('/v2/en/cards/')) {
        detailCalls++;
        final id = request.url.path.split('/').last;
        return http.Response(
          jsonEncode({
            'id': id,
            'localId': '105',
            'name': 'Pikachu',
            'set': {'id': 'swsh1', 'name': 'Sword & Shield'},
            'pricing': {
              'tcgplayer': {
                'normal': {'marketPrice': 0.75},
                'holofoil': {'marketPrice': 3.20},
              },
            },
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final directCheck = await client.get(Uri.https('api.scryfall.com', '/cards/cmm/399'));
    // ignore: avoid_print
    print('DIRECT_CHECK: ${directCheck.statusCode}');
    final repo = HttpCatalogRepository(client: client);
    final results = await repo.resolveScanCandidate(
      provider: CatalogProvider.tcgdex,
      title: 'Pikachu',
      collectorNumber: '105/202',
      cardLanguage: 'en',
    );

    expect(detailCalls, lessThanOrEqualTo(2));
    expect(results.first.metadata['setCode'], 'swsh1');
    expect(results.first.metadata['priceNormal'], 0.75);
    expect(results.first.metadata['priceFoil'], 3.20);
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
        imageUrl: 'https://example.com/ov$i.png',
        isFoil: false,
        condition: 'NM',
        estimatedPrice: 1.0,
        positionIndex: 0,
        metadata: const {},
        createdAt: DateTime.now().toUtc(),
      ),
    );

    await expectLater(
      () => repo.insertItemsBatch(binderId: binder.id, items: overflow),
      throwsA(isA<BinderCapacityException>()),
    );
  });

  test('HttpCatalogRepository.resolveScanCandidate returns all prints alongside exact Magic match', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/cards/cmm/399') {
        return http.Response(
          jsonEncode({
            'id': 'sf-sol-cmm',
            'name': 'Sol Ring',
            'set': 'cmm',
            'set_name': 'Commander Masters',
            'collector_number': '399',
            'prices': {'usd': '1.25'},
            'image_uris': {'normal': 'https://img.scryfall/cmm.jpg'},
          }),
          200,
        );
      }
      if (request.url.path == '/cards/search') {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'sf-sol-lea',
                'name': 'Sol Ring',
                'set': 'lea',
                'set_name': 'Limited Edition Alpha',
                'collector_number': '270',
                'prices': {'usd': '500.00'},
                'image_uris': {'normal': 'https://img.scryfall/lea.jpg'},
              },
              {
                'id': 'sf-sol-cmm',
                'name': 'Sol Ring',
                'set': 'cmm',
                'set_name': 'Commander Masters',
                'collector_number': '399',
                'prices': {'usd': '1.25'},
                'image_uris': {'normal': 'https://img.scryfall/cmm.jpg'},
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final repo = HttpCatalogRepository(client: client);
    final results = await repo.resolveScanCandidate(
      provider: CatalogProvider.scryfall,
      title: 'Sol Ring',
      setCode: 'CMM',
      collectorNumber: '399',
      cardLanguage: 'en',
    );
    expect(results, hasLength(2));
    expect(results.first.externalId, 'sf-sol-cmm');
    expect(results.last.externalId, 'sf-sol-lea');
  });
}
