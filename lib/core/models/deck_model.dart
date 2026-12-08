class DeckCardEntry {
  const DeckCardEntry({
    required this.name,
    required this.quantity,
    this.cost = 2,
    this.estimatedUnitUsd = 4.5,
    this.imageUrl,
    this.fallbackImageUrl,
    this.isFoil = false,
    this.collectionCode,
    this.externalId,
    this.role,
    this.isSideboard = false,
    this.printedName,
    this.expansion,
    this.setCode,
    this.collectorNumber,
    this.cardType,
    this.rarity,
    this.oracleText,
    this.metadata = const {},
  });

  factory DeckCardEntry.fromJson(Map<String, dynamic> json) {
    return DeckCardEntry(
      name: json['name'] as String,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      cost: (json['cost'] as num?)?.toInt() ?? 2,
      estimatedUnitUsd: (json['estimated_unit_usd'] as num?)?.toDouble() ?? 4.5,
      imageUrl: json['image_url'] as String?,
      fallbackImageUrl: json['fallback_image_url'] as String?,
      isFoil: (json['is_foil'] as bool?) ?? false,
      collectionCode: json['collection_code'] as String?,
      externalId: json['external_id'] as String?,
      role: json['role'] as String?,
      isSideboard: (json['is_sideboard'] as bool?) ?? false,
      printedName: json['printed_name'] as String?,
      expansion: json['expansion'] as String?,
      setCode: json['set_code'] as String?,
      collectorNumber: json['collector_number'] as String?,
      cardType: json['card_type'] as String?,
      rarity: json['rarity'] as String?,
      oracleText: json['oracle_text'] as String?,
      metadata: json['metadata'] is Map
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : const {},
    );
  }

  final String name;
  final int quantity;
  final int cost;
  final double estimatedUnitUsd;
  final String? imageUrl;
  final String? fallbackImageUrl;
  final bool isFoil;
  final String? collectionCode;
  final String? externalId;
  final String? role;
  final bool isSideboard;
  final String? printedName;
  final String? expansion;
  final String? setCode;
  final String? collectorNumber;
  final String? cardType;
  final String? rarity;
  final String? oracleText;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'cost': cost,
    'estimated_unit_usd': estimatedUnitUsd,
    if (imageUrl != null) 'image_url': imageUrl,
    if (fallbackImageUrl != null) 'fallback_image_url': fallbackImageUrl,
    if (isFoil) 'is_foil': true,
    if (collectionCode != null) 'collection_code': collectionCode,
    if (externalId != null) 'external_id': externalId,
    if (role != null) 'role': role,
    if (isSideboard) 'is_sideboard': true,
    if (printedName != null) 'printed_name': printedName,
    if (expansion != null) 'expansion': expansion,
    if (setCode != null) 'set_code': setCode,
    if (collectorNumber != null) 'collector_number': collectorNumber,
    if (cardType != null) 'card_type': cardType,
    if (rarity != null) 'rarity': rarity,
    if (oracleText != null) 'oracle_text': oracleText,
    if (metadata.isNotEmpty) 'metadata': metadata,
  };

  DeckCardEntry copyWith({
    String? name,
    int? quantity,
    int? cost,
    double? estimatedUnitUsd,
    String? imageUrl,
    String? fallbackImageUrl,
    bool? isFoil,
    String? collectionCode,
    String? externalId,
    String? role,
    bool? isSideboard,
    String? printedName,
    String? expansion,
    String? setCode,
    String? collectorNumber,
    String? cardType,
    String? rarity,
    String? oracleText,
    Map<String, dynamic>? metadata,
  }) {
    return DeckCardEntry(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      cost: cost ?? this.cost,
      estimatedUnitUsd: estimatedUnitUsd ?? this.estimatedUnitUsd,
      imageUrl: imageUrl ?? this.imageUrl,
      fallbackImageUrl: fallbackImageUrl ?? this.fallbackImageUrl,
      isFoil: isFoil ?? this.isFoil,
      collectionCode: collectionCode ?? this.collectionCode,
      externalId: externalId ?? this.externalId,
      role: role ?? this.role,
      isSideboard: isSideboard ?? this.isSideboard,
      printedName: printedName ?? this.printedName,
      expansion: expansion ?? this.expansion,
      setCode: setCode ?? this.setCode,
      collectorNumber: collectorNumber ?? this.collectorNumber,
      cardType: cardType ?? this.cardType,
      rarity: rarity ?? this.rarity,
      oracleText: oracleText ?? this.oracleText,
      metadata: metadata ?? this.metadata,
    );
  }
}

class DeckModel {
  const DeckModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.gameType,
    this.format,
    this.commanderName,
    this.theme,
    required this.cardIds,
    this.entries = const [],
    required this.createdAt,
  });

  factory DeckModel.fromJson(Map<String, dynamic> json) {
    return DeckModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      gameType: json['game_type'] as String,
      format: json['format'] as String?,
      commanderName: json['commander_name'] as String?,
      theme: json['theme'] as String?,
      cardIds: List<String>.from((json['card_ids'] as List?) ?? const []),
      entries: ((json['entries'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => DeckCardEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String userId;
  final String title;
  final String gameType;
  final String? format;
  final String? commanderName;
  final String? theme;
  final List<String> cardIds;
  final List<DeckCardEntry> entries;
  final DateTime createdAt;

  int get mainboardCount => entries
      .where((e) => !e.isSideboard)
      .fold<int>(0, (sum, entry) => sum + entry.quantity);

  int get sideboardCount => entries
      .where((e) => e.isSideboard)
      .fold<int>(0, (sum, entry) => sum + entry.quantity);

  int get totalCards => entries.isEmpty ? cardIds.length : mainboardCount;

  DeckModel copyWith({
    String? title,
    String? gameType,
    String? format,
    String? commanderName,
    String? theme,
    List<String>? cardIds,
    List<DeckCardEntry>? entries,
  }) {
    return DeckModel(
      id: id,
      userId: userId,
      title: title ?? this.title,
      gameType: gameType ?? this.gameType,
      format: format ?? this.format,
      commanderName: commanderName ?? this.commanderName,
      theme: theme ?? this.theme,
      cardIds: cardIds ?? this.cardIds,
      entries: entries ?? this.entries,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'title': title,
    'game_type': gameType,
    'format': format,
    if (commanderName != null) 'commander_name': commanderName,
    if (theme != null) 'theme': theme,
    'card_ids': cardIds,
    'entries': entries.map((e) => e.toJson()).toList(),
    'created_at': createdAt.toUtc().toIso8601String(),
  };
}
