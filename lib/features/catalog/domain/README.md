# Catalog Domain

## Overview
Pure domain logic for deck playtesting (`GoldfishEngine`) and reticle-scoped OCR card parsing, 2-frame stabilization, and candidate ranking (`ScanCardParser`, `ScanFrameStabilizer`).

## Interface
- [`goldfish_engine.dart`:`GoldfishState`] - Immutable playtest state holding `turn`, `mulliganCount`, `library`, `hand`, and `battlefield`, with `nextDrawProbability(String? cardName)` and `multiDrawProbability(String? cardName, {int draws = 3})`.
- [`goldfish_engine.dart`:`GoldfishEngine`] - Stateless utility class with static transitions: `expandDeck(DeckModel)`, `newGame(DeckModel, {Random?})`, `mulligan(DeckModel, GoldfishState, {Random?})`, `drawCard(GoldfishState)`, `nextTurn(GoldfishState)`, and `playToField(GoldfishState, int handIndex)`.
- [`scan_card_parser.dart`:`CardScanMatch`] - Immutable OCR match DTO (`title`, `collectorNumber`, `setCode`, `hasExactIdentifiers`).
- [`scan_card_parser.dart`:`ScanCardParser`] - Static parser (`parse`, `rankCandidates`, `normalizeCollectorNumber`) filtering `RecognizedTextLine`s to `defaultReticleBounds` (`0.08, 0.12, 0.92, 0.88`).
- [`scan_card_parser.dart`:`ScanFrameStabilizer`] - Stateful `ingest(CardScanMatch)` and `reset()` requiring 2 consecutive matching frames.

## Invariants
- [`goldfish_engine.dart`:`GoldfishState.nextDrawProbability`] and [`goldfish_engine.dart`:`GoldfishState.multiDrawProbability`] return `0` when `cardName` is null/empty or `library` is empty, and clamp probabilities to `[0.0, 100.0]`.
- [`goldfish_engine.dart`:`GoldfishEngine.newGame`] and [`goldfish_engine.dart`:`GoldfishEngine.mulligan`] deal up to `7` cards (`pool.length < 7 ? pool.length : 7`), reset `turn` to `1`, and clear `battlefield`.
- [`goldfish_engine.dart`:`GoldfishEngine.drawCard`] and [`goldfish_engine.dart`:`GoldfishEngine.playToField`] return `current` unchanged when `library` is empty or `handIndex` is out of bounds.
- [`scan_card_parser.dart`:`ScanCardParser.parse`] excludes `setCodeStopWords` and noise headers (`Trainer`, `Supporter`, `Evolves from`, etc.), strips Magic mana suffixes, and ignores lines outside `reticleBounds`.
- [`scan_card_parser.dart`:`ScanFrameStabilizer.ingest`] returns non-null only after 2 consecutive frames match on normalized `title` or `setCode + collectorNumber`.

## Side Effects
- None (pure functional transitions; `ScanFrameStabilizer` holds only in-memory frame history).

## Verification
- Run: `flutter test`
