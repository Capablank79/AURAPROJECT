import '../../../../core/models/deck_model.dart';
import '../../../../core/models/item_model.dart';

class ComboSynergy {
  const ComboSynergy({required this.cardName, required this.reason});

  final String cardName;
  final String reason;
}

class CardStrategyAnalysis {
  const CardStrategyAnalysis({
    required this.archetypes,
    required this.synergies,
    required this.tacticalTip,
  });

  final List<String> archetypes;
  final List<ComboSynergy> synergies;
  final String tacticalTip;
}

class DeckComboPair {
  const DeckComboPair({
    required this.cardA,
    required this.cardB,
    required this.effect,
    this.inDeck = false,
  });

  final String cardA;
  final String cardB;
  final String effect;
  final bool inDeck;
}

class DeckStrategyGuide {
  const DeckStrategyGuide({
    required this.winCondition,
    required this.mulliganKeep,
    required this.combos,
    required this.upgradeSuggestions,
  });

  final String winCondition;
  final String mulliganKeep;
  final List<DeckComboPair> combos;
  final List<String> upgradeSuggestions;
}

abstract interface class CardStrategyRepository {
  Future<CardStrategyAnalysis> analyzeItem({
    required ItemModel item,
    required String targetLanguage,
  });

  Future<DeckStrategyGuide> analyzeDeck({
    required DeckModel deck,
    required String targetLanguage,
  });
}
