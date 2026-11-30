import 'dart:math';

import 'package:aura_deck/core/models/deck_model.dart';
import 'package:aura_deck/features/catalog/domain/goldfish_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DeckModel sampleDeck() => DeckModel(
    id: 'd1',
    userId: 'u1',
    title: 'Atraxa',
    gameType: 'magic',
    format: 'Commander',
    cardIds: const [],
    entries: const [
      DeckCardEntry(name: 'Sol Ring', quantity: 4, cost: 1),
      DeckCardEntry(name: 'Forest', quantity: 16, cost: 0),
    ],
    createdAt: DateTime.utc(2026),
  );

  test('newGame draws 7 cards, mulligan increments count, nextTurn draws 1', () {
    final deck = sampleDeck();
    var state = GoldfishEngine.newGame(deck, random: Random(42));
    expect(state.turn, 1);
    expect(state.hand.length, 7);
    expect(state.library.length, 13);

    state = GoldfishEngine.mulligan(deck, state, random: Random(7));
    expect(state.mulliganCount, 1);
    expect(state.hand.length, 7);

    state = GoldfishEngine.nextTurn(state);
    expect(state.turn, 2);
    expect(state.hand.length, 8);
    expect(state.library.length, 12);

    state = GoldfishEngine.playToField(state, 0);
    expect(state.hand.length, 7);
    expect(state.battlefield.length, 1);
  });

  test('hypergeometric probability computes exact next draw and 3-draw chance', () {
    const state = GoldfishState(
      turn: 1,
      mulliganCount: 0,
      library: [
        DeckCardEntry(name: 'Sol Ring', quantity: 1),
        DeckCardEntry(name: 'Sol Ring', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
        DeckCardEntry(name: 'Forest', quantity: 1),
      ],
      hand: [],
      battlefield: [],
    );

    expect(state.nextDrawProbability('Sol Ring'), closeTo(20.0, 0.01));
    // 1 - (8/10)*(7/9)*(6/8) = 1 - 0.4666... = 53.33%
    expect(state.multiDrawProbability('Sol Ring', draws: 3), closeTo(53.33, 0.1));
  });
}
