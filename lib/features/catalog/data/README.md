# Catalog Data

## Overview
Catalog data access layer implementing remote API card search (TCGdex, Scryfall, YGOPRODeck), response mapping, debounced search execution, and mock repositories for card strategy and decks.

## Interface
- [`catalog_repository.dart`:`CatalogResult`] - Normalized catalog search result DTO with `toItem(...)` conversion to `ItemModel`.
- [`catalog_repository.dart`:`CatalogRepository`] - Abstract interface defining `search({required CatalogProvider provider, required String query, required String languageCode})` and `resolveScanCandidate({required CatalogProvider provider, required String title, String? setCode, String? collectorNumber, required String cardLanguage})`.
- [`catalog_repository.dart`:`CatalogRepositoryException`] & [`catalog_repository.dart`:`CatalogErrorType`] - Typed catalog error (`offline`, `rateLimited`, `unavailable`).
- [`catalog_mappers.dart`:`CatalogMappers`] - Static mappers `fromTcgdex`, `fromTcgdexDetail`, `fromScryfall`, `fromScryfallCard`, `fromYgoprodeck`, `extractScryfallFinishPrices`, `extractTcgdexFinishPrices`, and `extractTcgdexPrice`.
- [`http_catalog_repository.dart`:`HttpCatalogRepository`] - HTTP implementation of `CatalogRepository` with 10-minute in-memory cache (capped at 150 entries), isolated `search:` / `scan:` keys, in-flight scan deduplication, `100ms` Scryfall spacing, and `localId`-filtered TCGdex detail fetching (capped at `2`).
- [`debounced_search.dart`:`DebouncedSearch`] - Generic generation-guarded debounce utility (`run`, `cancel`, `dispose`).
- [`mock_card_strategy_repository.dart`:`MockCardStrategyRepository`] - Mock `CardStrategyRepository` that cross-references `BinderRepository` for owned card synergies (`analyzeItem`) and builds deck wincons, mulligan guides, and combo pairs (`analyzeDeck`).
- [`mock_deck_repository.dart`:`MockDeckRepository`] - In-memory `DeckRepository` implementation seeded with default Commander staples, supporting `commanderName`, `theme`, `updateCardRole`, and `(name, isSideboard)` deduplication.
- Subdirectories: [`./repositories/README.md`](./repositories/README.md) - Abstract `CardStrategyRepository` and `DeckRepository` contracts.

## Invariants
- [`http_catalog_repository.dart`:`HttpCatalogRepository.search`] returns `const []` immediately for blank queries, caches non-empty results for `10` minutes (`_cacheTtl`), and evicts the oldest key when `_searchCache.length >= 150`.
- [`http_catalog_repository.dart`:`HttpCatalogRepository._get`] maps HTTP `429` to `CatalogErrorType.rateLimited`, `>= 500` to `CatalogErrorType.unavailable`, and `ClientException`/`TimeoutException` to `CatalogErrorType.offline`.
- [`debounced_search.dart`:`DebouncedSearch.run`] increments `_generation` and cancels prior timers so stale async completions are discarded.

## Side Effects
- [`http_catalog_repository.dart`:`HttpCatalogRepository`] performs outbound HTTPS requests to TCGdex, Scryfall (including `/cards/collection` POST for price enrichment), and YGOPRODeck, and mutates `_searchCache`.
- [`mock_deck_repository.dart`:`MockDeckRepository`] mutates in-memory `_decks` state on create, add, update, replace, and delete operations.

## Verification
- Run: `flutter test`
