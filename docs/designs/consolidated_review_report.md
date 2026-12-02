# Consolidated EGM Review Report — `stage1-card-scanner.md`

* **Target Document:** [stage1-card-scanner.md](./stage1-card-scanner.md)
* **Date:** 2026-11-30
* **Overall Verdict:** **NOT READY FOR IMPLEMENTATION** — Needs a `Risks & Mitigations` section in `FeatureRange`, resolution of contradictory `Open Questions` / stability rules, and concrete method signatures, caller updates, and phased checkpoints in `DetailedRange`.

---

## Prioritized Action Items

### 🔴 Blocker

1. **[B1] Add a dedicated `Risks & Mitigations` section (`FeatureRange`)**
   * Document failure modes, limits, and mitigations: HTTP `429` cooldowns (reusing `CatalogRepositoryException` / `CatalogErrorType`), existing 150-entry / 10-min `_searchCache` bounds, `ResolutionPreset.high` thermal/CPU limits (`500ms` fixed throttle + manual capture fallback), camera/ML Kit permission & model-download failures, and borderless/foil/symbol-only card OCR limits.
2. **[B2] Add missing `cardTextExtractorProvider` callers to Target Files (`DetailedRange`)**
   * Deleting `lib/core/services/card_text_extractor_service.dart` and `cardTextExtractorProvider` breaks three unreferenced callers: `lib/features/catalog/presentation/catalog_screen.dart` (L888–890), `lib/features/catalog/presentation/widgets/physical_item_tab.dart` (L336–338), and `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` (L252–254). Add all three to Target Files and specify migration to `mlKitServiceProvider`.
3. **[B3] Specify exact `MlKitService` signatures, `RecognizedTextLine` schema, and `CardScanMatch` ownership (`DetailedRange`)**
   * Define exact method signatures for live-frame OCR (`extractTextLinesFromInputImage`), file-path OCR (`extractSuggestedTitle` / `extractCardTitleFromImage`), and retaining `translateTextOffline` (used by `scan_history_sheet.dart`).
   * State where `CardScanMatch` lives after moving parsing out of `ml_kit_service.dart` (and removing `centeringRatio` / `estimatedGrade`), and update `rankCandidates` and `ScannerDetectedArHud.scanMatch` accordingly.
4. **[B4] Specify `scan_card_parser.dart` contracts, ROI bounds, and resolve 1-frame vs. 2-frame contradiction (`FeatureRange` & `DetailedRange`)**
   * Define class/method signatures for `MagicScanParser`, `PokemonScanParser`, and `ScanFrameStabilizer` (plus `rankCandidates` moved out of `card_art_hasher.dart`).
   * Specify exact normalized `[left, top, right, bottom]` reticle bounds and rotation mapping.
   * Replace `etc.` with the complete stop-word list, collector-number regexes (including promos/subsets like `TG01/TG30`, `SWSH001`), and header noise regexes.
   * Resolve the contradiction between L47/L68 (`2 frames OR validated set+number`) and L92/L174 (`require 2 consecutive matching frames`).
5. **[B5] Specify `resolveScanCandidate` return type, single-card Scryfall mapping, and TCGdex / YGOPRODeck edge cases (`DetailedRange`)**
   * Specify return type (`Future<List<CatalogResult>>`), `CatalogProvider.ygoprodeck` handling, and reuse of `CatalogRepositoryException` / `CatalogErrorType` and `_searchCache` (150-entry cap, 10-min TTL).
   * Scryfall: `GET /cards/{set}/{number}` returns a single card object (incompatible with `CatalogMappers.fromScryfall` expecting `json['data'] is List`); specify single-card mapper, `/total` stripping, `/{lang}` handling, and `404` fallback to `!"$title" unique:prints`.
   * TCGdex: specify exact detail fetch cap (1–2 `localId` matches, or lazy detail fetch on variant selection when `collectorNumber` is missing), empty-title fallback, and moving `setCode` mapping from `_fetchTcgdexDetail` to `CatalogMappers`.

### 🟡 Major

6. **[M1] Remove resolved `Open Questions` 1 & 2 (`FeatureRange`)**
   * Question 1 (`scan_queue_provider.dart` deletion) is already decided in Goals, Alternative C, and Plan #9. Question 2 (`450ms` vs `600ms`) contradicts Plan #10 (`500ms`). Close both out.
7. **[M2] Reconcile `ScanCoordinator` in Data Flow & move scanner orchestration out of `CardScannerScreen` (`FeatureRange` & `DetailedRange`)**
   * Either remove `ScanCoordinator` from the Mermaid diagram or consolidate stabilization, sequence IDs (reusing `DebouncedSearch` generation pattern), `cardLanguage`, and `8s` `429` cooldown state into a Riverpod controller (`catalog_providers.dart`), keeping `CardScannerScreen` under `GEMINI.md`'s 150–200 line widget limit.
8. **[M3] Move `rankCandidates` to `features/catalog/domain/` and delete `card_art_hasher.dart` (`DetailedRange`)**
   * Keeping `rankCandidates` in `lib/core/utils/card_art_hasher.dart` after removing `dHash` and `detectFoilFromYPlane` leaves `core/` coupled to catalog logic under a misleading filename.
9. **[M4] Specify `CatalogMappers` price schema and `ScannerDetectedArHud` parameter cleanup (`DetailedRange`)**
   * Specify `double` vs `String` for `priceNormal`, `priceFoil`, `foilOnly`, fallback order, `estimatedPrice` preservation, and `_enrichScryfallEnglishPrices` alignment.
   * Explicitly remove `hasProofPhoto` and `detectedFoil` parameters from `ScannerDetectedArHud` and `card_scanner_screen.dart` call sites (L403–404).
10. **[M5] Specify `takePicture` manual capture flow, `JA` OCR scope, and incremental phases (`FeatureRange` & `DetailedRange`)**
    * Explain how `takePicture` enters `MlKitService` / `ScanCardParser` (bypassing 2-frame stabilization).
    * Clarify `JA` support in Stage 1 (`TextRecognitionScript.japanese` + standard collector-number matching, no bespoke Japanese grammar heuristics).
    * Partition the 14 target files into buildable, testable incremental phases and list concrete test fixtures/files (removing non-existent `dHash`/`1.35x` test references).
11. **[M6] Specify exact `.arb` keys, generated `l10n` files, and explicit `README.md` paths (`DetailedRange`)**
    * List exact ARB keys/placeholders (including `app_pt.arb` note), `lib/l10n/generated/`, and explicit `README.md` paths including `lib/features/catalog/presentation/widgets/README.md`.
12. **[M7] Fix `Alternatives Considered` attribution & calibrate NFR claims (`FeatureRange`)**
    * Remove `"Rejected by author:"` without linked issues/PRs per `feature-spec-standard.md`.
    * Replace uncalibrated `>80%` / `prevents HTTP 429 bursts` claims with exact request-count reductions (e.g., TCGdex 12 -> 1–2 detail calls) and `reduces client-triggered 429 bursts`.
13. **[M8] Define undefined project terms inline (`FeatureRange`)**
    * Briefly define `provisionalDeckProvider`, `ScannerZonalReticle`, `CatalogProvider`, `CatalogResult`, `CardScanMatch`, and `EGM`.

### 🟢 Nit

14. **[N1] Clean up style, altitude drops, and formatting (`FeatureRange` & `DetailedRange`)**
    * Remove hyperbolic/vague wording (`"completely wrong"`, `"Fastest possible throughput"`, `"that erode user trust"`, `"structured debug logging"`, `"reliably"`).
    * Move implementation-level details (cache-key templates, `didUpdateWidget`, `_selectedIndex`, `_foilOverride`) out of `FeatureRange`.
    * Standardize unordered list markers (`*   ` vs `- `).

---

## Traceability Matrix

| Consolidated Item | Source Stage Findings |
| :--- | :--- |
| **[B1] Risks & Mitigations** | Stage 7 Design #1, Stage 7 Structural #1 |
| **[B2] Missing `cardTextExtractorProvider` callers** | Stage 9 Impl Readiness #1, Stage 9 Codebase Details #1 |
| **[B3] `MlKitService` & `CardScanMatch` signatures** | Stage 9 Impl Readiness #2, Stage 9 Codebase Details #2 |
| **[B4] `scan_card_parser.dart` & 1-vs-2 frame rule** | Stage 6 #3, Stage 9 Impl Readiness #3 |
| **[B5] `resolveScanCandidate`, Scryfall & TCGdex contracts** | Stage 5 Inventive #2, Stage 6 #4/#6, Stage 7 Design #2/#3/#5, Stage 8 #2/#3, Stage 9 Impl #4, Stage 9 Codebase #3 |
| **[M1] Close Open Questions 1 & 2** | Stage 5 Zoom Out #3, Stage 6 #1, Stage 7 Design #6, Stage 7 Structural #3, Stage 7 Style #1/#2, Stage 8 #5, Stage 9 Impl #6 |
| **[M2] `ScanCoordinator` & controller extraction** | Stage 5 Zoom Out #1/#5, Stage 6 #2, Stage 8 #1 |
| **[M3] Move `rankCandidates`, delete `card_art_hasher.dart`** | Stage 5 Zoom Out #2, Stage 8 #4 |
| **[M4] `CatalogMappers` prices & HUD params** | Stage 9 Impl Readiness #5, Stage 9 Codebase Details #3/#4 |
| **[M5] `takePicture`, `JA` OCR scope, phases & tests** | Stage 6 #5, Stage 7 Design #4, Stage 8 #3, Stage 9 Impl #7/#9, Stage 9 Codebase #5/#6 |
| **[M6] `.arb` keys & explicit `README.md` paths** | Stage 6 #8, Stage 7 Style #14, Stage 9 Impl #8 |
| **[M7] Alternatives attribution & NFR calibration** | Stage 7 Design #7, Stage 7 Structural #2, Stage 7 Style #3 |
| **[M8] Undefined project terms** | Stage 6 #7 |
| **[N1] Style, altitude drops & list formatting** | Stage 5 Zoom Out #4, Stage 7 Structural #4, Stage 7 Style #4–#9/#11–#13, Stage 8 #6 |
