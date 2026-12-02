# Catalog Data Repositories

## Overview
Abstract repository interfaces for catalog card strategy analysis and deck persistence. These interfaces decouple catalog business logic and UI providers from concrete mock or remote data sources.

## Interface
- [`card_strategy_repository.dart`:`ComboSynergy`] - Immutable synergy entry pairing a `cardName` with a `reason`.
- [`card_strategy_repository.dart`:`CardStrategyAnalysis`] - Immutable analysis result containing `archetypes`, `synergies`, and `tacticalTip`.
- [`card_strategy_repository.dart`:`CardStrategyRepository`] - Abstract interface defining `analyzeItem({required ItemModel item, required String targetLanguage})`.
- [`deck_repository.dart`:`DeckRepository`] - Abstract interface defining `getDecks()`, `createDeck(...)`, `addCard(...)`, `updateCardQuantity(...)`, `replaceDecklist(...)`, and `deleteDeck(String deckId)`.

## Invariants
- [`deck_repository.dart`:`DeckRepository.addCard`] defaults `cost` to `2` and `estimatedUnitUsd` to `4.5` when omitted by callers.

## Side Effects
- None (pure abstract interfaces and immutable value classes).

## Verification
- Run: `flutter test`
