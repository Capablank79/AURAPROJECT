# Goldfish Annotated Review Report

**Status:** resolved
**Target:** `docs/designs/stage1-card-scanner.md` (`full file`)

## Prioritized Findings & AI Suggestions

### [Issue 1] [`egm-design` / `egm-structural`] - Severity: Blocker
*   **Affected Scope:** [Lines 113–143](docs/designs/stage1-card-scanner.md#L113-L143) (`## Non-Functional Requirements`)
*   **Discrepancy Description:** Missing dedicated `Risks & Mitigations` section mandated by `feature-spec-standard.md` covering API rate-limit exhaustion, cache bounds, 1080p thermal/CPU load, camera/ML Kit failures, and borderless/foil/symbol-only OCR limits.
*   **Rationale:** Risks and mitigations are currently scattered across CUJ 2 and NFRs without systematic failure-mode coverage.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Adding a concise `## Risks & Mitigations` section directly after `## Non-Functional Requirements` satisfies `feature-spec-standard.md` using existing `CatalogRepositoryException` and `150`-entry `_searchCache` bounds.
*   ***Proposed Edit:***
    *   Location: After `## Non-Functional Requirements` (line 118)
    *   Change: Insert `## Risks & Mitigations` table/bullets covering `429` rate limits (8s cooldown + `100ms` spacing + manual search fallback), `_searchCache` bounds (150 entries / 10-min TTL), `ResolutionPreset.high` thermal/CPU load (500ms throttle + `takePicture` fallback), ML Kit permission/model failures (manual search fallback), and borderless/pre-SV graphic-symbol cards (title-only fallback + HUD variant selector).

### [Issue 2] [`egm-codebase-details` / `egm-implementation-readiness`] - Severity: Blocker
*   **Affected Scope:** [Lines 156–160, 195–198](docs/designs/stage1-card-scanner.md#L156-L198) (Plan Items #2 & #8)
*   **Discrepancy Description:** Deleting `lib/core/services/card_text_extractor_service.dart` and removing `cardTextExtractorProvider` omits three production callers: `catalog_screen.dart` (L888–890), `physical_item_tab.dart` (L336–338), and `batch_scanner_sheet.dart` (L252–254).
*   **Rationale:** Build will fail unless all three callers are migrated to `mlKitServiceProvider`.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Valid compilation blocker verified in codebase.
*   ***Proposed Edit:***
    *   Location: `Detailed Implementation Plan`
    *   Change: Add `lib/features/catalog/presentation/catalog_screen.dart`, `lib/features/catalog/presentation/widgets/physical_item_tab.dart`, and `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` to Target Files, migrating `ref.read(cardTextExtractorProvider).extractSuggestedTitle(path)` to `ref.read(mlKitServiceProvider).extractSuggestedTitle(path)` (returning `Future<String?>`).

### [Issue 3] [`egm-implementation-readiness` / `egm-codebase-details`] - Severity: Blocker
*   **Affected Scope:** [Lines 149–165](docs/designs/stage1-card-scanner.md#L149-L165) (Plan Items #1 & #3)
*   **Discrepancy Description:** `MlKitService` raw OCR signatures, `RecognizedTextLine` schema, `translateTextOffline` retention, and `CardScanMatch` ownership/fields (impacting `rankCandidates` and `ScannerDetectedArHud.scanMatch`) are unspecified.
*   **Rationale:** Implementer cannot refactor `ml_kit_service.dart` without exact method and DTO signatures.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Valid contract gap.
*   ***Proposed Edit:***
    *   Location: Plan Items #1, #3, #4
    *   Change: Define `RecognizedTextLine(String text, double left, double top, double width, double height)` (normalized `0.0–1.0` relative to `logicalFrameSize`), `MlKitService.extractTextLinesFromInputImage(InputImage, {required Size logicalFrameSize, String? languageCode})`, `extractTextLinesFromImage(String imagePath, {String? languageCode})`, `extractSuggestedTitle(String imagePath)` (`Future<String?>`), and explicitly retain `translateTextOffline(String text, String targetLangCode)`. Move `CardScanMatch(title, collectorNumber, setCode)` (removing `centeringRatio` and `estimatedGrade`) to `lib/features/catalog/domain/scan_card_parser.dart`.

### [Issue 4] [`egm-comprehension` / `egm-implementation-readiness`] - Severity: Blocker
*   **Affected Scope:** [Lines 47, 68, 90–92, 167–175](docs/designs/stage1-card-scanner.md#L47-L175) (CUJ 1, Data Flow, Plan Item #4)
*   **Discrepancy Description:** `scan_card_parser.dart` lacks class/method signatures, exact reticle `[left, top, right, bottom]` bounds, complete stop-word/collector-number/noise regexes, and contradicts itself on 1-frame vs. 2-frame stability for `setCode + collectorNumber`.
*   **Rationale:** Contradictory stabilization rules and `etc.` lists leave core matching logic ambiguous.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Require 2 consecutive matching frames consistently (no single-frame bypass), specify exact centered `0.714` reticle ROI bounds (`left: 0.08, top: 0.12, right: 0.92, bottom: 0.88` mapped from widget padding/aspect), and list complete stop-word/regex rules.
*   ***Proposed Edit:***
    *   Location: Lines 47, 68, 90–92, 167–175
    *   Change: Standardize on 2 consecutive matching frames across CUJ 1, Data Flow, and Item #4; specify `ScanCardParser.parse(List<RecognizedTextLine> lines, {required CatalogProvider provider})` and `ScanFrameStabilizer.ingest(CardScanMatch match)` signatures, full stop-word set (`THE, AND, FOR, CARD, ILLUS, WIZARDS, GAME, FREAK, NINTENDO, CREATURES, POKEMON, MAGIC, TM, INC`), collector regexes (`\b0*(\d{1,4})\s*/\s*\d{1,4}\b`, `\b([A-Z]{2,4}\d{1,4})\b` for promos like `SWSH001`, `\b(TG\d{2}|GG\d{2})\b`), and noise header regexes.

### [Issue 5] [`egm-implementation-readiness` / `egm-codebase-details` / `egm-design` / `egm-zoom-out`] - Severity: Blocker
*   **Affected Scope:** [Lines 74, 95–104, 176–194](docs/designs/stage1-card-scanner.md#L74-L194) (Plan Items #5 & #7)
*   **Discrepancy Description:** `resolveScanCandidate` lacks return type (`Future<List<CatalogResult>>`), `ygoprodeck` behavior, single-card Scryfall `GET /cards/{set}/{number}` mapper (since `fromScryfall` expects `json['data'] is List`), `404` fallback, and TCGdex detail-fetch cap / empty-title behavior.
*   **Rationale:** Single-card Scryfall JSON will fail `CatalogMappers.fromScryfall` unless explicitly handled.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Reuse `CatalogRepositoryException` / `CatalogErrorType` and existing 150-entry / 10-min `_searchCache`. Add `CatalogMappers.fromScryfallCard(Map<String, dynamic>)` for single-card responses, strip `/total` from `collectorNumber`, query `/cards/{set}/{number}/{lang}` with fallback to `/cards/{set}/{number}` then `!"$title" unique:prints` on `404`. On TCGdex, fetch `/cards/{id}` for top `2` `localId`-matched candidates (or lazy on HUD variant tap if `collectorNumber` is null), and return `search(...)` fallback for `ygoprodeck`.
*   ***Proposed Edit:***
    *   Location: Plan Items #5, #6, #7
    *   Change: Update signatures, single-card Scryfall mapper, TCGdex `localId` normalization + cap of `2` details, and `CatalogRepositoryException` reuse.

### [Issue 6] [`egm-zoom-out` / `egm-comprehension` / `egm-design` / `egm-style`] - Severity: Major
*   **Affected Scope:** [Lines 38–41](docs/designs/stage1-card-scanner.md#L38-L41) (`## Open Questions`)
*   **Discrepancy Description:** Open Questions 1 and 2 contradict settled decisions in Goals, Alternative C, Plan #9 (`Delete scan_queue_provider.dart`), and Plan #10 (`500ms` throttle).
*   **Rationale:** Leaving resolved decisions as open questions creates spec contradiction.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Remove both resolved questions from `## Open Questions` (or replace `## Open Questions` with `"None — all Stage 1 design questions resolved."`).
*   ***Proposed Edit:***
    *   Location: Lines 38–41
    *   Change: Replace Question 1 & 2 with `"None — scan_queue_provider.dart deletion and 500ms throttle with ResolutionPreset.high are settled for Stage 1."`

### [Issue 7] [`egm-zoom-out` / `egm-comprehension`] - Severity: Major
*   **Affected Scope:** [Lines 70, 195–198, 205–211](docs/designs/stage1-card-scanner.md#L70-L211) (`Data Flow`, Plan Items #8 & #10)
*   **Discrepancy Description:** `ScanCoordinator` in the Mermaid diagram has no corresponding class in the plan, while `CardScannerScreen` accumulates orchestration state (`cardLanguage`, sequence IDs, `8s` `429` cooldown, stabilizer) in violation of `GEMINI.md` 150–200 line limit, and Item #8 hedges `"if needed"`.
*   **Rationale:** Consolidating scan orchestration into a Riverpod controller removes the phantom node and keeps `CardScannerScreen` declarative.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Define `ScanSessionController` (`NotifierProvider` in `catalog_providers.dart`) owning `cardLanguage` (`'en'` default), `ScanFrameStabilizer`, `DebouncedSearch`-style sequence guard, and `8s` `rateLimited` cooldown state, and align the Mermaid diagram label to `ScanSessionController`.
*   ***Proposed Edit:***
    *   Location: Data Flow (L70), Plan Items #8 & #10
    *   Change: Replace `ScanCoordinator` with `ScanSessionController` and remove `"if needed"` hedging in Item #8.

### [Issue 8] [`egm-zoom-out`] - Severity: Major
*   **Affected Scope:** [Lines 161–165](docs/designs/stage1-card-scanner.md#L161-L165) (Plan Item #3)
*   **Discrepancy Description:** Keeping `rankCandidates` in `lib/core/utils/card_art_hasher.dart` after deleting `dHash` and `detectFoilFromYPlane` leaves catalog logic in `core/` under a misleading filename.
*   **Rationale:** Violates `core/` vs. `features/catalog/` boundary.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Move `rankCandidates` into `lib/features/catalog/domain/scan_card_parser.dart` and delete `lib/core/utils/card_art_hasher.dart` (updating `lib/core/utils/README.md`).
*   ***Proposed Edit:***
    *   Location: Plan Item #3 & #4
    *   Change: Mark `lib/core/utils/card_art_hasher.dart` as `(Delete)` and move `rankCandidates(List<CatalogResult> candidates, CardScanMatch match)` into `lib/features/catalog/domain/scan_card_parser.dart`.

### [Issue 9] [`egm-implementation-readiness` / `egm-codebase-details`] - Severity: Major
*   **Affected Scope:** [Lines 181–186, 205–218](docs/designs/stage1-card-scanner.md#L181-L218) (Plan Items #6, #10, #11)
*   **Discrepancy Description:** `CatalogMappers` price metadata types/fallbacks (`double?` vs `String`, `_enrichScryfallEnglishPrices`) and `ScannerDetectedArHud` stale constructor params (`hasProofPhoto`, `detectedFoil`) are unspecified.
*   **Rationale:** Prevents mismatch between mappers and HUD consumers.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Specify `double?` for `priceNormal` and `priceFoil` (keeping `estimatedPrice = priceNormal ?? priceFoil` for existing screens, replacing `usdFoil` with `priceFoil`), `bool` for `foilOnly`, align `_enrichScryfallEnglishPrices`, and explicitly remove `hasProofPhoto` and `detectedFoil` from `ScannerDetectedArHud` and `card_scanner_screen.dart` (L403–404).
*   ***Proposed Edit:***
    *   Location: Plan Items #6, #10, #11
    *   Change: Add explicit types, fallback order, and constructor parameter removals.

### [Issue 10] [`egm-comprehension` / `egm-design` / `egm-implementation-readiness` / `egm-codebase-details`] - Severity: Major
*   **Affected Scope:** [Lines 53, 83–91, 205–231](docs/designs/stage1-card-scanner.md#L53-L231) (Plan Items #10 & #13)
*   **Discrepancy Description:** Missing `takePicture` manual capture flow, `JA` OCR script selection scope, incremental implementation phases, and accurate test plan (removing non-existent `dHash`/`1.35x` test references).
*   **Rationale:** Ensures buildable incremental steps and unambiguous fallback/JA behavior.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Specify `takePicture` -> `extractTextLinesFromImage` -> `ScanCardParser.parse` (bypassing 2-frame stabilizer), scope `JA` to `TextRecognitionScript.japanese` + standard collector-number matching, group Target Files into 4 buildable phases (Core OCR -> Domain/Data -> UI/L10n -> Tests/Docs), and list exact `scan_pipeline_test.dart` / `catalog_test.dart` test cases.
*   ***Proposed Edit:***
    *   Location: Plan Items #10, #13, and phase headers
    *   Change: Group into 4 incremental phases, document `takePicture` and `JA` scope, and fix test case list.

### [Issue 11] [`egm-implementation-readiness` / `egm-comprehension`] - Severity: Major
*   **Affected Scope:** [Lines 220–235](docs/designs/stage1-card-scanner.md#L220-L235) (Plan Items #12 & #14)
*   **Discrepancy Description:** Missing exact `.arb` key names/placeholders, generated `l10n` Dart files, `app_pt.arb` explanation, and explicit `README.md` paths (including `lib/features/catalog/presentation/widgets/README.md`).
*   **Rationale:** Prevents missing generated files and broken `README.md` contracts.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Enumerate exact ARB keys (`scannerCardLangLabel`, `scannerRateLimitCooldown`, `scannerOfflineError`, `scannerNoMatchHint`, `scannerManualCapture`, `scannerManualSearch`, `scannerFinishNormal`, `scannerFinishFoil`, `scannerPriceUnavailable`, `scannerEditionFallback`), add `lib/l10n/generated/`, and list all 8 exact `README.md` paths.
*   ***Proposed Edit:***
    *   Location: Plan Items #12 & #14
    *   Change: Add explicit ARB key list, `lib/l10n/generated/` note, and explicit `README.md` file list.

### [Issue 12] [`egm-design` / `egm-structural` / `egm-style`] - Severity: Major
*   **Affected Scope:** [Lines 115–141](docs/designs/stage1-card-scanner.md#L115-L141) (`## Non-Functional Requirements`, `## Alternatives Considered`)
*   **Discrepancy Description:** `"Rejected by author:"` attribution without linked issues/PRs violates `feature-spec-standard.md`; NFR claims (`>80%`, `prevents HTTP 429 bursts`) are uncalibrated.
*   **Rationale:** Grounded rationale and calibrated request counts avoid unsupported claims.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Remove `"Rejected by author:"` prefixes while keeping the technical rationale, and calibrate NFRs to exact request reductions (TCGdex detail calls reduced from up to 12 to 1–2 per scan; reduces client-triggered `429` bursts).
*   ***Proposed Edit:***
    *   Location: Lines 115–141
    *   Change: Calibrate NFRs and replace `"Rejected by author:"` with direct technical rationale.

### [Issue 13] [`egm-comprehension`] - Severity: Major
*   **Affected Scope:** [Lines 11–116](docs/designs/stage1-card-scanner.md#L11-L116) (`FeatureRange`)
*   **Discrepancy Description:** Project-specific symbols (`provisionalDeckProvider`, `ScannerZonalReticle`, `CatalogProvider`, `CatalogResult`, `CardScanMatch`, `EGM`) are used without brief inline definitions.
*   **Rationale:** Makes `FeatureRange` self-contained for zero-context readers.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Add a concise 1-line parenthetical/glossary definition on first mention of each term.
*   ***Proposed Edit:***
    *   Location: `Overview` and `Technical Plan`
    *   Change: Briefly define each term on first use.

### [Issue 14] [`egm-style` / `egm-structural` / `egm-zoom-out`] - Severity: Nit
*   **Affected Scope:** [Lines 15–219](docs/designs/stage1-card-scanner.md#L15-L219)
*   **Discrepancy Description:** Minor style/altitude issues (`"completely wrong"`, `"Fastest possible throughput"`, `"that erode user trust"`, `"structured debug logging"`, `"reliably"`, implementation-level `didUpdateWidget` / private field names in `FeatureRange`, and mixed `*   ` / `- ` list markers).
*   **Rationale:** Keeps prose objective, high-level sections at architectural altitude, and Markdown formatting uniform.
*   ***AI Suggestion:*** PROPOSE FIX
*   ***Justification:*** Clean, low-effort edits that improve readability.
*   ***Proposed Edit:***
    *   Location: Throughout `stage1-card-scanner.md`
    *   Change: Strip hyperbole/fluff, move private field names out of `FeatureRange`, and standardize unordered list bullets to `*   `.
