import 'dart:math';

import '../../../core/models/deck_model.dart';

class GoldfishState {
  const GoldfishState({
    required this.turn,
    required this.mulliganCount,
    required this.library,
    required this.hand,
    required this.battlefield,
  });

  final int turn;
  final int mulliganCount;
  final List<DeckCardEntry> library;
  final List<DeckCardEntry> hand;
  final List<DeckCardEntry> battlefield;

  double nextDrawProbability(String? cardName) {
    if (cardName == null || cardName.isEmpty || library.isEmpty) {
      return 0;
    }
    final copies = library.where((c) => c.name == cardName).length;
    return (copies / library.length) * 100;
  }

  double multiDrawProbability(String? cardName, {int draws = 3}) {
    if (cardName == null || cardName.isEmpty || library.isEmpty) {
      return 0;
    }
    final n = library.length;
    final k = library.where((c) => c.name == cardName).length;
    if (k <= 0) {
      return 0;
    }
    final effectiveDraws = draws.clamp(1, n);
    if (k > n - effectiveDraws) {
      return 100;
    }
    var missProb = 1.0;
    for (var i = 0; i < effectiveDraws; i++) {
      missProb *= (n - k - i) / (n - i);
    }
    return ((1 - missProb) * 100).clamp(0.0, 100.0);
  }
}

abstract final class GoldfishEngine {
  static List<DeckCardEntry> expandDeck(DeckModel deck) {
    final expanded = <DeckCardEntry>[];
    for (final entry in deck.entries) {
      for (var i = 0; i < entry.quantity; i++) {
        expanded.add(entry.copyWith(quantity: 1));
      }
    }
    return expanded;
  }

  static GoldfishState newGame(DeckModel deck, {Random? random}) {
    final pool = expandDeck(deck)..shuffle(random ?? Random());
    final initialCount = pool.length < 7 ? pool.length : 7;
    return GoldfishState(
      turn: 1,
      mulliganCount: 0,
      hand: pool.take(initialCount).toList(),
      library: pool.skip(initialCount).toList(),
      battlefield: const [],
    );
  }

  static GoldfishState mulligan(
    DeckModel deck,
    GoldfishState current, {
    Random? random,
  }) {
    final pool = expandDeck(deck)..shuffle(random ?? Random());
    final initialCount = pool.length < 7 ? pool.length : 7;
    return GoldfishState(
      turn: 1,
      mulliganCount: current.mulliganCount + 1,
      hand: pool.take(initialCount).toList(),
      library: pool.skip(initialCount).toList(),
      battlefield: const [],
    );
  }

  static GoldfishState drawCard(GoldfishState current) {
    if (current.library.isEmpty) {
      return current;
    }
    return GoldfishState(
      turn: current.turn,
      mulliganCount: current.mulliganCount,
      hand: [...current.hand, current.library.first],
      library: current.library.skip(1).toList(),
      battlefield: current.battlefield,
    );
  }

  static GoldfishState nextTurn(GoldfishState current) {
    final next = GoldfishState(
      turn: current.turn + 1,
      mulliganCount: current.mulliganCount,
      hand: current.hand,
      library: current.library,
      battlefield: current.battlefield,
    );
    return drawCard(next);
  }

  static GoldfishState playToField(GoldfishState current, int handIndex) {
    if (handIndex < 0 || handIndex >= current.hand.length) {
      return current;
    }
    final nextHand = List<DeckCardEntry>.from(current.hand);
    final played = nextHand.removeAt(handIndex);
    return GoldfishState(
      turn: current.turn,
      mulliganCount: current.mulliganCount,
      hand: nextHand,
      library: current.library,
      battlefield: [...current.battlefield, played],
    );
  }
}
