import 'catalog_repository.dart';

abstract final class CatalogMappers {
  static List<CatalogResult> fromScryfall(Map<String, dynamic> json) {
    final cards = json['data'];
    if (cards is! List) {
      return const [];
    }
    return cards
        .whereType<Map>()
        .map((raw) => fromScryfallCard(Map<String, dynamic>.from(raw)))
        .whereType<CatalogResult>()
        .toList();
  }

  static CatalogResult? fromScryfallCard(Map<String, dynamic> card) {
    final externalId = card['id']?.toString() ?? '';
    final name = card['name']?.toString() ?? '';
    if (externalId.isEmpty || name.isEmpty) {
      return null;
    }
    final imageUris = card['image_uris'] as Map?;
    final cardFaces = card['card_faces'] as List?;
    final fallbackFaceUris =
        (cardFaces != null && cardFaces.isNotEmpty && cardFaces.first is Map)
        ? (cardFaces.first as Map)['image_uris'] as Map?
        : null;

    final finish = extractScryfallFinishPrices(card['prices'] as Map?);
    final resolvedPrice = finish.normal ?? finish.foil;
    final foilOnly = finish.normal == null && finish.foil != null;
    final cmc = (card['cmc'] as num?)?.toInt();
    final mvidList = card['multiverse_ids'] as List?;
    final multiverseId = (mvidList != null && mvidList.isNotEmpty)
        ? int.tryParse(mvidList.first.toString())
        : null;
    final fallbackImageUrl = (multiverseId != null && multiverseId > 0)
        ? 'https://gatherer.wizards.com/Handlers/Image.ashx?multiverseid=$multiverseId&type=card'
        : null;

    final firstFace = (cardFaces != null &&
            cardFaces.isNotEmpty &&
            cardFaces.first is Map)
        ? cardFaces.first as Map
        : null;
    final printedType =
        card['printed_type_line']?.toString() ??
        firstFace?['printed_type_line']?.toString();
    final facePrintedText = _joinFaces(cardFaces, 'printed_text');
    final faceOracleText = _joinFaces(cardFaces, 'oracle_text');
    final printedText = card['printed_text']?.toString() ?? facePrintedText;
    final oracleText =
        card['oracle_text']?.toString() ?? printedText ?? faceOracleText;
    final manaCost =
        card['mana_cost']?.toString() ?? firstFace?['mana_cost']?.toString();
    final power =
        card['power']?.toString() ?? firstFace?['power']?.toString();
    final toughness =
        card['toughness']?.toString() ?? firstFace?['toughness']?.toString();
    final loyalty =
        card['loyalty']?.toString() ?? firstFace?['loyalty']?.toString();
    final flavorText =
        card['flavor_text']?.toString() ??
        _joinFaces(cardFaces, 'flavor_text');

    return CatalogResult(
      externalId: externalId,
      name: name,
      imageUrl: _pickBestImageUrl(imageUris) ??
          _pickBestImageUrl(fallbackFaceUris) ??
          '',
      collectionCode: 'magic',
      sourceType: 'api_scryfall',
      estimatedPrice: resolvedPrice,
      metadata: {
        'oracleId': ?card['oracle_id']?.toString(),
        'lang': ?card['lang']?.toString(),
        'printedName': ?card['printed_name']?.toString(),
        'printedType': ?printedType,
        'printedText': ?printedText,
        'flavorText': ?flavorText,
        'manaCost': ?manaCost,
        'power': ?power,
        'toughness': ?toughness,
        'loyalty': ?loyalty,
        'releasedAt': ?card['released_at']?.toString(),
        'expansion': card['set_name']?.toString(),
        'setCode': card['set']?.toString(),
        'number': card['collector_number']?.toString(),
        'rarity': card['rarity']?.toString(),
        'type': card['type_line']?.toString(),
        'artist': card['artist']?.toString(),
        'cmc': ?cmc,
        'multiverseId': ?multiverseId,
        'fallbackImageUrl': ?fallbackImageUrl,
        'oracleText': oracleText,
        if (finish.normal != null) 'priceNormal': finish.normal,
        if (finish.foil != null) 'priceFoil': finish.foil,
        'foilOnly': foilOnly,
      },
    );
  }

  static ({double? normal, double? foil}) extractScryfallFinishPrices(
    Map? prices,
  ) {
    if (prices == null) {
      return (normal: null, foil: null);
    }
    final usd = double.tryParse(prices['usd']?.toString() ?? '');
    final eur = double.tryParse(prices['eur']?.toString() ?? '');
    final usdFoil = double.tryParse(prices['usd_foil']?.toString() ?? '');
    final usdEtched = double.tryParse(prices['usd_etched']?.toString() ?? '');
    final eurFoil = double.tryParse(prices['eur_foil']?.toString() ?? '');

    final normal =
        usd ??
        (eur != null ? double.parse((eur * 1.08).toStringAsFixed(2)) : null);
    final foil =
        usdFoil ??
        usdEtched ??
        (eurFoil != null
            ? double.parse((eurFoil * 1.08).toStringAsFixed(2))
            : null);
    return (normal: normal, foil: foil);
  }

  static String? _pickBestImageUrl(Map? uris) {
    if (uris == null) return null;
    for (final key in const ['normal', 'large', 'small', 'png', 'border_crop']) {
      final value = uris[key]?.toString().trim();
      if (value != null && value.isNotEmpty) {
        return value;
      }
    }
    return null;
  }

  static String? _joinFaces(List? faces, String key) {
    if (faces == null || faces.isEmpty) return null;
    final parts = faces
        .whereType<Map>()
        .map((f) => f[key]?.toString().trim())
        .whereType<String>()
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return null;
    return parts.join('\n—\n');
  }
}
