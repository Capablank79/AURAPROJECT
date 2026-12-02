import 'catalog_repository.dart';

abstract final class CatalogMappers {
  static List<CatalogResult> fromTcgdex(Map<String, dynamic> json) {
    final cards = json['cards'];
    if (cards is! List) {
      return const [];
    }
    return cards
        .whereType<Map>()
        .map((raw) {
          final card = Map<String, dynamic>.from(raw);
          final image = card['image'];
          final finish = extractTcgdexFinishPrices(card['pricing']);
          final estimated = finish.normal ?? finish.foil;
          final foilOnly = finish.normal == null && finish.foil != null;
          final setMap = card['set'] as Map?;
          return CatalogResult(
            externalId: card['id']?.toString() ?? '',
            name: card['name']?.toString() ?? '',
            imageUrl: image is String ? '$image/high.webp' : '',
            collectionCode: 'pokemon',
            sourceType: 'api_tcgdex',
            estimatedPrice: estimated,
            metadata: {
              'expansion': setMap?['name']?.toString() ?? 'Unknown',
              if (setMap?['id'] != null) 'setCode': setMap!['id'].toString(),
              'number': card['localId']?.toString(),
              'rarity': card['rarity']?.toString(),
              'type': (card['types'] as List?)?.join(', '),
              'artist': card['illustrator']?.toString(),
              if (finish.normal != null) 'priceNormal': finish.normal,
              if (finish.foil != null) 'priceFoil': finish.foil,
              'foilOnly': foilOnly,
            },
          );
        })
        .where((card) => card.externalId.isNotEmpty && card.name.isNotEmpty)
        .toList();
  }

  static CatalogResult fromTcgdexDetail(
    Map<String, dynamic> decoded, {
    CatalogResult? fallback,
  }) {
    var finish = extractTcgdexFinishPrices(decoded['pricing']);
    if (finish.normal == null &&
        finish.foil == null &&
        decoded['variants_detailed'] is List) {
      final variants = decoded['variants_detailed'] as List;
      if (variants.isNotEmpty && variants.first is Map) {
        finish = extractTcgdexFinishPrices(
          (variants.first as Map)['pricing'],
        );
      }
    }

    final setMap = decoded['set'] as Map?;
    final setName = setMap?['name']?.toString();
    final setId = setMap?['id']?.toString();
    final attacks = decoded['attacks'];
    final attackLines = <String>[];
    if (attacks is List) {
      for (final atk in attacks.whereType<Map>()) {
        final name = atk['name']?.toString() ?? '';
        final effect = atk['effect']?.toString() ?? '';
        final damage = atk['damage']?.toString() ?? '';
        final header = damage.isNotEmpty ? '$name ($damage)' : name;
        if (header.isNotEmpty) {
          attackLines.add(effect.isNotEmpty ? '$header: $effect' : header);
        }
      }
    }

    final updatedMeta = Map<String, dynamic>.from(fallback?.metadata ?? {});
    if (setName != null && setName.isNotEmpty) {
      updatedMeta['expansion'] = setName;
    }
    if (setId != null && setId.isNotEmpty) {
      updatedMeta['setCode'] = setId;
    }
    if (decoded['localId'] != null) {
      updatedMeta['number'] = decoded['localId'].toString();
    }
    if (decoded['rarity'] != null) {
      updatedMeta['rarity'] = decoded['rarity'].toString();
    }
    if (decoded['types'] is List) {
      updatedMeta['type'] = (decoded['types'] as List).join(', ');
    }
    if (attackLines.isNotEmpty) {
      updatedMeta['oracleText'] = attackLines.join('\n');
    }
    if (finish.normal != null) {
      updatedMeta['priceNormal'] = finish.normal;
    }
    if (finish.foil != null) {
      updatedMeta['priceFoil'] = finish.foil;
    }
    final priceNormal = updatedMeta['priceNormal'] as double?;
    final priceFoil = updatedMeta['priceFoil'] as double?;
    updatedMeta['foilOnly'] = priceNormal == null && priceFoil != null;

    final image = decoded['image'];
    final imageUrl = fallback?.imageUrl.isNotEmpty == true
        ? fallback!.imageUrl
        : (image is String ? '$image/high.webp' : '');

    return CatalogResult(
      externalId: decoded['id']?.toString() ?? fallback?.externalId ?? '',
      name: decoded['name']?.toString() ?? fallback?.name ?? '',
      imageUrl: imageUrl,
      collectionCode: 'pokemon',
      sourceType: 'api_tcgdex',
      estimatedPrice: priceNormal ?? priceFoil ?? fallback?.estimatedPrice,
      metadata: updatedMeta,
    );
  }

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

    return CatalogResult(
      externalId: externalId,
      name: name,
      imageUrl:
          imageUris?['normal']?.toString() ??
          imageUris?['small']?.toString() ??
          fallbackFaceUris?['normal']?.toString() ??
          '',
      collectionCode: 'magic',
      sourceType: 'api_scryfall',
      estimatedPrice: resolvedPrice,
      metadata: {
        'expansion': card['set_name']?.toString(),
        'setCode': card['set']?.toString(),
        'number': card['collector_number']?.toString(),
        'rarity': card['rarity']?.toString(),
        'type': card['type_line']?.toString(),
        'artist': card['artist']?.toString(),
        'oracleText':
            card['oracle_text']?.toString() ??
            card['printed_text']?.toString() ??
            (cardFaces != null &&
                    cardFaces.isNotEmpty &&
                    cardFaces.first is Map
                ? (cardFaces.first as Map)['oracle_text']?.toString()
                : null),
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
        usd ?? (eur != null ? double.parse((eur * 1.08).toStringAsFixed(2)) : null);
    final foil =
        usdFoil ??
        usdEtched ??
        (eurFoil != null ? double.parse((eurFoil * 1.08).toStringAsFixed(2)) : null);
    return (normal: normal, foil: foil);
  }

  static List<CatalogResult> fromYgoprodeck(Map<String, dynamic> json) {
    final cards = json['data'];
    if (cards is! List) {
      return const [];
    }
    return cards
        .whereType<Map>()
        .map((raw) {
          final card = Map<String, dynamic>.from(raw);
          final images = card['card_images'] as List?;
          final firstImage =
              (images != null && images.isNotEmpty && images.first is Map)
              ? images.first as Map
              : null;
          final sets = card['card_sets'] as List?;
          final firstSet =
              (sets != null && sets.isNotEmpty && sets.first is Map)
              ? sets.first as Map
              : null;
          final prices = card['card_prices'] as List?;
          final firstPrice =
              (prices != null && prices.isNotEmpty && prices.first is Map)
              ? prices.first as Map
              : null;
          final rawUsd =
              firstPrice?['tcgplayer_price']?.toString() ??
              firstPrice?['cardmarket_price']?.toString() ??
              '';
          final parsedPrice = double.tryParse(rawUsd);

          return CatalogResult(
            externalId: card['id']?.toString() ?? '',
            name: card['name']?.toString() ?? '',
            imageUrl:
                firstImage?['image_url']?.toString() ??
                firstImage?['image_url_small']?.toString() ??
                '',
            collectionCode: 'yugioh',
            sourceType: 'api_ygoprodeck',
            estimatedPrice: parsedPrice != null && parsedPrice > 0
                ? parsedPrice
                : null,
            metadata: {
              'expansion': firstSet?['set_name']?.toString(),
              'number': firstSet?['set_code']?.toString(),
              'rarity': firstSet?['set_rarity']?.toString(),
              'type': card['type']?.toString(),
              'oracleText': card['desc']?.toString(),
            },
          );
        })
        .where((card) => card.externalId.isNotEmpty && card.name.isNotEmpty)
        .toList();
  }

  static double? extractTcgdexPrice(dynamic pricing) {
    final finish = extractTcgdexFinishPrices(pricing);
    return finish.normal ?? finish.foil;
  }

  static ({double? normal, double? foil}) extractTcgdexFinishPrices(
    dynamic pricing,
  ) {
    if (pricing is! Map) {
      return (normal: null, foil: null);
    }
    double? normal;
    double? foil;
    final tcgplayer = pricing['tcgplayer'];
    if (tcgplayer is Map) {
      normal = _readTcgplayerVariantPrice(tcgplayer['normal']);
      foil =
          _readTcgplayerVariantPrice(tcgplayer['holofoil']) ??
          _readTcgplayerVariantPrice(tcgplayer['reverse-holofoil']);
    }
    final cardmarket = pricing['cardmarket'];
    if (normal == null && cardmarket is Map) {
      final eur =
          (cardmarket['trend'] as num?)?.toDouble() ??
          (cardmarket['avg'] as num?)?.toDouble() ??
          (cardmarket['low'] as num?)?.toDouble();
      if (eur != null && eur > 0) {
        normal = double.parse((eur * 1.08).toStringAsFixed(2));
      }
    }
    return (normal: normal, foil: foil);
  }

  static double? _readTcgplayerVariantPrice(dynamic node) {
    if (node is! Map) return null;
    final price =
        (node['marketPrice'] as num?)?.toDouble() ??
        (node['midPrice'] as num?)?.toDouble() ??
        (node['lowPrice'] as num?)?.toDouble();
    return (price != null && price > 0) ? price : null;
  }
}
