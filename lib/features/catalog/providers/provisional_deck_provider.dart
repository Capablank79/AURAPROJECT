import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/binder_model.dart';
import '../../../core/models/deck_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../auth/providers/auth_providers.dart';
import '../../binder/data/repositories/binder_repository.dart';
import '../../binder/domain/binder_slot_helper.dart';
import '../../binder/providers/binder_providers.dart';
import '../data/catalog_repository.dart';
import 'scan_history_provider.dart';

const String _provisionalDeckPrefsKey = 'auradeck_provisional_deck_v1';

String provisionalEntryKey(DeckCardEntry entry) =>
    '${entry.name.trim().toLowerCase()}::${entry.isFoil}::${entry.collectionCode ?? ''}';

class ProvisionalDeckState {
  const ProvisionalDeckState({
    this.title = '',
    this.gameType = 'magic',
    this.entries = const [],
  });

  final String title;
  final String gameType;
  final List<DeckCardEntry> entries;

  int get totalCards =>
      entries.fold<int>(0, (sum, entry) => sum + entry.quantity);

  double get totalEstimatedUsd => entries.fold<double>(
    0,
    (sum, entry) => sum + (entry.estimatedUnitUsd * entry.quantity),
  );

  ProvisionalDeckState copyWith({
    String? title,
    String? gameType,
    List<DeckCardEntry>? entries,
  }) {
    return ProvisionalDeckState(
      title: title ?? this.title,
      gameType: gameType ?? this.gameType,
      entries: entries ?? this.entries,
    );
  }
}

class ProvisionalDeckController extends Notifier<ProvisionalDeckState> {
  SharedPreferences? _prefs;

  @override
  ProvisionalDeckState build() {
    try {
      _prefs = ref.read(sharedPreferencesProvider);
    } catch (_) {
      _prefs = null;
    }
    ref.listen(authStateProvider, (prev, next) {
      if (prev != null && next == null) {
        clear();
        ref.read(scanHistoryProvider.notifier).clear();
      }
    });
    return _load();
  }

  ProvisionalDeckState _load() {
    final raw = _prefs?.getString(_provisionalDeckPrefsKey);
    if (raw == null || raw.isEmpty) return const ProvisionalDeckState();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const ProvisionalDeckState();
      final map = Map<String, dynamic>.from(decoded);
      final rawEntries = (map['entries'] as List?) ?? const [];
      return ProvisionalDeckState(
        title: map['title'] as String? ?? '',
        gameType: map['game_type'] as String? ?? 'magic',
        entries: rawEntries
            .whereType<Map>()
            .map((e) => DeckCardEntry.fromJson(Map<String, dynamic>.from(e)))
            .toList(growable: false),
      );
    } catch (_) {
      return const ProvisionalDeckState();
    }
  }

  Future<void> _persist(ProvisionalDeckState next) async {
    await _prefs?.setString(
      _provisionalDeckPrefsKey,
      jsonEncode({
        'title': next.title,
        'game_type': next.gameType,
        'entries': next.entries.map((e) => e.toJson()).toList(growable: false),
      }),
    );
  }

  void setTitle(String title) {
    final next = state.copyWith(title: title);
    state = next;
    _persist(next);
  }

  void setGameType(String gameType) {
    final next = state.copyWith(gameType: gameType);
    state = next;
    _persist(next);
  }

  void addScannedCard(CatalogResult card, {bool isFoil = false}) {
    final normalized = card.name.trim();
    if (normalized.isEmpty) {
      return;
    }
    final foil = isFoil || card.metadata['foil_hint'] == true;
    final code = card.collectionCode.isNotEmpty
        ? card.collectionCode
        : state.gameType;
    final next = List<DeckCardEntry>.from(state.entries);
    final idx = next.indexWhere(
      (e) =>
          e.name.toLowerCase() == normalized.toLowerCase() &&
          e.isFoil == foil &&
          (e.collectionCode ?? state.gameType) == code,
    );
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(
        quantity: next[idx].quantity + 1,
        imageUrl: (next[idx].imageUrl != null && next[idx].imageUrl!.isNotEmpty)
            ? next[idx].imageUrl
            : card.imageUrl,
        fallbackImageUrl:
            next[idx].fallbackImageUrl ??
            card.metadata['fallbackImageUrl']?.toString(),
        externalId: next[idx].externalId ?? card.externalId,
        printedName:
            next[idx].printedName ?? card.metadata['printedName']?.toString(),
        expansion:
            next[idx].expansion ?? card.metadata['expansion']?.toString(),
        setCode: next[idx].setCode ?? card.metadata['setCode']?.toString(),
        collectorNumber:
            next[idx].collectorNumber ?? card.metadata['number']?.toString(),
        cardType: next[idx].cardType ?? card.metadata['type']?.toString(),
        rarity: next[idx].rarity ?? card.metadata['rarity']?.toString(),
        oracleText:
            next[idx].oracleText ?? card.metadata['oracleText']?.toString(),
        metadata: next[idx].metadata.isNotEmpty
            ? next[idx].metadata
            : card.metadata,
      );
    } else {
      next.add(
        DeckCardEntry(
          name: normalized,
          quantity: 1,
          estimatedUnitUsd: card.estimatedPrice ?? 4.5,
          imageUrl: card.imageUrl,
          fallbackImageUrl: card.metadata['fallbackImageUrl']?.toString(),
          isFoil: foil,
          collectionCode: code,
          externalId: card.externalId,
          printedName: card.metadata['printedName']?.toString(),
          expansion: card.metadata['expansion']?.toString(),
          setCode: card.metadata['setCode']?.toString(),
          collectorNumber: card.metadata['number']?.toString(),
          cardType: card.metadata['type']?.toString(),
          rarity: card.metadata['rarity']?.toString(),
          oracleText: card.metadata['oracleText']?.toString(),
          metadata: card.metadata,
        ),
      );
    }
    final nextState = state.copyWith(entries: next);
    state = nextState;
    _persist(nextState);
  }

  void updateEntry(
    int index, {
    bool? isFoil,
    double? estimatedUnitUsd,
  }) {
    if (index < 0 || index >= state.entries.length) return;
    final next = List<DeckCardEntry>.from(state.entries);
    next[index] = next[index].copyWith(
      isFoil: isFoil ?? next[index].isFoil,
      estimatedUnitUsd: estimatedUnitUsd ?? next[index].estimatedUnitUsd,
    );
    final nextState = state.copyWith(entries: next);
    state = nextState;
    _persist(nextState);
  }

  void updateQuantity(int index, int delta) {
    if (index < 0 || index >= state.entries.length) {
      return;
    }
    final next = List<DeckCardEntry>.from(state.entries);
    final qty = next[index].quantity + delta;
    if (qty <= 0) {
      next.removeAt(index);
    } else {
      next[index] = next[index].copyWith(quantity: qty);
    }
    final nextState = state.copyWith(entries: next);
    state = nextState;
    _persist(nextState);
  }

  void toggleFoil(int index) {
    if (index < 0 || index >= state.entries.length) {
      return;
    }
    final next = List<DeckCardEntry>.from(state.entries);
    final current = next[index];
    final toggled = current.copyWith(isFoil: !current.isFoil);
    final targetKey = provisionalEntryKey(toggled);
    final duplicateIdx = next.indexWhere(
      (e) => provisionalEntryKey(e) == targetKey,
    );
    if (duplicateIdx >= 0 && duplicateIdx != index) {
      next[duplicateIdx] = next[duplicateIdx].copyWith(
        quantity: next[duplicateIdx].quantity + current.quantity,
        imageUrl: next[duplicateIdx].imageUrl ?? current.imageUrl,
        externalId: next[duplicateIdx].externalId ?? current.externalId,
      );
      next.removeAt(index);
    } else {
      next[index] = toggled;
    }
    final nextState = state.copyWith(entries: next);
    state = nextState;
    _persist(nextState);
  }

  void removeEntries(Set<String> entryKeys) {
    if (entryKeys.isEmpty) {
      return;
    }
    final remaining = state.entries
        .where((e) => !entryKeys.contains(provisionalEntryKey(e)))
        .toList(growable: false);
    final nextState = state.copyWith(entries: remaining);
    state = nextState;
    if (remaining.isEmpty) {
      _prefs?.remove(_provisionalDeckPrefsKey);
    } else {
      _persist(nextState);
    }
  }

  void clear() {
    state = const ProvisionalDeckState();
    _prefs?.remove(_provisionalDeckPrefsKey);
  }
}

final provisionalDeckProvider =
    NotifierProvider<ProvisionalDeckController, ProvisionalDeckState>(
      ProvisionalDeckController.new,
    );

String _sourceTypeForCollection(String collectionCode) {
  return switch (collectionCode) {
    'pokemon' => 'api_tcgdex',
    'yugioh' => 'api_ygoprodeck',
    _ => 'api_scryfall',
  };
}

Future<int> commitProvisionalScansToBinder(
  WidgetRef ref, {
  required BinderModel binder,
}) async {
  final provisional = ref.read(provisionalDeckProvider);
  if (provisional.entries.isEmpty) {
    return 0;
  }
  final matching = provisional.entries
      .where((entry) {
        final code = entry.collectionCode ?? provisional.gameType;
        return binder.collectionCode == 'other_card' ||
            code == binder.collectionCode;
      })
      .toList(growable: false);
  if (matching.isEmpty) {
    return 0;
  }

  final totalNeeded = matching.fold<int>(0, (sum, e) => sum + e.quantity);
  final repo = ref.read(binderRepositoryProvider);
  final existingItems = await repo.getItems(binder.id);
  final freeSlots = computeFreeSlots(existingItems, binder.maxSlots);
  if (freeSlots.length < totalNeeded) {
    throw const BinderCapacityException();
  }

  final batch = <ItemModel>[];
  final committedKeys = <String>{};
  var seq = 0;
  for (final entry in matching) {
    committedKeys.add(provisionalEntryKey(entry));
    final entryCode = entry.collectionCode ?? provisional.gameType;
    final sourceType = _sourceTypeForCollection(entryCode);
    final extId =
        entry.externalId ?? entry.name.toLowerCase().replaceAll(' ', '-');
    for (var i = 0; i < entry.quantity; i++) {
      final slot = freeSlots[seq];
      seq++;
      batch.add(
        ItemModel(
          id: 'prov-${DateTime.now().microsecondsSinceEpoch}-$seq',
          binderId: binder.id,
          userId: binder.userId,
          collectionCode: binder.collectionCode,
          sourceType: sourceType,
          externalId: extId,
          name: entry.name,
          imageUrl: entry.imageUrl ?? '',
          isFoil: entry.isFoil,
          condition: 'NM',
          estimatedPrice: entry.estimatedUnitUsd,
          positionIndex: slot,
          metadata: {
            'verification_origin': ItemVerificationOrigin.scanned,
            if (entry.printedName != null && entry.printedName!.isNotEmpty)
              'printedName': entry.printedName,
            if (entry.expansion != null && entry.expansion!.isNotEmpty)
              'expansion': entry.expansion,
            if (entry.setCode != null && entry.setCode!.isNotEmpty)
              'setCode': entry.setCode,
            if (entry.collectorNumber != null &&
                entry.collectorNumber!.isNotEmpty)
              'number': entry.collectorNumber,
            if (entry.cardType != null && entry.cardType!.isNotEmpty)
              'type': entry.cardType,
            if (entry.rarity != null && entry.rarity!.isNotEmpty)
              'rarity': entry.rarity,
            if (entry.oracleText != null && entry.oracleText!.isNotEmpty)
              'oracleText': entry.oracleText,
          },
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }
  }

  final inserted = await repo.insertItemsBatch(
    binderId: binder.id,
    items: batch,
  );
  ref.invalidate(binderItemsProvider(binder.id));
  ref.invalidate(bindersProvider);
  ref.invalidate(portfolioValuationProvider);
  ref.read(provisionalDeckProvider.notifier).removeEntries(committedKeys);
  if (ref.read(provisionalDeckProvider).entries.isEmpty) {
    ref.read(scanHistoryProvider.notifier).clear();
  }
  return inserted.length;
}
