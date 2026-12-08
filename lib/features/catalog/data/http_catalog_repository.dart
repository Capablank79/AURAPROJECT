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
  static const _emptyCacheTtl = Duration(seconds: 20);
  static const _scryfallSpacing = Duration(milliseconds: 250);
  static const _maxPrintPages = 1;

  final http.Client _client;
  final Map<String, ({DateTime cachedAt, List<CatalogResult> results})>
  _searchCache = {};
  final Map<String, Future<List<CatalogResult>>> _inFlightScans = {};
  Future<void> _scryfallQueue = Future.value();
  DateTime? _lastScryfallRequestAt;
  DateTime? _rateLimitedUntil;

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

    final results = await _searchMagic(normalizedQuery, languageCode);
    _writeCache(cacheKey, results);
    return results;
  }

  @override
  Future<List<CatalogResult>> resolveScanCandidate({
    required CatalogProvider provider,
    required String title,
    String? setCode,
    String? collectorNumber,
    bool isToken = false,
    String? artistName,
    String? powerToughness,
    String? rulesSnippet,
    String? copyrightYear,
    required String cardLanguage,
  }) {
    final normalizedTitle = title.trim();
    final rawSet = setCode?.trim().toLowerCase() ?? '';
    final normalizedSet =
        (isToken && rawSet.isNotEmpty && !rawSet.startsWith('t'))
        ? 't$rawSet'
        : rawSet;
    final normalizedNum =
        ScanCardParser.normalizeCollectorNumber(collectorNumber)?.toLowerCase() ??
        '';

    if (normalizedTitle.isEmpty &&
        (normalizedSet.isEmpty || normalizedNum.isEmpty) &&
        (artistName == null || artistName.trim().isEmpty) &&
        (rulesSnippet == null || rulesSnippet.trim().isEmpty)) {
      return Future.value(const []);
    }

    final cacheKey =
        'scan:${provider.sourceType}:$cardLanguage:$isToken:$normalizedSet:$normalizedNum:${normalizedTitle.toLowerCase()}';
    final cached = _readCache(cacheKey);
    if (cached != null) {
      return Future.value(cached);
    }

    final existing = _inFlightScans[cacheKey];
    if (existing != null) {
      return existing;
    }

    final future = _resolveMagicScan(
      title: normalizedTitle,
      setCode: normalizedSet,
      collectorNumber: normalizedNum,
      isToken: isToken,
      artistName: artistName?.trim(),
      powerToughness: powerToughness?.trim(),
      rulesSnippet: rulesSnippet?.trim(),
      copyrightYear: copyrightYear?.trim(),
      cardLanguage: cardLanguage,
    ).then((results) {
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
    if (cached == null) return null;
    final ttl = cached.results.isEmpty ? _emptyCacheTtl : _cacheTtl;
    if (DateTime.now().difference(cached.cachedAt) < ttl) {
      return cached.results;
    }
    return null;
  }

  String? _buildSecondaryScanQuery({
    String? artistName,
    String? copyrightYear,
    String? powerToughness,
    String? rulesSnippet,
  }) {
    final ptParts = <String>[];
    if (powerToughness != null && powerToughness.contains('/')) {
      final split = powerToughness.split('/');
      if (split.length == 2) {
        ptParts.add('pow:${split[0].trim()}');
        ptParts.add('tou:${split[1].trim()}');
      }
    }
    if (artistName != null &&
        artistName.length >= 4 &&
        (copyrightYear != null || ptParts.isNotEmpty)) {
      final safeArtist = artistName.replaceAll('"', '');
      final qualifiers = [
        'a:"$safeArtist"',
        if (copyrightYear != null && copyrightYear.isNotEmpty)
          'year:$copyrightYear',
        ...ptParts,
      ];
      return qualifiers.join(' ');
    }
    if (rulesSnippet != null && rulesSnippet.length >= 14) {
      final safeRules = rulesSnippet.replaceAll('"', '');
      final qualifiers = ['o:"$safeRules"', ...ptParts];
      return qualifiers.join(' ');
    }
    return null;
  }

  void _writeCache(String key, List<CatalogResult> results) {
    if (_searchCache.length >= 150) {
      _searchCache.remove(_searchCache.keys.first);
    }
    _searchCache[key] = (cachedAt: DateTime.now(), results: results);
  }

  Future<List<CatalogResult>> _resolveMagicScan({
    required String title,
    required String setCode,
    required String collectorNumber,
    required bool isToken,
    String? artistName,
    String? powerToughness,
    String? rulesSnippet,
    String? copyrightYear,
    required String cardLanguage,
  }) async {
    CatalogResult? exact;
    if (setCode.isNotEmpty && collectorNumber.isNotEmpty) {
      exact = await _getScryfallExactCard(
        setCode: setCode,
        collectorNumber: collectorNumber,
      );
      if (exact != null && !isToken && title.trim().length >= 3) {
        final t = title.trim().toLowerCase();
        final enName = exact.name.toLowerCase();
        final prName =
            (exact.metadata['printedName']?.toString() ?? '').toLowerCase();
        final matchesTitle =
            enName.contains(t) ||
            t.contains(enName) ||
            (prName.isNotEmpty && (prName.contains(t) || t.contains(prName)));
        if (!matchesTitle) {
          exact = null;
        }
      }
    }

    final searchTitle = exact?.name.isNotEmpty == true ? exact!.name : title;
    var prints = const <CatalogResult>[];
    final oracleId = exact?.metadata['oracleId']?.toString();

    if (oracleId != null && oracleId.isNotEmpty) {
      if (cardLanguage != 'en') {
        try {
          final localized = await _getScryfall(
            'oracleid:$oracleId lang:$cardLanguage include:extras',
            uniquePrints: true,
            maxPages: _maxPrintPages,
          );
          prints = localized;
        } on CatalogRepositoryException {
          if (exact == null) rethrow;
        }
      }
      if (prints.length < 15) {
        try {
          final allPrints = await _getScryfall(
            'oracleid:$oracleId include:extras',
            uniquePrints: true,
            maxPages: _maxPrintPages,
          );
          if (allPrints.isNotEmpty) {
            prints = [...prints, ...allPrints];
          }
        } on CatalogRepositoryException {
          if (exact == null && prints.isEmpty) rethrow;
        }
      }
    } else if (searchTitle.isNotEmpty) {
      final safeName = searchTitle
          .replaceAll('"', '')
          .replaceAll(':', ' ')
          .trim();
      final query = cardLanguage == 'en'
          ? '!"$safeName" include:extras'
          : '!"$safeName" lang:$cardLanguage include:extras';
      try {
        prints = await _getScryfall(
          query,
          includeMultilingual: cardLanguage == 'en',
          uniquePrints: true,
          maxPages: _maxPrintPages,
        );
      } on CatalogRepositoryException {
        if (exact == null) rethrow;
      }

      if (prints.isEmpty && safeName.length >= 5) {
        try {
          final fuzzy = await _getScryfallFuzzyCard(safeName);
          if (fuzzy != null) {
            prints = [fuzzy];
          }
        } on CatalogRepositoryException {
          // Ignore fuzzy fallback errors so unrecognized OCR frames never crash.
        }
      }

      final foundOracleId = prints.isNotEmpty
          ? prints.first.metadata['oracleId']?.toString()
          : null;
      if (foundOracleId != null &&
          foundOracleId.isNotEmpty &&
          prints.length <= 3) {
        try {
          final allOraclePrints = await _getScryfall(
            'oracleid:$foundOracleId include:extras',
            uniquePrints: true,
            maxPages: _maxPrintPages,
          );
          if (allOraclePrints.isNotEmpty) {
            prints = [...prints, ...allOraclePrints];
          }
        } on CatalogRepositoryException {
          // Keep prints already found instead of failing on secondary enrichment.
        }
      } else if (cardLanguage != 'en' && prints.length <= 3) {
        try {
          final englishPrints = await _getScryfall(
            '!"$safeName" lang:en include:extras',
            uniquePrints: true,
            maxPages: _maxPrintPages,
          );
          if (englishPrints.isNotEmpty) {
            prints = [...prints, ...englishPrints];
          }
        } on CatalogRepositoryException {
          // Keep prints already found instead of failing on secondary enrichment.
        }
      }
    }

    if (prints.isEmpty) {
      final fallbackQuery = _buildSecondaryScanQuery(
        artistName: artistName,
        copyrightYear: copyrightYear,
        powerToughness: powerToughness,
        rulesSnippet: rulesSnippet,
      );
      if (fallbackQuery != null) {
        try {
          prints = await _getScryfall(
            fallbackQuery,
            includeMultilingual: true,
            uniquePrints: true,
            maxPages: 1,
          );
        } on CatalogRepositoryException {
          // Ignore secondary fallback errors so unrecognized cards never crash.
        }
      }
    }

    final merged = <CatalogResult>[];
    final seenIds = <String>{};
    final seenPrintKeys = <String>{};

    void addCandidate(CatalogResult item, {bool allowDuplicatePrintKey = true}) {
      if (exact != null && item.name.toLowerCase() != exact.name.toLowerCase()) {
        return;
      }
      final set = item.metadata['setCode']?.toString().toLowerCase() ?? '';
      final num = item.metadata['number']?.toString().toLowerCase() ?? '';
      final printKey = (set.isNotEmpty && num.isNotEmpty) ? '$set/$num' : '';

      if (!seenIds.add(item.externalId)) return;
      if (printKey.isNotEmpty) {
        if (!allowDuplicatePrintKey && seenPrintKeys.contains(printKey)) {
          return;
        }
        seenPrintKeys.add(printKey);
      }
      merged.add(item);
    }

    if (exact != null) {
      addCandidate(exact);
    }
    for (final p in prints) {
      addCandidate(p, allowDuplicatePrintKey: false);
    }

    if (merged.isEmpty) return const [];
    final sharedPrintedName = merged
        .map((m) => m.metadata['printedName']?.toString().trim())
        .firstWhere((n) => n != null && n.isNotEmpty, orElse: () => null);
    final sharedImageUrl = merged
        .map((m) => m.imageUrl.trim())
        .firstWhere((u) => u.isNotEmpty, orElse: () => '');
    final withLocalizedNames = (sharedPrintedName == null && sharedImageUrl.isEmpty)
        ? merged
        : merged.map((item) {
            final currentName = item.metadata['printedName']?.toString().trim();
            final needsName = sharedPrintedName != null &&
                (currentName == null || currentName.isEmpty);
            final needsImage =
                item.imageUrl.trim().isEmpty && sharedImageUrl.isNotEmpty;
            if (!needsName && !needsImage) return item;
            return CatalogResult(
              externalId: item.externalId,
              name: item.name,
              imageUrl: needsImage ? sharedImageUrl : item.imageUrl,
              collectionCode: item.collectionCode,
              sourceType: item.sourceType,
              estimatedPrice: item.estimatedPrice,
              metadata: needsName
                  ? {...item.metadata, 'printedName': sharedPrintedName}
                  : item.metadata,
            );
          }).toList();
    final needsPrices = withLocalizedNames.any((m) => m.estimatedPrice == null);
    return !needsPrices
        ? withLocalizedNames
        : await _enrichScryfallEnglishPrices(withLocalizedNames);
  }

  Future<CatalogResult?> _getScryfallExactCard({
    required String setCode,
    required String collectorNumber,
  }) async {
    final response = await _get(
      Uri.https(ApiConstants.scryfallHost, '/cards/$setCode/$collectorNumber'),
    );
    if (response.statusCode != 200) {
      return null;
    }
    final decoded = _decodeObject(response);
    return CatalogMappers.fromScryfallCard(decoded);
  }

  Future<CatalogResult?> _getScryfallFuzzyCard(String name) async {
    final response = await _get(
      Uri.https(ApiConstants.scryfallHost, '/cards/named', {'fuzzy': name}),
    );
    if (response.statusCode != 200) {
      return null;
    }
    final decoded = _decodeObject(response);
    return CatalogMappers.fromScryfallCard(decoded);
  }

  Future<List<CatalogResult>> _searchMagic(
    String query,
    String languageCode,
  ) async {
    final safeName = query.replaceAll('"', '').replaceAll(':', ' ').trim();
    final localized = await _getScryfall(
      'name:$safeName lang:$languageCode',
      uniquePrints: true,
    );
    if (localized.isNotEmpty) {
      return languageCode == 'en'
          ? localized
          : _enrichScryfallEnglishPrices(localized);
    }
    if (languageCode != 'en') {
      final english = await _getScryfall(
        'name:$safeName lang:en',
        uniquePrints: true,
      );
      if (english.isNotEmpty) {
        return english;
      }
    }
    final multilingual = await _getScryfall(
      'name:$safeName',
      includeMultilingual: true,
      uniquePrints: true,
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
      final uri = Uri.https(ApiConstants.scryfallHost, '/cards/collection');
      final resp = await _runSerializedScryfall(
        () => _client
            .post(
              uri,
              headers: const {
                'User-Agent': 'AuraDeck/1.0',
                'Accept': 'application/json',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({'identifiers': identifiers}),
            )
            .timeout(const Duration(seconds: 6)),
      );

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
    int maxPages = 1,
  }) async {
    final params = <String, String>{'q': query};
    if (includeMultilingual) {
      params['include_multilingual'] = 'true';
    }
    if (uniquePrints) {
      params['unique'] = 'prints';
    }
    Uri? nextUri = Uri.https(
      ApiConstants.scryfallHost,
      ApiConstants.scryfallSearchPath,
      params,
    );

    final aggregated = <CatalogResult>[];
    for (var page = 0; page < maxPages && nextUri != null; page++) {
      final response = await _get(nextUri);
      if (response.statusCode == 404) {
        break;
      }
      final decoded = _decodeObject(response);
      aggregated.addAll(CatalogMappers.fromScryfall(decoded));
      final hasMore = decoded['has_more'] == true;
      final nextPageStr = decoded['next_page']?.toString();
      nextUri = (hasMore && nextPageStr != null && nextPageStr.isNotEmpty)
          ? Uri.tryParse(nextPageStr)
          : null;
    }
    return aggregated;
  }

  Future<T> _runSerializedScryfall<T>(Future<T> Function() action) {
    final next = _scryfallQueue.then((_) async {
      final last = _lastScryfallRequestAt;
      if (last != null) {
        final elapsed = DateTime.now().difference(last);
        if (elapsed < _scryfallSpacing) {
          await Future<void>.delayed(_scryfallSpacing - elapsed);
        }
      }
      _lastScryfallRequestAt = DateTime.now();
      return action();
    });
    _scryfallQueue = next.then((_) {}, onError: (_) {});
    return next;
  }

  Future<http.Response> _get(Uri uri) async {
    Future<http.Response> perform() async {
      if (uri.host == ApiConstants.scryfallHost &&
          _rateLimitedUntil != null &&
          DateTime.now().isBefore(_rateLimitedUntil!)) {
        throw const CatalogRepositoryException(CatalogErrorType.rateLimited);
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
          final retryAfterSec =
              int.tryParse(response.headers['retry-after'] ?? '') ?? 10;
          _rateLimitedUntil = DateTime.now().add(
            Duration(seconds: retryAfterSec.clamp(5, 30)),
          );
          throw const CatalogRepositoryException(CatalogErrorType.rateLimited);
        }
        if (response.statusCode >= 500) {
          throw const CatalogRepositoryException(CatalogErrorType.unavailable);
        }
        return response;
      } on CatalogRepositoryException {
        rethrow;
      } catch (error) {
        if (kDebugMode) {
          debugPrint('Catalog HTTP error ($uri): $error');
        }
        throw const CatalogRepositoryException(CatalogErrorType.offline);
      }
    }

    if (uri.host == ApiConstants.scryfallHost) {
      return _runSerializedScryfall(perform);
    }
    return perform();
  }

  Map<String, dynamic> _decodeObject(http.Response response) {
    if (response.statusCode != 200) {
      throw const CatalogRepositoryException(CatalogErrorType.unavailable);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return const {};
  }
}
