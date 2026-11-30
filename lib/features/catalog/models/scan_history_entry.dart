import '../data/catalog_repository.dart';

class ScanHistoryEntry {
  const ScanHistoryEntry({
    required this.externalId,
    required this.name,
    required this.sourceType,
    required this.collectionCode,
    required this.imageUrl,
    required this.scannedAt,
    this.estimatedPrice,
    this.oracleText,
    this.translatedText,
  });

  factory ScanHistoryEntry.fromCatalogResult(CatalogResult result) {
    final oracle =
        (result.metadata['oracleText'] ??
                result.metadata['oracle_text'] ??
                result.metadata['effect'] ??
                result.metadata['description'] ??
                '')
            .toString()
            .trim();
    return ScanHistoryEntry(
      externalId: result.externalId,
      name: result.name,
      sourceType: result.sourceType,
      collectionCode: result.collectionCode,
      imageUrl: result.imageUrl,
      estimatedPrice: result.estimatedPrice,
      oracleText: oracle.isEmpty ? null : oracle,
      scannedAt: DateTime.now().toUtc(),
    );
  }

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    return ScanHistoryEntry(
      externalId: json['external_id'] as String,
      name: json['name'] as String,
      sourceType: json['source_type'] as String? ?? 'api_scryfall',
      collectionCode: json['collection_code'] as String? ?? 'magic',
      imageUrl: json['image_url'] as String? ?? '',
      estimatedPrice: (json['estimated_price'] as num?)?.toDouble(),
      oracleText: json['oracle_text'] as String?,
      translatedText: json['translated_text'] as String?,
      scannedAt:
          DateTime.tryParse(json['scanned_at'] as String? ?? '')?.toUtc() ??
          DateTime.now().toUtc(),
    );
  }

  final String externalId;
  final String name;
  final String sourceType;
  final String collectionCode;
  final String imageUrl;
  final double? estimatedPrice;
  final String? oracleText;
  final String? translatedText;
  final DateTime scannedAt;

  Map<String, dynamic> toJson() => {
    'external_id': externalId,
    'name': name,
    'source_type': sourceType,
    'collection_code': collectionCode,
    'image_url': imageUrl,
    if (estimatedPrice != null) 'estimated_price': estimatedPrice,
    if (oracleText != null) 'oracle_text': oracleText,
    if (translatedText != null) 'translated_text': translatedText,
    'scanned_at': scannedAt.toIso8601String(),
  };

  ScanHistoryEntry copyWith({String? translatedText}) {
    return ScanHistoryEntry(
      externalId: externalId,
      name: name,
      sourceType: sourceType,
      collectionCode: collectionCode,
      imageUrl: imageUrl,
      estimatedPrice: estimatedPrice,
      oracleText: oracleText,
      translatedText: translatedText ?? this.translatedText,
      scannedAt: scannedAt,
    );
  }

  CatalogResult toCatalogResult() {
    return CatalogResult(
      externalId: externalId,
      name: name,
      imageUrl: imageUrl,
      collectionCode: collectionCode,
      sourceType: sourceType,
      estimatedPrice: estimatedPrice,
      metadata: {
        if (oracleText != null) 'oracle_text': oracleText,
      },
    );
  }
}
