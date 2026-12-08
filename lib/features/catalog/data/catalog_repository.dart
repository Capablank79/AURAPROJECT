import '../../../core/collections/collection_registry.dart';
import '../../../core/models/deck_model.dart';
import '../../../core/models/item_model.dart';

class CatalogResult {
  const CatalogResult({
    required this.externalId,
    required this.name,
    required this.imageUrl,
    required this.collectionCode,
    required this.sourceType,
    required this.metadata,
    this.estimatedPrice,
  });

  final String externalId;
  final String name;
  final String imageUrl;
  final String collectionCode;
  final String sourceType;
  final Map<String, dynamic> metadata;
  final double? estimatedPrice;

  ItemModel toItem({
    required String binderId,
    required String userId,
    required int positionIndex,
    String condition = 'NM',
    bool isFoil = false,
  }) {
    return ItemModel(
      id: 'catalog-$collectionCode-$externalId-$positionIndex',
      binderId: binderId,
      userId: userId,
      collectionCode: collectionCode,
      sourceType: sourceType,
      externalId: externalId,
      name: name,
      imageUrl: imageUrl,
      isFoil: isFoil,
      condition: condition,
      estimatedPrice: estimatedPrice,
      positionIndex: positionIndex,
      metadata: metadata,
      createdAt: DateTime.now().toUtc(),
    );
  }
}

abstract interface class CatalogRepository {
  Future<List<CatalogResult>> search({
    required CatalogProvider provider,
    required String query,
    required String languageCode,
  });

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
  });
}

class CatalogRepositoryException implements Exception {
  const CatalogRepositoryException(this.type);

  final CatalogErrorType type;
}

enum CatalogErrorType { offline, rateLimited, unavailable }

extension DeckCardEntryCatalogX on DeckCardEntry {
  CatalogResult toCatalogResult({
    required String fallbackCollectionCode,
    String sourceType = 'api_scryfall',
  }) {
    return CatalogResult(
      collectionCode: collectionCode ?? fallbackCollectionCode,
      sourceType: sourceType,
      externalId: externalId ?? name,
      name: name,
      imageUrl: imageUrl ?? '',
      estimatedPrice: estimatedUnitUsd,
      metadata: {
        ...metadata,
        'foil_hint': isFoil,
        if (fallbackImageUrl != null) 'fallbackImageUrl': fallbackImageUrl,
        if (printedName != null) 'printedName': printedName,
        if (expansion != null) 'expansion': expansion,
        if (setCode != null) 'setCode': setCode,
        if (collectorNumber != null) 'number': collectorNumber,
        if (cardType != null) 'type': cardType,
        if (rarity != null) 'rarity': rarity,
        if (oracleText != null) 'oracleText': oracleText,
      },
    );
  }
}
