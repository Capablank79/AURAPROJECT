import 'dart:ui';

import '../../../core/collections/collection_registry.dart';
import '../../../core/services/ml_kit_service.dart';
import '../data/catalog_repository.dart';

class CardScanMatch {
  const CardScanMatch({
    required this.title,
    this.collectorNumber,
    this.setCode,
    this.isToken = false,
    this.copyrightYear,
    this.artistName,
    this.powerToughness,
    this.rulesSnippet,
    this.bottomText = '',
  });

  final String title;
  final String? collectorNumber;
  final String? setCode;
  final bool isToken;
  final String? copyrightYear;
  final String? artistName;
  final String? powerToughness;
  final String? rulesSnippet;
  final String bottomText;

  bool get hasExactIdentifiers =>
      (collectorNumber != null && collectorNumber!.isNotEmpty) &&
      (setCode != null && setCode!.isNotEmpty);
}

class ScanCardParser {
  const ScanCardParser._();

  /// Centered 0.714 aspect-ratio reticle bounds in normalized [0.0, 1.0] space.
  static const Rect defaultReticleBounds = Rect.fromLTRB(0.04, 0.06, 0.96, 0.94);

  static const Set<String> setCodeStopWords = {
    'THE',
    'AND',
    'FOR',
    'CARD',
    'ILLUS',
    'WIZARDS',
    'COAST',
    'MAGIC',
    'TM',
    'INC',
    'TCG',
    'USA',
    'LTD',
    'LLC',
  };

  static final _collectorSlashRegex = RegExp(
    r'\b0*(\d{1,4})\s*/\s*(\d{2,4})(?:\s*(T))?\b',
  );
  static final _tokenLineRegex = RegExp(
    r'\b(ficha|token)\b',
    caseSensitive: false,
  );
  static final _copyrightYearRegex = RegExp(r'(?:©|c|\b)(199[3-9]|20[0-3]\d)\b');
  static final _promoNumberRegex = RegExp(r'\b([A-Z]{2,4}\d{1,4})\b');
  static final _hashNumberRegex = RegExp(r'#0*(\d{1,4})\b');
  static final _setAndNumRegex = RegExp(
    r'\b([A-Z]{2,4}[0-9]?)(?:\s+|[·•\- ])#?0*(\d{1,4})\b',
  );
  static final _setTokenRegex = RegExp(r'\b([A-Z]{3,4})\b');
  static final _manaSuffixRegex = RegExp(r'(\s*\{[WUBRGC0-9X]+\})+\s*$');
  static final _noiseHeaderRegex = RegExp(r'^[0-9/#.\-+× ]+$');
  static final _ptBoxRegex = RegExp(r'^\s*(\d{1,2}|\*)\s*/\s*(\d{1,2}|\*)\s*$');
  static final _illusRegex = RegExp(
    r'Illus\.?\s+([A-Za-z][A-Za-z .\x27\-]{3,28})',
    caseSensitive: false,
  );
  static final _artistNameRegex = RegExp(
    r'^([A-Z][a-z\x27\-]+(?:\s+[A-Z][a-z\x27\-]+){1,2})$',
  );

  static CardScanMatch parse(
    List<RecognizedTextLine> lines, {
    required CatalogProvider provider,
    Rect reticleBounds = defaultReticleBounds,
  }) {
    if (lines.isEmpty) {
      return const CardScanMatch(title: '');
    }

    String topZoneTitle = '';
    String upperHalfFallback = '';
    String? collectorNumber;
    String? setCode;
    String? copyrightYear;
    String? artistName;
    String? powerToughness;
    String? rulesSnippet;
    final bottomChunks = <String>[];
    var isToken = false;

    final rw = reticleBounds.width <= 0 ? 1.0 : reticleBounds.width;
    final rh = reticleBounds.height <= 0 ? 1.0 : reticleBounds.height;

    for (final line in lines) {
      final centerX = line.left + (line.width / 2);
      final centerY = line.top + (line.height / 2);
      if (!reticleBounds.contains(Offset(centerX, centerY))) {
        continue;
      }

      final relLeft = (line.left - reticleBounds.left) / rw;
      final relTop = (line.top - reticleBounds.top) / rh;
      final text = line.text.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (text.isEmpty) continue;

      if (_tokenLineRegex.hasMatch(text)) {
        isToken = true;
      }

      final isTopTitleZone = relTop <= 0.42 && relLeft < 0.78;
      final isBottomLeftZone = relTop >= 0.65 && relLeft < 0.62;

      if (isTopTitleZone && topZoneTitle.isEmpty) {
        final cleaned = _sanitizeTitleCandidate(text, provider: provider);
        if (cleaned.isNotEmpty) {
          topZoneTitle = cleaned;
        }
      } else if (relTop <= 0.55 && upperHalfFallback.isEmpty) {
        final cleaned = _sanitizeTitleCandidate(text, provider: provider);
        if (cleaned.isNotEmpty) {
          upperHalfFallback = cleaned;
        }
      }

      if (relTop >= 0.78 && relLeft >= 0.65 && powerToughness == null) {
        final ptMatch = _ptBoxRegex.firstMatch(text);
        if (ptMatch != null) {
          powerToughness = '${ptMatch.group(1)}/${ptMatch.group(2)}';
        }
      }

      if (relTop >= 0.54 && relTop <= 0.84 && rulesSnippet == null) {
        final cleanRule = text.replaceAll('"', '').trim();
        if (cleanRule.length >= 14 &&
            cleanRule.contains(' ') &&
            !_ptBoxRegex.hasMatch(cleanRule) &&
            !_noiseHeaderRegex.hasMatch(cleanRule)) {
          rulesSnippet = cleanRule.length > 36
              ? cleanRule.substring(0, 36).trim()
              : cleanRule;
        }
      }

      if (relTop >= 0.65) {
        bottomChunks.add(text);
        final yearMatch = _copyrightYearRegex.firstMatch(text);
        if (yearMatch != null) {
          copyrightYear ??= yearMatch.group(1);
        }
        if (artistName == null) {
          final illus = _illusRegex.firstMatch(text);
          if (illus != null) {
            artistName = illus.group(1)?.trim();
          } else {
            final stripped = text
                .replaceAll(_copyrightYearRegex, '')
                .replaceAll(RegExp(r'[©®™•·\d/#]'), ' ')
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
            final artistMatch = _artistNameRegex.firstMatch(stripped);
            if (artistMatch != null) {
              artistName = artistMatch.group(1);
            }
          }
        }
      }

      if (isBottomLeftZone) {
        final slashMatch = _collectorSlashRegex.firstMatch(text);
        if (slashMatch != null) {
          final denom = int.tryParse(slashMatch.group(2) ?? '') ?? 0;
          if (denom >= 15) {
            collectorNumber ??= slashMatch.group(1);
            if (slashMatch.group(3) != null) {
              isToken = true;
            }
          }
        }
        collectorNumber ??= _extractCollectorNumber(text);

        final setNumMatch = _setAndNumRegex.firstMatch(text);
        if (setNumMatch != null) {
          final candidateSet = setNumMatch.group(1)?.toUpperCase();
          if (candidateSet != null && !setCodeStopWords.contains(candidateSet)) {
            setCode ??= candidateSet;
          }
          collectorNumber ??= setNumMatch.group(2);
        }

        if (setCode == null) {
          for (final token in _setTokenRegex.allMatches(text)) {
            final upper = token.group(1)!;
            if (!setCodeStopWords.contains(upper)) {
              setCode = upper;
              break;
            }
          }
        }
      }
    }

    return CardScanMatch(
      title: topZoneTitle.isNotEmpty ? topZoneTitle : upperHalfFallback,
      collectorNumber: collectorNumber,
      setCode: setCode,
      isToken: isToken,
      copyrightYear: copyrightYear,
      artistName: artistName,
      powerToughness: powerToughness,
      rulesSnippet: rulesSnippet,
      bottomText: bottomChunks.join(' ').toLowerCase(),
    );
  }

  static String? _extractCollectorNumber(String text) {
    final slashMatch = _collectorSlashRegex.firstMatch(text);
    if (slashMatch != null) {
      final denom = int.tryParse(slashMatch.group(2) ?? '') ?? 0;
      if (denom >= 15) {
        return slashMatch.group(1);
      }
    }

    final promoMatch = _promoNumberRegex.firstMatch(text);
    if (promoMatch != null) return promoMatch.group(1)?.toUpperCase();

    final hashMatch = _hashNumberRegex.firstMatch(text);
    if (hashMatch != null) return hashMatch.group(1);

    return null;
  }

  static String _sanitizeTitleCandidate(
    String raw, {
    required CatalogProvider provider,
  }) {
    var cleaned = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    cleaned = cleaned.replaceAll(_manaSuffixRegex, '').trim();
    if (cleaned.length < 2 || _noiseHeaderRegex.hasMatch(cleaned)) {
      return '';
    }
    if (cleaned.length > 60) {
      return cleaned.substring(0, 60).trim();
    }
    return cleaned;
  }

  static List<CatalogResult> rankCandidates(
    List<CatalogResult> candidates,
    CardScanMatch match,
  ) {
    if (candidates.length <= 1) {
      return candidates;
    }
    final targetNum = normalizeCollectorNumber(match.collectorNumber);
    final targetSet = match.setCode?.trim().toUpperCase();
    final targetTitle = match.title.trim().toLowerCase();

    final scored = candidates.asMap().entries.map((entry) {
      final idx = entry.key;
      final item = entry.value;
      var score = 0;

      if (targetTitle.isNotEmpty &&
          item.name.trim().toLowerCase() == targetTitle) {
        score += 25;
      }
      if (targetNum != null) {
        final itemNum = normalizeCollectorNumber(
          item.metadata['number']?.toString(),
        );
        if (itemNum == targetNum) {
          score += 65;
        }
      }
      if (targetSet != null && targetSet.isNotEmpty) {
        final rawSet = (item.metadata['setCode'] ??
                item.metadata['set_code'] ??
                item.metadata['set'] ??
                item.metadata['expansion'] ??
                '')
            .toString()
            .trim()
            .toUpperCase();
        if (rawSet == targetSet ||
            (rawSet.length >= 3 && rawSet.contains(targetSet))) {
          score += 45;
        }
      }
      if (match.copyrightYear != null) {
        final releasedAt = item.metadata['releasedAt']?.toString() ?? '';
        if (releasedAt.startsWith(match.copyrightYear!)) {
          score += 30;
        }
      }
      if (match.bottomText.isNotEmpty) {
        final artist = (item.metadata['artist']?.toString() ?? '')
            .trim()
            .toLowerCase();
        if (artist.length >= 4) {
          final lastWord = artist.split(RegExp(r'\s+')).last;
          if (lastWord.length >= 4 && match.bottomText.contains(lastWord)) {
            score += 25;
          }
        }
      }
      return (item: item, score: score, index: idx);
    }).toList();

    scored.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.index.compareTo(b.index);
    });
    return scored.map((e) => e.item).toList();
  }

  static String? normalizeCollectorNumber(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final slashIdx = trimmed.indexOf('/');
    final base = slashIdx >= 0 ? trimmed.substring(0, slashIdx).trim() : trimmed;
    final noZero = base.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    return noZero.isEmpty ? base.toUpperCase() : noZero.toUpperCase();
  }
}

class ScanFrameStabilizer {
  String? _lastKey;
  int _consecutiveCount = 0;

  CardScanMatch? ingest(CardScanMatch match) {
    final normalizedTitle = match.title.trim().toLowerCase();
    final normalizedSet = match.setCode?.trim().toUpperCase() ?? '';
    final normalizedNum =
        ScanCardParser.normalizeCollectorNumber(match.collectorNumber) ?? '';

    final hasValidTitle = normalizedTitle.length >= 2;
    final hasSetAndNum = normalizedSet.isNotEmpty && normalizedNum.isNotEmpty;

    if (!hasValidTitle && !hasSetAndNum) {
      reset();
      return null;
    }

    final key = hasSetAndNum
        ? 'id:$normalizedSet:$normalizedNum'
        : 'title:$normalizedTitle';

    if (key == _lastKey || _isFuzzyTitleMatch(_lastKey, key)) {
      _consecutiveCount += 1;
    } else {
      _lastKey = key;
      _consecutiveCount = 1;
    }

    if (_consecutiveCount >= 2) {
      return match;
    }
    return null;
  }

  bool _isFuzzyTitleMatch(String? prevKey, String nextKey) {
    if (prevKey == null ||
        !prevKey.startsWith('title:') ||
        !nextKey.startsWith('title:')) {
      return false;
    }
    final a = prevKey.substring(6);
    final b = nextKey.substring(6);
    if (a.length < 4 || b.length < 4) return false;
    final prefixLen = a.length < b.length ? (a.length * 0.7).floor() : (b.length * 0.7).floor();
    return prefixLen >= 3 && a.substring(0, prefixLen) == b.substring(0, prefixLen);
  }

  void reset() {
    _lastKey = null;
    _consecutiveCount = 0;
  }
}
