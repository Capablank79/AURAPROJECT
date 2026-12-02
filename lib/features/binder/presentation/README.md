# Binder Presentation

## Overview
Screens and interactive presentation flows for browsing showcases, inspecting paginated binder sheets, and managing individual collectible item details.

## Interface
- `BinderHomeScreen` (`binder_home_screen.dart`): Main tabbed shell (`AuraNavTab.showcases`, `AuraNavTab.scanner`, `AuraNavTab.settings`) displaying portfolio valuation ticker, binder showcase cards, binder creation sheet, quick live-camera scan, and debounced online catalog search (`_CollectionQuickSearchView`).
- `BinderDetailScreen` (`binder_detail_screen.dart`): Paginated `PageView` binder sheet viewer (`binderId`, `publicView`, `publicBasePath`) with showcase preview toggle, public filters (`all`, `physical`, `forTrade`, `forSale`), page jump modal, QR poster, share action, and binder management sheet.
- `ItemDetailScreen` (`item_detail_screen.dart`): Item inspection screen (`binderId`, `itemId`, `publicView`) with `HolographicItemCard`, physical verification banner/scanner upgrade, public report sheet, and 3-tab owner view (`ItemMetadataCard`, `AuraAiStrategyTab`, `ItemShowcaseControls`).
- Subdirectories:
  - `./widgets/README.md` — Reusable binder grids, holographic foil widgets, metadata cards, and modal sheets.

## Invariants
- `BinderHomeScreen` enforces the freemium binder creation gate (`binders.isEmpty || profile.isPro || profile.isAdmin || profile.extraBinderCredits > 0 || profile.availableSlots >= AppConstants.sheetSlots`) and validates `collectionCode` compatibility before importing `provisionalDeckProvider` scans.
- `BinderDetailScreen` switches between `publicBinderProvider` and `binderProvider` based on `publicView`, disables editing/swapping/deleting when `publicView || _showcaseMode`, and restricts public `physical`, `forTrade`, and `forSale` filters to `isPhysicallyVerified` items.
- `ItemDetailScreen` switches between `publicItemProvider` and `itemProvider` based on `publicView`, hides owner tabs when `publicView == true`, and keeps unverified items in `ItemTradeStatus.wishlistApi` on save until verified via `CardScannerScreen`.

## Side Effects
- Navigates via `go_router` (`context.push('/grader')`, `context.push('/binder/...')`, `context.push('/u/$username/$binderId')`) and `Navigator.push` for `CardScannerScreen`.
- Mutates and invalidates Riverpod providers (`binderRepositoryProvider`, `decksProvider`, `provisionalDeckProvider`, `reportRepositoryProvider`, `binderItemsProvider`, `bindersProvider`, `portfolioValuationProvider`, `deckInventoryMatchProvider`).
- Writes `tradeContact` to the system clipboard (`Clipboard.setData`) and invokes `SharePlus.instance.share`.
- Runs a `380ms` debounced `Timer` for online catalog queries in `_CollectionQuickSearchView`.

## Verification
- Run: `flutter test`
