# Catalog Providers

## Overview
Riverpod providers and controllers managing catalog dependencies, deck CRUD and inventory matching, provisional deck/scan staging, scan history, and anti-debounce scan queuing.

## Interface
- [`catalog_providers.dart`:`catalogRepositoryProvider`] - Provides `HttpCatalogRepository` as `CatalogRepository`.
- [`catalog_providers.dart`:`imagePickerProvider`], [`catalog_providers.dart`:`imageCompressorProvider`], [`catalog_providers.dart`:`mediaStorageServiceProvider`], [`catalog_providers.dart`:`mlKitServiceProvider`], [`catalog_providers.dart`:`cardStrategyRepositoryProvider`], [`catalog_providers.dart`:`aiDailyUsageProvider`] - Dependency and daily AI usage providers.
- [`catalog_providers.dart`:`ScanStatusKind`], [`catalog_providers.dart`:`ScanSessionState`], [`catalog_providers.dart`:`ScanSessionController`], [`catalog_providers.dart`:`scanSessionProvider`] - Manages scanner `cardLanguage` (`'en'` default), `ScanFrameStabilizer`, sequence generation guard, and `8s` `rateLimited` cooldown state.
- [`deck_providers.dart`:`deckRepositoryProvider`], [`deck_providers.dart`:`selectedDeckIdProvider`], [`deck_providers.dart`:`SelectedDeckIdController`], [`deck_providers.dart`:`decksProvider`], [`deck_providers.dart`:`deckInventoryMatchProvider`] - Deck state, CRUD (`DecksController` with `updateCardRole` and Moxfield/zone-aware `importLines`), and physical binder inventory matching (`OwnedCardLocation`, `DeckInventoryMatch`).
- [`provisional_deck_provider.dart`:`ProvisionalDeckState`], [`provisional_deck_provider.dart`:`ProvisionalDeckController`], [`provisional_deck_provider.dart`:`provisionalDeckProvider`] - Staging state for scanned cards before committing to a deck or binder.
- [`provisional_deck_provider.dart`:`commitProvisionalDeckIfNeeded`], [`provisional_deck_provider.dart`:`commitProvisionalScansToBinder`] - Commit helpers converting provisional entries into a persisted deck or binder items.
- [`scan_history_provider.dart`:`maxScanHistoryEntries`], [`scan_history_provider.dart`:`ScanHistoryNotifier`], [`scan_history_provider.dart`:`scanHistoryProvider`] - Manages persisted scan history (capped at `50` entries).

## Invariants
- [`deck_providers.dart`:`deckInventoryMatchProvider`] only indexes items where `item.isPhysicallyVerified` is `true`, keyed by trimmed lowercase card name.
- [`scan_history_provider.dart`:`ScanHistoryNotifier.recordScan`] caps persisted history at `maxScanHistoryEntries` (`50`).
- [`scan_queue_provider.dart`:`ScanQueueNotifier.enqueue`] enforces `defaultCooldown` (`1800ms`) per `externalId|isFoil|condition` key, returning `false` when debounced.
- [`provisional_deck_provider.dart`:`commitProvisionalScansToBinder`] aborts and returns `0` if `binder.collectionCode` does not match `provisional.gameType` and is not `'other_card'`.

## Side Effects
- [`provisional_deck_provider.dart`], [`scan_history_provider.dart`], and [`scan_queue_provider.dart`] read and write JSON state to `SharedPreferences` (`auradeck_provisional_deck_v1`, `auradeck_scan_history_v2`, `auradeck_scan_queue_v1`).
- [`catalog_providers.dart`:`mlKitServiceProvider`] registers `service.dispose` on provider disposal.
- [`provisional_deck_provider.dart`:`commitProvisionalScansToBinder`] inserts items via `binderRepositoryProvider`, invalidates `binderItemsProvider`, `bindersProvider`, and `portfolioValuationProvider`, and clears `provisionalDeckProvider` and `scanHistoryProvider`.

## Verification
- Run: `flutter test`
