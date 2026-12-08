import 'package:aura_deck/core/models/deck_model.dart';
import 'package:aura_deck/features/catalog/data/mock_card_strategy_repository.dart';
import 'package:aura_deck/features/catalog/data/mock_deck_repository.dart';
import 'package:aura_deck/features/catalog/domain/deck_blueprint.dart';
import 'package:aura_deck/features/catalog/domain/deck_health_analyzer.dart';
import 'package:aura_deck/features/catalog/domain/goldfish_engine.dart';
import 'package:aura_deck/features/catalog/providers/deck_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeckBlueprintRegistry', () {
    test('enforces singleton in commander100 and 4-copy limit in classic60', () {
      final edh = DeckModel(
        id: 'd1',
        userId: 'u1',
        title: 'EDH',
        gameType: 'magic',
        format: 'commander100',
        cardIds: const [],
        entries: const [DeckCardEntry(name: 'Sol Ring', quantity: 1, cost: 1)],
        createdAt: DateTime.utc(2026),
      );
      expect(DeckBlueprintRegistry.canAddCard(edh, 'Sol Ring').allowed, isFalse);
      expect(DeckBlueprintRegistry.canAddCard(edh, 'Island').allowed, isTrue);

      final classic = DeckModel(
        id: 'd2',
        userId: 'u1',
        title: 'Burn',
        gameType: 'magic',
        format: 'classic60',
        cardIds: const [],
        entries: const [
          DeckCardEntry(name: 'Lightning Bolt', quantity: 4, cost: 1),
        ],
        createdAt: DateTime.utc(2026),
      );
      expect(
        DeckBlueprintRegistry.canAddCard(classic, 'Lightning Bolt').allowed,
        isFalse,
      );
      expect(
        DeckBlueprintRegistry.canAddCard(
          classic,
          'Lightning Bolt',
          isSideboard: true,
        ).allowed,
        isFalse,
      );
      expect(
        DeckBlueprintRegistry.canAddCard(classic, 'Mountain').allowed,
        isTrue,
      );
    });

    test('infers roles by format', () {
      expect(
        DeckBlueprintRegistry.inferRole('Sol Ring', DeckFormatKind.commander100),
        'ramp',
      );
      expect(
        DeckBlueprintRegistry.inferRole('Swamp', DeckFormatKind.classic60),
        'land',
      );
      expect(
        DeckBlueprintRegistry.inferRole(
          'Swords to Plowshares',
          DeckFormatKind.commander100,
        ),
        'removal',
      );
    });
  });

  group('DeckHealthAnalyzer', () {
    test('computes mana curve, balance, and copy-capped owned coverage', () {
      final deck = DeckModel(
        id: 'd1',
        userId: 'u1',
        title: 'Test',
        gameType: 'magic',
        format: 'classic60',
        cardIds: const [],
        entries: const [
          DeckCardEntry(name: 'Mountain', quantity: 4, cost: 0, estimatedUnitUsd: 0, role: 'land'),
          DeckCardEntry(
            name: 'Lightning Bolt',
            quantity: 4,
            cost: 1,
            role: 'removal',
            estimatedUnitUsd: 2.0,
          ),
          DeckCardEntry(
            name: 'Shivan Dragon',
            quantity: 2,
            cost: 6,
            role: 'synergy',
            estimatedUnitUsd: 5.0,
          ),
        ],
        createdAt: DateTime.utc(2026),
      );
      const inventory = DeckInventoryMatch(
        locationsByCardName: {
          'mountain': [
            OwnedCardLocation(binderId: 'b1', itemId: 'i1', binderTitle: 'V1', sheetNumber: 1, pocketNumber: 1),
            OwnedCardLocation(binderId: 'b1', itemId: 'i2', binderTitle: 'V1', sheetNumber: 1, pocketNumber: 2),
          ],
          'lightning bolt': [
            OwnedCardLocation(binderId: 'b1', itemId: 'i3', binderTitle: 'V1', sheetNumber: 1, pocketNumber: 3),
          ],
        },
      );

      final report = DeckHealthAnalyzer.analyze(deck, inventory);
      expect(report.resourceCount, 4);
      expect(report.spellCount, 6);
      expect(report.manaCurve[1], 4);
      expect(report.manaCurve[6], 2);
      expect(report.ownedCount, 3);
      expect(report.totalRequiredCount, 10);
      // Missing: 3 Lightning Bolt ($6) + 2 Shivan Dragon ($10) = $16
      expect(report.missingValueUsd, 16.0);
    });
  });

  group('GoldfishEngine', () {
    test('excludes sideboard/commander and handles tapping + mana', () {
      final deck = DeckModel(
        id: 'd1',
        userId: 'u1',
        title: 'EDH',
        gameType: 'magic',
        format: 'commander100',
        cardIds: const [],
        entries: const [
          DeckCardEntry(
            name: 'Atraxa',
            quantity: 1,
            cost: 4,
            role: 'commander',
          ),
          DeckCardEntry(
            name: 'Forest',
            quantity: 8,
            cost: 0,
            role: 'land',
          ),
          DeckCardEntry(
            name: 'Rest in Peace',
            quantity: 2,
            cost: 2,
            role: 'sideboard',
            isSideboard: true,
          ),
        ],
        createdAt: DateTime.utc(2026),
      );

      var state = GoldfishEngine.newGame(deck);
      expect(state.hand.length + state.library.length, 8);
      state = GoldfishEngine.adjustMana(state, 3);
      expect(state.availableMana, 3);
      state = GoldfishEngine.playToField(state, 0);
      expect(state.battlefield.length, 1);
      state = GoldfishEngine.toggleTapBattlefieldCard(state, 0);
      expect(state.tappedBattlefieldIndices.contains(0), isTrue);
      state = GoldfishEngine.nextTurn(state);
      expect(state.tappedBattlefieldIndices, isEmpty);
      expect(state.availableMana, 0);
    });
  });

  group('MockDeckRepository', () {
    test('deduplicates by (name, isSideboard) and updates roles', () async {
      final repo = MockDeckRepository();
      final deck = await repo.createDeck(
        title: 'Pioneer',
        gameType: 'magic',
        format: 'classic60',
      );
      await repo.addCard(deckId: deck.id, cardName: 'Duress', role: 'removal');
      final updated = await repo.addCard(
        deckId: deck.id,
        cardName: 'Duress',
        role: 'sideboard',
        isSideboard: true,
      );
      expect(updated.entries.length, 2);
      final roleUpdated = await repo.updateCardRole(
        deckId: deck.id,
        entryIndex: 0,
        role: 'synergy',
      );
      expect(roleUpdated.entries.first.role, 'synergy');
    });
  });

  group('MockCardStrategyRepository.analyzeDeck', () {
    test('detects in-deck combos and builds wincon/mulligan guide', () async {
      const repo = MockCardStrategyRepository();
      final deck = DeckModel(
        id: 'd1',
        userId: 'u1',
        title: 'Atraxa Ramp',
        gameType: 'magic',
        format: 'commander100',
        commanderName: 'Atraxa',
        theme: 'Ramp',
        cardIds: const [],
        entries: const [
          DeckCardEntry(name: 'Sol Ring', quantity: 1, cost: 1),
          DeckCardEntry(name: 'Arcane Signet', quantity: 1, cost: 2),
        ],
        createdAt: DateTime.utc(2026),
      );
      final guide = await repo.analyzeDeck(deck: deck, targetLanguage: 'es');
      expect(guide.winCondition, contains('Atraxa'));
      expect(guide.mulliganKeep, isNotEmpty);
      expect(guide.combos.first.inDeck, isTrue);
    });
  });
}
