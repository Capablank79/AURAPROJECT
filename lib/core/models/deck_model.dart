class DeckCardEntry {
  const DeckCardEntry({
    required this.name,
    required this.quantity,
    this.cost = 2,
    this.estimatedUnitUsd = 4.5,
    this.imageUrl,
    this.isFoil = false,
    this.collectionCode,
    this.externalId,
    this.role,
    this.isSideboard = false,
  });

  factory DeckCardEntry.fromJson(Map<String, dynamic> json) {
    return DeckCardEntry(
      name: json['name'] as String,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      cost: (json['cost'] as num?)?.toInt() ?? 2,
      estimatedUnitUsd: (json['estimated_unit_usd'] as num?)?.toDouble() ?? 4.5,
      imageUrl: json['image_url'] as String?,
      isFoil: (json['is_foil'] as bool?) ?? false,
      collectionCode: json['collection_code'] as String?,
      externalId: json['external_id'] as String?,
      role: json['role'] as String?,
      isSideboard: (json['is_sideboard'] as bool?) ?? false,
    );
  }

  final String name;
  final int quantity;
  final int cost;
  final double estimatedUnitUsd;
  final String? imageUrl;
  final bool isFoil;
  final String? collectionCode;
  final String? externalId;
  final String? role;
  final bool isSideboard;

  Map<String, dynamic> toJson() => {
    'name': name,
    'quantity': quantity,
    'cost': cost,
    'estimated_unit_usd': estimatedUnitUsd,
    if (imageUrl != null) 'image_url': imageUrl,
    if (isFoil) 'is_foil': true,
    if (collectionCode != null) 'collection_code': collectionCode,
    if (externalId != null) 'external_id': externalId,
    if (role != null) 'role': role,
    if (isSideboard) 'is_sideboard': true,
  };

  DeckCardEntry copyWith({
    String? name,
    int? quantity,
    int? cost,
    double? estimatedUnitUsd,
    String? imageUrl,
    bool? isFoil,
    String? collectionCode,
    String? externalId,
    String? role,
    bool? isSideboard,
  }) {
    return DeckCardEntry(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      cost: cost ?? this.cost,
      estimatedUnitUsd: estimatedUnitUsd ?? this.estimatedUnitUsd,
      imageUrl: imageUrl ?? this.imageUrl,
      isFoil: isFoil ?? this.isFoil,
      collectionCode: collectionCode ?? this.collectionCode,
      externalId: externalId ?? this.externalId,
      role: role ?? this.role,
      isSideboard: isSideboard ?? this.isSideboard,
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
