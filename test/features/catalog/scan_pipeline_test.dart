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

  test('ScanCardParser filters out-of-reticle lines, stop-words, and Magic mana suffixes', () {
    const lines = [
      // Outside reticle (top = 0.02 < 0.12)
      RecognizedTextLine(text: 'Background Text', left: 0.2, top: 0.02, width: 0.4, height: 0.03),
      // Numeric noise inside top zone
      RecognizedTextLine(text: '1234', left: 0.15, top: 0.15, width: 0.2, height: 0.03),
      // Real card title with mana suffix
      RecognizedTextLine(text: 'Sol Ring {1}', left: 0.15, top: 0.22, width: 0.4, height: 0.04),
      // Bottom zone with stop-word 'THE' and promo/collector number
      RecognizedTextLine(text: 'THE WIZARDS', left: 0.15, top: 0.72, width: 0.3, height: 0.03),
      RecognizedTextLine(text: 'CMM·399', left: 0.15, top: 0.76, width: 0.2, height: 0.03),
    ];

    final match = ScanCardParser.parse(lines, provider: CatalogProvider.scryfall);
    expect(match.title, 'Sol Ring');
    expect(match.setCode, 'CMM');
    expect(match.collectorNumber, '399');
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

  test('HttpCatalogRepository.search uses unique=prints and resolveScanCandidate merges Spanish + English prints', () async {
    final searchQueries = <String>[];
    final uniqueParams = <String?>[];
    final client = MockClient((request) async {
      if (request.url.path == '/cards/search') {
        final q = request.url.queryParameters['q'] ?? '';
        searchQueries.add(q);
        uniqueParams.add(request.url.queryParameters['unique']);
        if (q.contains('lang:es')) {
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 'sf-bolt-es',
                  'name': 'Lightning Bolt',
                  'set': 'm11',
                  'set_name': 'Magic 2011',
                  'collector_number': '149',
                  'prices': {'usd': '2.00'},
                  'image_uris': {'normal': 'https://img.scryfall/m11-es.jpg'},
                },
              ],
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'sf-bolt-sld-en',
                'name': 'Lightning Bolt',
                'set': 'sld',
                'set_name': 'Secret Lair Drop',
                'collector_number': '86',
                'prices': {'usd': '15.00'},
                'image_uris': {'normal': 'https://img.scryfall/sld.jpg'},
              },
            ],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final repo = HttpCatalogRepository(client: client);
    final scanResults = await repo.resolveScanCandidate(
      provider: CatalogProvider.scryfall,
      title: 'Lightning Bolt',
      cardLanguage: 'es',
    );
    expect(scanResults.map((e) => e.externalId), ['sf-bolt-es', 'sf-bolt-sld-en']);

    final searchResults = await repo.search(
      provider: CatalogProvider.scryfall,
      query: 'Lightning Bolt',
      languageCode: 'en',
    );
    expect(searchResults, hasLength(1));
    expect(uniqueParams, everyElement('prints'));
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

  test('ScanCardParser ignores bottom-right 1/1 P/T and reads bottom-left set/collector', () {
    const lines = [
      RecognizedTextLine(text: 'Ave', left: 0.15, top: 0.14, width: 0.2, height: 0.04),
      RecognizedTextLine(text: '1/1', left: 0.72, top: 0.72, width: 0.1, height: 0.04),
      RecognizedTextLine(text: '005/023 T', left: 0.10, top: 0.78, width: 0.2, height: 0.03),
      RecognizedTextLine(text: 'KHM · SP', left: 0.10, top: 0.82, width: 0.2, height: 0.03),
    ];

    final match = ScanCardParser.parse(lines, provider: CatalogProvider.scryfall);
    expect(match.title, 'Ave');
    expect(match.setCode, 'KHM');
    expect(match.collectorNumber, '5');
    expect(match.isToken, isTrue);
  });

  test('HttpCatalogRepository resolves Spanish token via tkhm set and fetches all oracle prints', () async {
    final client = MockClient((request) async {
      if (request.url.path == '/cards/tkhm/5') {
        return http.Response(
          jsonEncode({
            'id': 'tkhm-bird-5',
            'oracle_id': 'oracle-bird-token',
            'name': 'Bird',
            'set': 'tkhm',
            'set_name': 'Kaldheim Tokens',
            'collector_number': '5',
            'prices': {'usd': '0.15'},
            'image_uris': {'normal': 'https://img.scryfall/tkhm5.jpg'},
          }),
          200,
        );
      }
      if (request.url.path == '/cards/search' &&
          (request.url.queryParameters['q'] ?? '').contains('oracleid:oracle-bird-token')) {
        return http.Response(
          jsonEncode({
            'data': [
              {
                'id': 'tkhm-bird-5',
                'oracle_id': 'oracle-bird-token',
                'name': 'Bird',
                'set': 'tkhm',
                'set_name': 'Kaldheim Tokens',
                'collector_number': '5',
                'prices': {'usd': '0.15'},
                'image_uris': {'normal': 'https://img.scryfall/tkhm5.jpg'},
              },
              {
                'id': 'totj-bird-7',
                'oracle_id': 'oracle-bird-token',
                'name': 'Bird',
                'set': 'totj',
                'set_name': 'Outlaws of Thunder Junction Tokens',
                'collector_number': '7',
                'prices': {'usd': '0.20'},
                'image_uris': {'normal': 'https://img.scryfall/totj7.jpg'},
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
      title: 'Ave',
      setCode: 'KHM',
      collectorNumber: '5',
      isToken: true,
      cardLanguage: 'en',
    );
    expect(results, hasLength(2));
    expect(results.first.externalId, 'tkhm-bird-5');
    expect(results.last.externalId, 'totj-bird-7');
  });

  test('ScanCardParser extracts artist, P/T, and rules snippet and repository falls back to artist+year', () async {
    final parsed = ScanCardParser.parse(
      const [
        RecognizedTextLine(
          text: 'Deals 3 damage to any target.',
          left: 0.10,
          top: 0.62,
          width: 0.60,
          height: 0.04,
        ),
        RecognizedTextLine(
          text: 'Illus. Christopher Rush ©1994',
          left: 0.12,
          top: 0.86,
          width: 0.50,
          height: 0.03,
        ),
        RecognizedTextLine(
          text: '2/2',
          left: 0.78,
          top: 0.84,
          width: 0.08,
          height: 0.03,
        ),
      ],
      provider: CatalogProvider.scryfall,
    );

    expect(parsed.artistName, 'Christopher Rush');
    expect(parsed.copyrightYear, '1994');
    expect(parsed.powerToughness, '2/2');
    expect(parsed.rulesSnippet, 'Deals 3 damage to any target.');

    String? capturedQuery;
    final client = MockClient((request) async {
      if (request.url.path == '/cards/search') {
        final q = request.url.queryParameters['q'] ?? '';
        if (q.startsWith('a:"Christopher Rush"')) {
          capturedQuery = q;
          return http.Response(
            jsonEncode({
              'data': [
                {
                  'id': 'sf-bolt-rev',
                  'name': 'Lightning Bolt',
                  'set': '3ed',
                  'set_name': 'Revised Edition',
                  'collector_number': '161',
                  'artist': 'Christopher Rush',
                  'prices': {'usd': '2.10'},
                  'image_uris': {'normal': 'https://img.scryfall/bolt.jpg'},
                },
              ],
            }),
            200,
          );
        }
      }
      return http.Response('{}', 404);
    });

    final repo = HttpCatalogRepository(client: client);
    final results = await repo.resolveScanCandidate(
      provider: CatalogProvider.scryfall,
      title: 'Xyz',
      artistName: parsed.artistName,
      copyrightYear: parsed.copyrightYear,
      powerToughness: parsed.powerToughness,
      rulesSnippet: parsed.rulesSnippet,
      cardLanguage: 'en',
    );
    expect(capturedQuery, 'a:"Christopher Rush" year:1994 pow:2 tou:2');
    expect(results, hasLength(1));
    expect(results.single.name, 'Lightning Bolt');
  });
}
