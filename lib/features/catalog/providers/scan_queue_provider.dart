import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/item_model.dart';
import '../../../core/providers/app_providers.dart';
import '../data/catalog_repository.dart';

const String _scanQueuePrefsKey = 'auradeck_scan_queue_v1';

class ScanQueueItem {
  const ScanQueueItem({
    required this.card,
    this.quantity = 1,
    this.isFoil = false,
    this.condition = 'NM',
  });

  factory ScanQueueItem.fromJson(Map<String, dynamic> json) {
    return ScanQueueItem(
      card: CatalogResult(
        externalId: json['external_id'] as String,
        name: json['name'] as String,
        imageUrl: json['image_url'] as String? ?? '',
        collectionCode: json['collection_code'] as String? ?? 'magic',
        sourceType: json['source_type'] as String? ?? 'api_scryfall',
        estimatedPrice: (json['estimated_price'] as num?)?.toDouble(),
        metadata: json['metadata'] is Map
            ? Map<String, dynamic>.from(json['metadata'] as Map)
            : const {},
      ),
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      isFoil: json['is_foil'] as bool? ?? false,
      condition: json['condition'] as String? ?? 'NM',
    );
  }

  final CatalogResult card;
  final int quantity;
  final bool isFoil;
  final String condition;

  ScanQueueItem copyWith({int? quantity, bool? isFoil, String? condition}) {
    return ScanQueueItem(
      card: card,
      quantity: quantity ?? this.quantity,
      isFoil: isFoil ?? this.isFoil,
      condition: condition ?? this.condition,
    );
  }

  Map<String, dynamic> toJson() => {
    'external_id': card.externalId,
    'name': card.name,
    'image_url': card.imageUrl,
    'collection_code': card.collectionCode,
    'source_type': card.sourceType,
    if (card.estimatedPrice != null) 'estimated_price': card.estimatedPrice,
    'metadata': card.metadata,
    'quantity': quantity,
    'is_foil': isFoil,
    'condition': condition,
  };

  List<ItemModel> toItemModels({
    required String binderId,
    required String userId,
    required int startPosition,
  }) {
    return List.generate(
      quantity,
      (offset) => card.toItem(
        binderId: binderId,
        userId: userId,
        positionIndex: startPosition + offset,
        condition: condition,
        isFoil: isFoil,
      ),
    );
  }
}

class ScanQueueState {
  const ScanQueueState({this.items = const []});

  final List<ScanQueueItem> items;

  int get totalCount => items.fold<int>(0, (sum, i) => sum + i.quantity);

  double get totalEstimatedUsd => items.fold<double>(
    0,
    (sum, i) => sum + ((i.card.estimatedPrice ?? 0) * i.quantity),
  );
}

class ScanQueueNotifier extends Notifier<ScanQueueState> {
  static const Duration defaultCooldown = Duration(milliseconds: 1800);

  SharedPreferences? _prefs;
  final Map<String, DateTime> _lastSeenByExternalId = {};

  @override
  ScanQueueState build() {
    try {
      _prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      _prefs = null;
    }
    return ScanQueueState(items: _load());
  }

  List<ScanQueueItem> _load() {
    final raw = _prefs?.getString(_scanQueuePrefsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => ScanQueueItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<ScanQueueItem> items) async {
    await _prefs?.setString(
      _scanQueuePrefsKey,
      jsonEncode(items.map((e) => e.toJson()).toList(growable: false)),
    );
  }

  /// Encola una carta con anti-rebote de 1.8s por `externalId`.
  /// Devuelve `true` si se agregó/incrementó, `false` si fue ignorada por cooldown.
  bool enqueue(
    CatalogResult card, {
    bool isFoil = false,
    String condition = 'NM',
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    final key = '${card.externalId}|$isFoil|$condition';
    final previous = _lastSeenByExternalId[key];
    if (previous != null && timestamp.difference(previous) < defaultCooldown) {
      return false;
    }
    _lastSeenByExternalId[key] = timestamp;

    final next = List<ScanQueueItem>.from(state.items);
    final idx = next.indexWhere(
      (i) =>
          i.card.externalId == card.externalId &&
          i.isFoil == isFoil &&
          i.condition == condition,
    );
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(quantity: next[idx].quantity + 1);
    } else {
      next.add(
        ScanQueueItem(card: card, isFoil: isFoil, condition: condition),
      );
    }
    state = ScanQueueState(items: next);
    _persist(next);
    return true;
  }

  void updateQuantity(int index, int delta) {
    if (index < 0 || index >= state.items.length) return;
    final next = List<ScanQueueItem>.from(state.items);
    final qty = next[index].quantity + delta;
    if (qty <= 0) {
      next.removeAt(index);
    } else {
      next[index] = next[index].copyWith(quantity: qty);
    }
    state = ScanQueueState(items: next);
    _persist(next);
  }

  void toggleFoil(int index) {
    if (index < 0 || index >= state.items.length) return;
    final next = List<ScanQueueItem>.from(state.items);
    next[index] = next[index].copyWith(isFoil: !next[index].isFoil);
    state = ScanQueueState(items: next);
    _persist(next);
  }

  void setCondition(int index, String condition) {
    if (index < 0 || index >= state.items.length) return;
    final next = List<ScanQueueItem>.from(state.items);
    next[index] = next[index].copyWith(condition: condition);
    state = ScanQueueState(items: next);
    _persist(next);
  }

  Future<void> clear() async {
    _lastSeenByExternalId.clear();
    state = const ScanQueueState();
    await _prefs?.remove(_scanQueuePrefsKey);
  }
}

final scanQueueProvider =
    NotifierProvider<ScanQueueNotifier, ScanQueueState>(
      ScanQueueNotifier.new,
    );
