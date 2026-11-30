import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/binder_model.dart';
import '../../../core/models/deck_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../binder/providers/binder_providers.dart';
import '../data/catalog_repository.dart';
import 'deck_providers.dart';
import 'scan_history_provider.dart';

const String _provisionalDeckPrefsKey = 'auradeck_provisional_deck_v1';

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

  void addScannedCard(CatalogResult card) {
    final normalized = card.name.trim();
    if (normalized.isEmpty) {
      return;
    }
    final foil = card.metadata['foil_hint'] == true;
    final next = List<DeckCardEntry>.from(state.entries);
    final idx = next.indexWhere(
      (e) => e.name.toLowerCase() == normalized.toLowerCase(),
    );
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(
        quantity: next[idx].quantity + 1,
        imageUrl: next[idx].imageUrl ?? card.imageUrl,
        isFoil: next[idx].isFoil || foil,
      );
    } else {
      next.add(
        DeckCardEntry(
          name: normalized,
          quantity: 1,
          estimatedUnitUsd: card.estimatedPrice ?? 4.5,
          imageUrl: card.imageUrl,
          isFoil: foil,
        ),
      );
    }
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
    next[index] = next[index].copyWith(isFoil: !next[index].isFoil);
    final nextState = state.copyWith(entries: next);
    state = nextState;
    _persist(nextState);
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

Future<String?> commitProvisionalDeckIfNeeded(
  WidgetRef ref, {
  required String fallbackTitle,
}) async {
  final provisional = ref.read(provisionalDeckProvider);
  if (provisional.entries.isEmpty) {
    return null;
  }
  final title = provisional.title.trim().isEmpty
      ? fallbackTitle
      : provisional.title.trim();
  final created = await ref
      .read(decksProvider.notifier)
      .createDeck(title: title, gameType: provisional.gameType);
  for (final entry in provisional.entries) {
    for (var i = 0; i < entry.quantity; i++) {
      await ref
          .read(decksProvider.notifier)
          .addCard(
            deckId: created.id,
            cardName: entry.name,
            cost: entry.cost,
            estimatedUnitUsd: entry.estimatedUnitUsd,
            imageUrl: entry.imageUrl,
          );
    }
  }
  ref.read(selectedDeckIdProvider.notifier).select(created.id);
  final onboardingDone =
      ref.read(sharedPreferencesProvider).getBool(onboardingCompleteKey) ?? false;
  if (onboardingDone) {
    // Si ya tiene vitrina, conserva las cartas en provisionalDeckProvider solo
    // hasta que el usuario las importe desde Vitrinas o las descarte, pero
    // limpia el historial residual de escaneos.
    ref.read(scanHistoryProvider.notifier).clear();
  }
  return created.id;
}

Future<int> commitProvisionalScansToBinder(
  WidgetRef ref, {
  required BinderModel binder,
}) async {
  final provisional = ref.read(provisionalDeckProvider);
  if (provisional.entries.isEmpty) {
    return 0;
  }
  if (binder.collectionCode != provisional.gameType &&
      binder.collectionCode != 'other_card') {
    return 0;
  }
  final sourceType = switch (provisional.gameType) {
    'pokemon' => 'api_tcgdex',
    'yugioh' => 'api_ygoprodeck',
    _ => 'api_scryfall',
  };
  final batch = <ItemModel>[];
  var seq = 0;
  for (final entry in provisional.entries) {
    for (var i = 0; i < entry.quantity; i++) {
      seq++;
      batch.add(
        ItemModel(
          id: 'prov-${DateTime.now().microsecondsSinceEpoch}-$seq',
          binderId: binder.id,
          userId: binder.userId,
          collectionCode: binder.collectionCode,
          sourceType: sourceType,
          externalId: entry.name.toLowerCase().replaceAll(' ', '-'),
          name: entry.name,
          imageUrl: entry.imageUrl ?? '',
          isFoil: entry.isFoil,
          condition: 'NM',
          estimatedPrice: entry.estimatedUnitUsd,
          positionIndex: 0,
          metadata: const {
            'verification_origin': ItemVerificationOrigin.scanned,
          },
          createdAt: DateTime.now().toUtc(),
        ),
      );
    }
  }
  final inserted = await ref
      .read(binderRepositoryProvider)
      .insertItemsBatch(binderId: binder.id, items: batch);
  ref.invalidate(binderItemsProvider(binder.id));
  ref.invalidate(bindersProvider);
  ref.invalidate(portfolioValuationProvider);
  ref.read(provisionalDeckProvider.notifier).clear();
  ref.read(scanHistoryProvider.notifier).clear();
  return inserted.length;
}
