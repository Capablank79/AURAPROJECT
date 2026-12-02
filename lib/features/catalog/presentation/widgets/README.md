# Catalog Presentation Widgets

## Overview
Reusable UI widgets and modal sheets for card confirmation, batch scanning, AR scanner overlays, scan history/queue management, physical item upload, and deck detail/pull-list views.

## Interface
- [`batch_scanner_sheet.dart`:`showBatchScannerSheet`] - Modal bottom sheet for queuing multiple scanned or gallery-picked cards and batch-committing them to a `BinderModel`.
- [`confirm_card_dialog.dart`:`ConfirmCardSelection`] - Selection result DTO (`condition`, `isFoil`, `estimatedPrice`, `purchaseCost`, `tradeStatus`, `slabGrader`, `slabScore`, `slabCert`).
- [`confirm_card_dialog.dart`:`showConfirmCardDialog`] - Dialog for confirming card condition, foil status, price, trade status, and grading slab details before adding to a showcase.
- [`deck_detail_card.dart`:`DeckDetailCard`] - Stateful deck summary card displaying owned vs. total counts, missing cost, mana curve bars, filter chips (`all`/`owned`/`missing`), quick-add input, and per-entry actions.
- [`deck_pull_list_sheet.dart`:`showDeckPullListSheet`] - Modal sheet listing physical binder/pocket locations (`OwnedCardLocation`) for cards present in a deck.
- [`physical_item_tab.dart`:`PhysicalItemTab`] - Form tab for capturing/picking a photo, compressing to WebP, running optional OCR title suggestion, and saving a physical `ItemModel`.
- [`scanner_ar_hud.dart`:`ScannerZonalReticle`] - Zonal targeting reticle overlay for card title and set/collector number.
- [`scanner_ar_hud.dart`:`ScannerDetectedArHud`] - AR HUD card displaying variant selector chips, Normal/Foil finish toggle with real API prices (`N/A` if unavailable), and confirm/rescan actions.
- [`scan_history_sheet.dart`:`ScanHistorySheet`] - Draggable bottom sheet listing persisted scan history entries with offline ML Kit translation and optional promote-to-list callback.

## Invariants
- [`batch_scanner_sheet.dart`:`_BatchScannerSheetState._commitBatch`] assigns items to the lowest unoccupied `positionIndex` below `binder.maxSlots` and marks them with `ItemVerificationOrigin.scanned`.
- [`physical_item_tab.dart`:`_PhysicalItemTabState._save`] requires both a non-empty item name and a selected image before compressing to WebP and persisting.
- [`scanner_ar_hud.dart`:`_ScannerDetectedArHudState.build`] reads real `priceFoil` / `priceNormal` metadata without synthetic multipliers and caps variant selector chips to at most `6` candidates.

## Side Effects
- [`batch_scanner_sheet.dart`], [`deck_detail_card.dart`], and [`physical_item_tab.dart`] mutate binder items via `binderRepositoryProvider` and invalidate `binderItemsProvider` / `portfolioValuationProvider`.
- [`physical_item_tab.dart`] accesses camera/gallery via `imagePickerProvider`, compresses images via `imageCompressorProvider`, and uploads WebP bytes via `mediaStorageServiceProvider`.
- [`scan_history_sheet.dart`] invokes offline translation via `mlKitServiceProvider` and mutates `scanHistoryProvider`.
- [`deck_detail_card.dart`] and [`deck_pull_list_sheet.dart`] trigger `GoRouter` navigation to `/binder/:binderId/item/:itemId`.

## Verification
- Run: `flutter test`
