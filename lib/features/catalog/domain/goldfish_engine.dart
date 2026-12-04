import 'dart:math';

import '../../../core/models/deck_model.dart';

class GoldfishState {
  const GoldfishState({
    required this.turn,
    required this.mulliganCount,
    required this.library,
    required this.hand,
    required this.battlefield,
    this.tappedBattlefieldIndices = const {},
    this.availableMana = 0,
  });

  final int turn;
  final int mulliganCount;
  final List<DeckCardEntry> library;
  final List<DeckCardEntry> hand;
  final List<DeckCardEntry> battlefield;
  final Set<int> tappedBattlefieldIndices;
  final int availableMana;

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
      if (entry.isSideboard || entry.role == 'commander') {
        continue;
      }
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
      tappedBattlefieldIndices: current.tappedBattlefieldIndices,
      availableMana: current.availableMana,
    );
  }

  static GoldfishState nextTurn(GoldfishState current) {
    final next = GoldfishState(
      turn: current.turn + 1,
      mulliganCount: current.mulliganCount,
      hand: current.hand,
      library: current.library,
      battlefield: current.battlefield,
      tappedBattlefieldIndices: const {},
      availableMana: 0,
    );
    return drawCard(next);
  }

  static GoldfishState toggleTapBattlefieldCard(
    GoldfishState current,
    int index,
  ) {
    if (index < 0 || index >= current.battlefield.length) {
      return current;
    }
    final nextTapped = Set<int>.from(current.tappedBattlefieldIndices);
    if (nextTapped.contains(index)) {
      nextTapped.remove(index);
    } else {
      nextTapped.add(index);
    }
    return GoldfishState(
      turn: current.turn,
      mulliganCount: current.mulliganCount,
      hand: current.hand,
      library: current.library,
      battlefield: current.battlefield,
      tappedBattlefieldIndices: nextTapped,
      availableMana: current.availableMana,
    );
  }

  static GoldfishState adjustMana(GoldfishState current, int delta) {
    final nextMana = (current.availableMana + delta).clamp(0, 999);
    return GoldfishState(
      turn: current.turn,
      mulliganCount: current.mulliganCount,
      hand: current.hand,
      library: current.library,
      battlefield: current.battlefield,
      tappedBattlefieldIndices: current.tappedBattlefieldIndices,
      availableMana: nextMana,
    );
  }

  static GoldfishState playToField(
    GoldfishState current,
    int handIndex, {
    bool spendMana = false,
  }) {
    if (handIndex < 0 || handIndex >= current.hand.length) {
      return current;
    }
    final card = current.hand[handIndex];
    final isLand = card.role == 'land' || card.role == 'energy';
    var nextMana = current.availableMana;
    if (spendMana && !isLand) {
      if (nextMana < card.cost) {
        return current;
      }
      nextMana -= card.cost;
    }
    final nextHand = List<DeckCardEntry>.from(current.hand);
    final played = nextHand.removeAt(handIndex);
    return GoldfishState(
      turn: current.turn,
      mulliganCount: current.mulliganCount,
      hand: nextHand,
      library: current.library,
      battlefield: [...current.battlefield, played],
      tappedBattlefieldIndices: current.tappedBattlefieldIndices,
      availableMana: nextMana,
    );
  }
}
