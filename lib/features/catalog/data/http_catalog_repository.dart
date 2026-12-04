import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/collections/collection_registry.dart';
import '../../../core/constants/api_constants.dart';
import '../domain/scan_card_parser.dart';
import 'catalog_mappers.dart';
import 'catalog_repository.dart';

class HttpCatalogRepository implements CatalogRepository {
  HttpCatalogRepository({http.Client? client})
    : _client = client ?? http.Client();

  static const _cacheTtl = Duration(minutes: 10);
  static const _scryfallSpacing = Duration(milliseconds: 100);

  final http.Client _client;
  final Map<String, ({DateTime cachedAt, List<CatalogResult> results})>
  _searchCache = {};
  final Map<String, Future<List<CatalogResult>>> _inFlightScans = {};
  DateTime? _lastScryfallRequestAt;

  @override
  Future<List<CatalogResult>> search({
    required CatalogProvider provider,
    required String query,
    required String languageCode,
  }) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return const [];
    }
    final cacheKey =
        'search:${provider.sourceType}:$languageCode:${normalizedQuery.toLowerCase()}';
    final cached = _readCache(cacheKey);
    if (cached != null) {
      return cached;
    }

    final results = await switch (provider) {
      CatalogProvider.scryfall => _searchMagic(normalizedQuery, languageCode),
      CatalogProvider.tcgdex => _searchPokemon(normalizedQuery, languageCode),
      CatalogProvider.ygoprodeck => _searchYugioh(
        normalizedQuery,
        languageCode,
      ),
    };
    _writeCache(cacheKey, results);
    return results;
  }

  @override
  Future<List<CatalogResult>> resolveScanCandidate({
    required CatalogProvider provider,
    required String title,
    String? setCode,
    String? collectorNumber,
    required String cardLanguage,
  }) {
    final normalizedTitle = title.trim();
    final normalizedSet = setCode?.trim().toLowerCase() ?? '';
    final normalizedNum =
        ScanCardParser.normalizeCollectorNumber(collectorNumber)?.toLowerCase() ??
        '';

    if (normalizedTitle.isEmpty &&
        (normalizedSet.isEmpty || normalizedNum.isEmpty)) {
      return Future.value(const []);
    }

    final cacheKey =
        'scan:${provider.sourceType}:$cardLanguage:$normalizedSet:$normalizedNum:${normalizedTitle.toLowerCase()}';
    final cached = _readCache(cacheKey);
    if (cached != null) {
      return Future.value(cached);
    }

    final existing = _inFlightScans[cacheKey];
    if (existing != null) {
      return existing;
    }

    final future = switch (provider) {
      CatalogProvider.scryfall => _resolveMagicScan(
        title: normalizedTitle,
        setCode: normalizedSet,
        collectorNumber: normalizedNum,
        cardLanguage: cardLanguage,
      ),
      CatalogProvider.tcgdex => _resolvePokemonScan(
        title: normalizedTitle,
        setCode: normalizedSet,
        collectorNumber: normalizedNum,
        cardLanguage: cardLanguage,
      ),
      CatalogProvider.ygoprodeck => search(
        provider: provider,
        query: normalizedTitle,
        languageCode: cardLanguage,
      ),
    }.then((results) {
      _writeCache(cacheKey, results);
      return results;
    }).whenComplete(() {
      _inFlightScans.remove(cacheKey);
    });

    _inFlightScans[cacheKey] = future;
    return future;
  }

  List<CatalogResult>? _readCache(String key) {
    final cached = _searchCache[key];
    if (cached != null &&
        DateTime.now().difference(cached.cachedAt) < _cacheTtl) {
      return cached.results;
    }
    return null;
  }

  void _writeCache(String key, List<CatalogResult> results) {
    if (results.isEmpty) return;
    if (_searchCache.length >= 150) {
      _searchCache.remove(_searchCache.keys.first);
    }
    _searchCache[key] = (cachedAt: DateTime.now(), results: results);
  }

  Future<List<CatalogResult>> _resolveMagicScan({
    required String title,
    required String setCode,
    required String collectorNumber,
    required String cardLanguage,
  }) async {
    CatalogResult? exact;
    if (setCode.isNotEmpty && collectorNumber.isNotEmpty) {
      exact = await _getScryfallExactCard(
        setCode: setCode,
        collectorNumber: collectorNumber,
        cardLanguage: cardLanguage,
      );
    }

    final searchTitle = title.isNotEmpty ? title : (exact?.name ?? '');
    var prints = const <CatalogResult>[];
    if (searchTitle.isNotEmpty) {
      final safeName = searchTitle.replaceAll('"', '').replaceAll(':', ' ').trim();
      prints = await _getScryfall(
        '!"$safeName" lang:$cardLanguage',
        uniquePrints: true,
      );
      if (prints.isEmpty && cardLanguage != 'en') {
        prints = await _getScryfall(
          '!"$safeName" lang:en',
          uniquePrints: true,
        );
      }
    }

    final merged = <CatalogResult>[];
    final seenIds = <String>{};
    if (exact != null) {
      merged.add(exact);
      seenIds.add(exact.externalId);
    }
    for (final p in prints) {
      if (exact != null && p.name.toLowerCase() != exact.name.toLowerCase()) {
        continue;
      }
      if (seenIds.add(p.externalId)) {
        merged.add(p);
      }
    }
    if (merged.isEmpty) return const [];
    return cardLanguage == 'en'
        ? merged
        : await _enrichScryfallEnglishPrices(merged);
  }

  Future<CatalogResult?> _getScryfallExactCard({
    required String setCode,
    required String collectorNumber,
    required String cardLanguage,
  }) async {
    final path = cardLanguage != 'en'
        ? '/cards/$setCode/$collectorNumber/$cardLanguage'
        : '/cards/$setCode/$collectorNumber';
    var response = await _get(Uri.https(ApiConstants.scryfallHost, path));
    if (response.statusCode == 404 && cardLanguage != 'en') {
      response = await _get(
        Uri.https(ApiConstants.scryfallHost, '/cards/$setCode/$collectorNumber'),
      );
    }
    if (response.statusCode != 200) {
      return null;
    }
    final decoded = _decodeObject(response);
    return CatalogMappers.fromScryfallCard(decoded);
  }

  Future<List<CatalogResult>> _resolvePokemonScan({
    required String title,
    required String setCode,
    required String collectorNumber,
    required String cardLanguage,
  }) async {
    if (title.isEmpty && setCode.isNotEmpty && collectorNumber.isNotEmpty) {
      final direct = await _fetchTcgdexSetCard(
        setCode: setCode,
        localId: collectorNumber,
        language: cardLanguage,
      );
      if (direct != null) {
        return [direct];
      }
    }

    if (title.isEmpty) {
      return const [];
    }

    var summaries = await _getTcgdexSummaries(title, cardLanguage);
    var activeLang = cardLanguage;
    if (summaries.isEmpty && cardLanguage != 'en') {
      summaries = await _getTcgdexSummaries(title, 'en');
      activeLang = 'en';
    }
    if (summaries.isEmpty) {
      return const [];
    }

    var prioritized = summaries;
    if (collectorNumber.isNotEmpty) {
      final matching = <CatalogResult>[];
      final rest = <CatalogResult>[];
      for (final item in summaries) {
        final itemNum =
            ScanCardParser.normalizeCollectorNumber(
              item.metadata['number']?.toString(),
            )?.toLowerCase() ??
            '';
        if (itemNum == collectorNumber) {
          matching.add(item);
        } else {
          rest.add(item);
        }
      }
      if (matching.isNotEmpty) {
        prioritized = [...matching, ...rest];
      }
    }

    final detailCap = prioritized.length < 2 ? prioritized.length : 2;
    final enriched = List<CatalogResult>.from(prioritized);
    final futures = <Future<void>>[];
    for (var i = 0; i < detailCap; i++) {
      if (enriched[i].estimatedPrice == null) {
        final index = i;
        futures.add(
          _fetchTcgdexDetail(enriched[index], activeLang).then((detail) {
            enriched[index] = detail;
          }),
        );
      }
    }
    if (futures.isNotEmpty) {
      await Future.wait(futures);
    }
    return enriched;
  }

  Future<CatalogResult?> _fetchTcgdexSetCard({
    required String setCode,
    required String localId,
    required String language,
  }) async {
    final uri = Uri.https(
      ApiConstants.tcgdexHost,
      '/v2/$language/sets/$setCode/$localId',
    );
    final resp = await _get(uri);
    if (resp.statusCode != 200) {
      return null;
    }
    final decoded = _decodeObject(resp);
    if (decoded.isEmpty) return null;
    return CatalogMappers.fromTcgdexDetail(decoded);
  }

  Future<List<CatalogResult>> _searchPokemon(
    String query,
    String languageCode,
  ) async {
    final localized = await _getTcgdex(query, languageCode);
    if (localized.isNotEmpty) {
      return localized;
    }
    for (final fallback in const ['en', 'es', 'pt', 'ja']) {
      if (fallback == languageCode) continue;
      final results = await _getTcgdex(query, fallback);
      if (results.isNotEmpty) {
        return results;
      }
    }
    return const [];
  }

  Future<List<CatalogResult>> _getTcgdexSummaries(
    String query,
    String language,
  ) async {
    final uri = Uri.https(
      ApiConstants.tcgdexHost,
      ApiConstants.tcgdexCardsPath(language),
      {'name': query},
    );
    final response = await _get(uri);
    if (response.statusCode == 404) {
      return const [];
    }
    return CatalogMappers.fromTcgdex(
      _decodeObject(response, expectsSingleValue: true),
    );
  }

  Future<List<CatalogResult>> _getTcgdex(String query, String language) async {
    final results = await _getTcgdexSummaries(query, language);
    return _enrichTcgdexPrices(results, language);
  }

  Future<List<CatalogResult>> _enrichTcgdexPrices(
    List<CatalogResult> results,
    String language,
  ) async {
    final limit = results.length < 12 ? results.length : 12;
    final enriched = List<CatalogResult>.from(results);
    const batchSize = 4;
    for (var start = 0; start < limit; start += batchSize) {
      final end = (start + batchSize) < limit ? (start + batchSize) : limit;
      await Future.wait(
        List.generate(end - start, (offset) async {
          final index = start + offset;
          final item = results[index];
          if (item.estimatedPrice != null) {
            return;
          }
          enriched[index] = await _fetchTcgdexDetail(item, language);
        }),
      );
    }
    return enriched;
  }

  Future<CatalogResult> _fetchTcgdexDetail(
    CatalogResult item,
    String language,
  ) async {
    try {
      final detailUri = Uri.https(
        ApiConstants.tcgdexHost,
        '${ApiConstants.tcgdexCardsPath(language)}/${item.externalId}',
      );
      final detailResp = await _get(detailUri);
      if (detailResp.statusCode != 200) {
        return item;
      }
      final decoded = jsonDecode(detailResp.body);
      if (decoded is! Map<String, dynamic>) {
        return item;
      }
      return CatalogMappers.fromTcgdexDetail(decoded, fallback: item);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('TCGdex detail error (${item.externalId}): $error');
      }
      return item;
    }
  }

  Future<List<CatalogResult>> _searchMagic(
    String query,
    String languageCode,
  ) async {
    final safeName = query.replaceAll('"', '').replaceAll(':', ' ').trim();
    final localized = await _getScryfall('name:$safeName lang:$languageCode');
    if (localized.isNotEmpty) {
      return languageCode == 'en'
          ? localized
          : _enrichScryfallEnglishPrices(localized);
    }
    if (languageCode != 'en') {
      final english = await _getScryfall('name:$safeName lang:en');
      if (english.isNotEmpty) {
        return english;
      }
    }
    final multilingual = await _getScryfall(
      'name:$safeName',
      includeMultilingual: true,
    );
    return _enrichScryfallEnglishPrices(multilingual);
  }

  Future<List<CatalogResult>> _enrichScryfallEnglishPrices(
    List<CatalogResult> results,
  ) async {
    final enriched = List<CatalogResult>.from(results);
    final missingIndices = <int>[];
    final identifiers = <Map<String, String>>[];

    for (var i = 0; i < results.length && identifiers.length < 75; i++) {
      final item = results[i];
      if (item.estimatedPrice != null) {
        continue;
      }
      final setCode = item.metadata['setCode']?.toString();
      final number = item.metadata['number']?.toString();
      if (setCode != null &&
          setCode.isNotEmpty &&
          number != null &&
          number.isNotEmpty) {
        missingIndices.add(i);
        identifiers.add({'set': setCode, 'collector_number': number});
      }
    }

    if (identifiers.isEmpty) {
      return enriched;
    }

    try {
      await _waitForScryfallSlot();
      final uri = Uri.https(ApiConstants.scryfallHost, '/cards/collection');
      final resp = await _client
          .post(
            uri,
            headers: const {
              'User-Agent': 'AuraDeck/1.0',
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'identifiers': identifiers}),
          )
          .timeout(const Duration(seconds: 6));

      if (resp.statusCode != 200) {
        return enriched;
      }
      final decoded = jsonDecode(resp.body);
      if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
        return enriched;
      }

      final priceByKey = <String, ({double? normal, double? foil})>{};
      for (final raw in (decoded['data'] as List).whereType<Map>()) {
        final setCode = raw['set']?.toString();
        final number = raw['collector_number']?.toString();
        if (setCode == null || number == null) {
          continue;
        }
        final finish = CatalogMappers.extractScryfallFinishPrices(
          raw['prices'] as Map?,
        );
        if (finish.normal != null || finish.foil != null) {
          priceByKey['$setCode/$number'] = finish;
        }
      }

      for (final idx in missingIndices) {
        final item = enriched[idx];
        final key =
            '${item.metadata['setCode']?.toString()}/${item.metadata['number']?.toString()}';
        final finish = priceByKey[key];
        if (finish != null) {
          final updatedMeta = Map<String, dynamic>.from(item.metadata);
          if (finish.normal != null) updatedMeta['priceNormal'] = finish.normal;
          if (finish.foil != null) updatedMeta['priceFoil'] = finish.foil;
          updatedMeta['foilOnly'] =
              finish.normal == null && finish.foil != null;
          enriched[idx] = CatalogResult(
            externalId: item.externalId,
            name: item.name,
            imageUrl: item.imageUrl,
            collectionCode: item.collectionCode,
            sourceType: item.sourceType,
            estimatedPrice: finish.normal ?? finish.foil,
            metadata: updatedMeta,
          );
        }
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Scryfall batch price enrichment error: $error');
      }
    }
    return enriched;
  }

  Future<List<CatalogResult>> _getScryfall(
    String query, {
    bool includeMultilingual = false,
    bool uniquePrints = false,
  }) async {
    final params = <String, String>{'q': query};
    if (includeMultilingual) {
      params['include_multilingual'] = 'true';
    }
    if (uniquePrints) {
      params['unique'] = 'prints';
    }
    final uri = Uri.https(
      ApiConstants.scryfallHost,
      ApiConstants.scryfallSearchPath,
      params,
    );
    final response = await _get(uri);
    if (response.statusCode == 404) {
      return const [];
    }
    return CatalogMappers.fromScryfall(_decodeObject(response));
  }

  Future<List<CatalogResult>> _searchYugioh(
    String query,
    String languageCode,
  ) async {
    if (languageCode == 'pt' || languageCode == 'es') {
      final localized = await _getYgoprodeck(query, language: languageCode);
      if (localized.isNotEmpty) {
        return localized;
      }
    }
    return _getYgoprodeck(query);
  }

  Future<List<CatalogResult>> _getYgoprodeck(
    String query, {
    String? language,
  }) async {
    final params = <String, String>{'fname': query};
    if (language != null) {
      params['language'] = language;
    }
    final uri = Uri.https(
      ApiConstants.ygoprodeckHost,
      ApiConstants.ygoprodeckCardInfoPath,
      params,
    );
    final response = await _get(uri);
    if (response.statusCode == 400 || response.statusCode == 404) {
      return const [];
    }
    return CatalogMappers.fromYgoprodeck(_decodeObject(response));
  }

  Future<void> _waitForScryfallSlot() async {
    final last = _lastScryfallRequestAt;
    if (last != null) {
      final elapsed = DateTime.now().difference(last);
      if (elapsed < _scryfallSpacing) {
        await Future<void>.delayed(_scryfallSpacing - elapsed);
      }
    }
    _lastScryfallRequestAt = DateTime.now();
  }

  Future<http.Response> _get(Uri uri) async {
    if (uri.host == ApiConstants.scryfallHost) {
      await _waitForScryfallSlot();
    }
    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': ApiConstants.scryfallUserAgent,
            },
          )
          .timeout(ApiConstants.apiTimeout);
      if (response.statusCode == 429) {
        if (kDebugMode) {
          debugPrint('HttpCatalogRepository 429 rate-limited: $uri');
        }
        throw const CatalogRepositoryException(CatalogErrorType.rateLimited);
      }
      if (response.statusCode >= 500) {
        if (kDebugMode) {
          debugPrint(
            'HttpCatalogRepository ${response.statusCode} unavailable: $uri',
          );
        }
        throw const CatalogRepositoryException(CatalogErrorType.unavailable);
      }
      return response;
    } on http.ClientException catch (error) {
      if (kDebugMode) {
        debugPrint('HttpCatalogRepository offline ($uri): $error');
      }
      throw const CatalogRepositoryException(CatalogErrorType.offline);
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('HttpCatalogRepository timeout ($uri)');
      }
      throw const CatalogRepositoryException(CatalogErrorType.offline);
    }
  }

  Map<String, dynamic> _decodeObject(
    http.Response response, {
    bool expectsSingleValue = false,
  }) {
    if (response.statusCode >= 400 && response.statusCode != 404) {
      throw const CatalogRepositoryException(CatalogErrorType.unavailable);
    }
    try {
      final decoded = jsonDecode(response.body);
      if (expectsSingleValue && decoded is List) {
        return {'cards': decoded};
      }
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException catch (error) {
      if (kDebugMode) {
        debugPrint('HttpCatalogRepository JSON parse error: $error');
      }
      throw const CatalogRepositoryException(CatalogErrorType.unavailable);
    }
    return const {};
  }
}
