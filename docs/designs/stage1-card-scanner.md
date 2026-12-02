# Stage 1 Continuous Card Scanner (Magic & Pokémon)

*   **Author:** Capablank79
*   **Status:** Proposed
*   **Date:** 2026-11-30

--------------------------------------------------------------------------------

## Overview

AuraDeck's Stage 1 continuous card scanner lets collectors scan Magic: The Gathering and Pokémon cards one after another into a temporary staging deck (`provisionalDeckProvider`, a `SharedPreferences`-backed Riverpod staging list of scanned cards) and then transfer them into a binder, showing each card's identity and market value. This document defines the technical design to fix card and edition matching against Scryfall and TCGdex without a backend (no Supabase or Cloudflare in Stage 1), display finish-aware market prices, and remove dead or misleading heuristics.

## The Problem

Today, the continuous scanner frequently returns wrong cards, wrong printings, and inaccurate prices while running unused or misleading code:

1.  **Exact identifiers are discarded:** `CardScannerScreen._resolveCatalogCandidates` queries `CatalogRepository.search` with only `match.title`, ignoring extracted `setCode` and `collectorNumber` on `CardScanMatch` (the OCR match DTO).
2.  **Noisy OCR triggers premature lookups:** `_setTokenRegex` matches common 3–4 letter English words (`THE`, `AND`, `CARD`) in the bottom 32% of the full camera frame, setting `highConfidence = true` on a single frame and bypassing 2-frame title stability. `fallbackTitle` also accepts arbitrary text lines when the top zone misses, and `ResolutionPreset.medium` blurs 6pt collector numbers.
3.  **API queries collapse printings or fan out:** Scryfall queries omit `unique:prints` and exact quoting (`!"$name"`). TCGdex `/v2/{lang}/cards?name=...` returns summary objects without `set` or `pricing`, and `_enrichTcgdexPrices` fetches details only for the first 12 items before ranking.
4.  **Fabricated foil pricing and broken HUD toggle:** `CardScannerScreen` and `ScannerDetectedArHud` ignore `metadata['usdFoil']` / TCGdex `holofoil` prices and multiply `estimatedPrice * 1.35`, while `detectFoilFromYPlane` triggers false foil states on sleeve glare. When a card is not auto-detected as foil, no foil toggle renders.
5.  **UI locale coupled to card language:** Passing the app UI locale to Scryfall/TCGdex causes failed localized queries and fallback loops when scanning English cards on a Spanish UI.
6.  **Over-developed dead code and silent failures:** `CardArtHasher.computeLuminanceDHash` runs every frame without `candidateHashes`, `estimateCentering` fabricates PSA grades from OCR text boxes, `_proofImageUrl` is never set, `scan_queue_provider.dart` is unused by the scanner, `scan_history_provider.dart` logs unconfirmed matches, and there is no manual capture/search fallback when `startImageStream` fails.

## Goals

*   Deliver exact-printing identification for **Magic (`CatalogProvider.scryfall`)** and **Pokémon (`CatalogProvider.tcgdex`)** using reticle-scoped OCR (`setCode`, `collectorNumber`, `title`) and 2-frame stability.
*   Display finish-aware market prices (`Normal` vs. `Foil / Holo`) directly from Scryfall and TCGdex metadata, showing `"N/A"` when unavailable and removing the `1.35x` multiplier.
*   Decouple card scan language from the app UI locale (defaulting to `EN` with a quick `EN / ES / JA` selector in the scanner HUD).
*   Preserve the continuous scan flow (`CardScannerScreen` -> `provisionalDeckProvider` -> binder) with explicit manual capture/search fallback and visible `429` cooldown or offline feedback.
*   Remove dead Stage 1 heuristics (`computeLuminanceDHash`, `detectFoilFromYPlane`, `estimateCentering`, `_proofImageUrl`, `scan_queue_provider.dart`, and pre-confirmation `scan_history_provider` writes) while keeping abstract repository/service interfaces intact for Stage 2.

## Non-Goals

*   Supabase database sync, auth sync, or Cloudflare R2 image uploads (deferred to Stage 2).
*   Client-side bulk image-hash databases or server-side visual embedding search for borderless/full-art cards without readable text (deferred to Stage 2).
*   Supporting additional TCGs beyond Magic and Pokémon in the Stage 1 scanner (e.g., Yu-Gi-Oh!, One Piece, Lorcana).

## Open Questions

*   None — `scan_queue_provider.dart` deletion and the fixed `500ms` frame throttle with `ResolutionPreset.high` are settled for Stage 1.

## Critical User Journeys (CUJs)

### CUJ 1: Continuous Scan of Magic and Pokémon Cards into Provisional Deck
*   **Given**: The user opens `CardScannerScreen` for a Magic or Pokémon collection with card scan language set to `EN` (or switched to `ES` / `JA`).
*   **When**: The user centers a card inside `ScannerZonalReticle` (the centered `0.714` aspect-ratio card overlay) and holds it steady across 2 consecutive matching frames.
*   **Then**: The scanner resolves the exact printing (`CatalogResult`, the normalized provider card DTO) from Scryfall or TCGdex, displays the card title, set, Normal/Foil toggle and price in `ScannerDetectedArHud`, and upon user tap adds the card to `provisionalDeckProvider` and resumes scanning the next card.

### CUJ 2: Manual Fallback When Camera Stream or OCR Fails
*   **Given**: The user runs on an emulator or device where `startImageStream` fails, or scans a card with unreadable/glare-obscured text.
*   **When**: Auto-scan cannot stream or returns no match / rate-limit cooldown.
*   **Then**: The HUD surfaces the cooldown/error state without freezing silently, and the user can tap a manual capture button (single-photo OCR bypassing 2-frame stabilization) or open manual text search to pick and add the card to `provisionalDeckProvider`.

--------------------------------------------------------------------------------

## Technical Plan (Architecture)

The Stage 1 scanner redesign separates raw on-device OCR from game-specific card parsing, stabilizes frames in a Riverpod controller (`ScanSessionController`) before issuing network calls, and routes lookups through a dedicated exact-resolution path in `CatalogRepository`.

### Data Flow

```mermaid
flowchart TD
    A["Camera Frame (ResolutionPreset.high, 500ms)"] --> B["Core OCR Service (raw RecognizedTextLine + boxes)"]
    B --> C["Reticle ROI Filter + Game Parser (Magic / Pokemon)"]
    C --> D["ScanSessionController (2-frame stability + sequence guard + cardLanguage)"]
    D -- "Not stable yet" --> A
    D -- "Stable 2 frames" --> E["CatalogRepository.resolveScanCandidate"]
    E --> F{"Provider"}
    F -- "Scryfall" --> G["GET /cards/{set}/{number} -> fallback !\"title\" unique:prints"]
    F -- "TCGdex" --> H["Filter by localId -> fetch /cards/{id} (top 2, or lazy on tap)"]
    G --> I["ScannerDetectedArHud (Normal/Foil real prices + EN/ES/JA)"]
    H --> I
    I -- "User confirms" --> J["provisionalDeckProvider -> Binder"]
    I -- "429 (8s cooldown) / Offline / No match / Stream error" --> K["Non-blocking HUD badge + Manual Capture/Search"]
```

### Architectural Components & Boundaries

1.  **Unified Raw OCR Abstraction (`lib/core/services/`)**
    *   Consolidate `CardTextExtractorService` and `MlKitService` into a single raw OCR service interface returning normalized text lines with bounding boxes relative to the logical image size, selecting `TextRecognitionScript.japanese` when `cardLanguage == 'ja'` and `latin` otherwise, while retaining `translateTextOffline`.
    *   Remove game-specific regexes and `estimateCentering` from `core/services` so `core/` stays game-agnostic.

2.  **Reticle-Scoped Game Parsers, Ranking & Frame Stabilizer (`lib/features/catalog/domain/`)**
    *   Filter OCR lines to the centered `ScannerZonalReticle` region before parsing, eliminating background text outside the card frame.
    *   Move `rankCandidates` out of `lib/core/utils/card_art_hasher.dart` into the catalog domain and delete `card_art_hasher.dart` until Stage 2.
    *   Split parsing by `CatalogProvider` (`MagicScanParser`, `PokemonScanParser`):
        *   **Collector Number & Set Code:** Require a valid collector number pattern plus a validated set token (excluding English/TCG stop-words).
        *   **Title Extraction:** Expand header noise filtering (`Trainer`, `Supporter`, `Item`, `Stadium`, `Tool`, `Evolves from`, `VSTAR`, Magic mana tokens) and remove the catch-all `fallbackTitle` in continuous auto-scan mode. For `JA` scans, rely on `TextRecognitionScript.japanese` with standard collector-number matching rather than custom Japanese grammar rules.
    *   Require 2 consecutive matching frames in `ScanSessionController` before triggering a network lookup, using a sequence guard (reusing the `DebouncedSearch` generation pattern) so stale async responses are discarded.

3.  **Exact Catalog Resolution & Finish-Aware Pricing (`lib/features/catalog/data/`)**
    *   Add `resolveScanCandidate` to `CatalogRepository` while keeping `search(...)` unchanged for manual text search callers. Reuse `CatalogRepositoryException` / `CatalogErrorType` (`rateLimited`, `offline`, `unavailable`) and the existing 150-entry / 10-minute `_searchCache` (isolating scan cache keys from free-text `search` keys).
    *   **Scryfall:** Query `GET /cards/{set}/{number}` (with `/{lang}` when non-English, falling back to English and then `!"$title" unique:prints` on `404`) when `setCode` and `collectorNumber` are present; otherwise query `!"$title" unique:prints`. Enforce `>=100ms` spacing between Scryfall requests and deduplicate identical in-flight queries.
    *   **TCGdex:** Query `/v2/{lang}/cards?name={title}` and filter/prioritize by normalized `localId` before fetching `/cards/{id}`, capping eager detail fetches to the top 2 matches (or fetching lazily on variant selection when `collectorNumber` is absent). Populate `setCode` from `set.id`.
    *   **Finish-Aware Pricing:** Store `priceNormal`, `priceFoil`, and `foilOnly` explicitly in `CatalogResult.metadata`, removing the `1.35x` multiplier everywhere.

4.  **HUD Cleanup, Language Decoupling & Manual Fallback (`lib/features/catalog/presentation/`)**
    *   Upgrade camera preset from `ResolutionPreset.medium` to `ResolutionPreset.high` with a fixed `500ms` frame throttle, keeping orchestration state (`cardLanguage`, cooldowns, sequence guard) in `ScanSessionController` and extracting dedicated sub-widgets to respect `GEMINI.md`'s 150–200 line widget limit.
    *   Decouple `cardLanguage` from `Localizations.localeOf(context)`—default to `'en'` with a quick `EN / ES / JA` selector chip.
    *   In `ScannerDetectedArHud`, always render a **Normal / Foil** toggle (defaulting to Normal, or Foil for foil-only printings), displaying the exact price for the selected finish or `"N/A"` if unavailable.
    *   Add an explicit manual capture (`takePicture` -> single-frame OCR) / manual search fallback button when `startImageStream` is unavailable, surface non-blocking HUD badges for `8s` `429` cooldowns, offline errors, and no-match states, and remove dead Stage 1 code (`computeLuminanceDHash`, `detectFoilFromYPlane`, `estimateCentering`, `hasProofPhoto`, pre-confirmation `scanHistoryProvider` writes, and `scan_queue_provider.dart`).

## Non-Functional Requirements

*   **Performance & Rate-Limit Economics:** Replacing TCGdex's 12-request N+1 detail fan-out with 1–2 `localId`-filtered detail fetches and gating Scryfall calls behind 2-frame stability + `100ms` spacing reduces per-scan TCGdex detail traffic from up to 12 requests to 1–2 and reduces client-triggered HTTP `429` bursts.
*   **Observability:** Replace silent `catch (_)` blocks in `CardScannerScreen`, `HttpCatalogRepository`, and `MlKitService` with debug logging (`debugPrint` behind `kDebugMode`) for extracted `CardScanMatch` fields, query strings, HTTP status codes, and dropped frames.
*   **Stage 2 Compatibility:** Abstract interfaces (`CatalogRepository`, `BinderRepository`, `MediaStorageService`, `BillingService`) remain intact so Supabase and Cloudflare R2 can be swapped in during Stage 2 without modifying presentation widgets.

## Risks & Mitigations

*   **API Rate-Limit Exhaustion (`429`):** Continuous scanning can still hit upstream rate limits on shared IPs. *Mitigation:* Enforce `100ms` Scryfall spacing, in-flight query deduplication, and `8s` cooldown via `CatalogRepositoryException(CatalogErrorType.rateLimited)`, pausing auto-lookups while offering manual search.
*   **In-Memory Cache Growth:** Long continuous sessions accumulate cached responses. *Mitigation:* Reuse `HttpCatalogRepository._searchCache` (150-entry cap with oldest-key eviction and 10-minute TTL).
*   **Thermal / CPU Load at `ResolutionPreset.high`:** 1080p frames increase OCR latency on low-end Android devices. *Mitigation:* Gate processing with a fixed `500ms` throttle and single-in-flight `_processing` guard, with `takePicture` manual capture as fallback.
*   **Camera Permission Denial & Offline ML Kit Model Failures:** Denied permissions or missing Japanese ML Kit models block live scanning. *Mitigation:* Surface permission/offline state in the HUD and provide direct manual text search fallback.
*   **Borderless, Foil-Glare & Graphic-Symbol Cards:** Cards without readable text or pre-Scarlet & Violet Pokémon cards with graphic set symbols cannot resolve by `setCode` alone. *Mitigation:* Fall back to quoted title search (`!"$title" unique:prints` / TCGdex `name=`) and lazy variant selection in `ScannerDetectedArHud`.

--------------------------------------------------------------------------------

## Alternatives Considered

### Alternative A: Server-Side Visual Recognition / Vector Embeddings (Collectr-Style)
*   **Pros**: Recognizes borderless, full-art, and heavily occluded cards without relying on legible OCR text or collector numbers.
*   **Cons**: Requires hosting, indexing, and querying an image-embedding database and API infrastructure (Supabase + Cloudflare R2 or a dedicated vision service), adding operational cost and latency.
*   **Reason for Rejection**: Supabase and Cloudflare infrastructure are deferred to Stage 2; Stage 1 must run client-side against Scryfall and TCGdex.

### Alternative B: Client-Side Bulk Database + Local Perceptual Hashing (`dHash` / `pHash`) Index
*   **Pros**: Enables visual edition disambiguation on-device when collector numbers are blurred or obscured.
*   **Cons**: Requires downloading, storing, and periodically syncing thousands of card image hashes on the user's device, increasing app storage footprint and sync complexity before a Stage 2 backend exists.
*   **Reason for Rejection**: Stage 1 remains lightweight without building or maintaining a local bulk image-hash sync pipeline before Stage 2.

### Alternative C: Auto-Enqueue Continuous Scanning via `scan_queue_provider.dart` Without Per-Card HUD Confirmation
*   **Pros**: Higher throughput by skipping per-card confirmation when scanning large stacks of identical-edition bulk cards.
*   **Cons**: Without visual embeddings, a single OCR misread silently queues the wrong card into `SharedPreferences` without giving the collector a chance to verify the printing or toggle Normal vs. Foil finish.
*   **Reason for Rejection**: Keeping the quick-confirm HUD (`ScannerDetectedArHud`) per scanned card avoids silent mis-queues and eliminates the duplicate `scan_queue_provider.dart` store in Stage 1.

### Alternative D: Retaining `detectFoilFromYPlane` + `1.35x` Multiplier and `estimateCentering`
*   **Pros**: Zero code changes to existing HUD badges.
*   **Cons**: `detectFoilFromYPlane` misfires on sleeve/ambient glare, the `1.35x` multiplier double-inflates foil-only cards instead of reading real API foil prices, and `estimateCentering` fabricates PSA grades from OCR text bounding boxes rather than physical card borders.
*   **Reason for Rejection**: Both mechanisms produce inaccurate market values and fabricated grading metrics.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

The implementation is partitioned into 4 incremental phases, each leaving the codebase buildable and testable (`flutter analyze` + `flutter test`).

### Phase 1: Core OCR Consolidation & Dead Utility Removal

#### 1. `lib/core/services/ml_kit_service.dart` (Modify)
*   **Type / Scope**: Core OCR Service Abstraction
*   **Changes & Rationale**:
    *   Define `class RecognizedTextLine { final String text; final double left, top, width, height; }` with coordinates normalized to `[0.0, 1.0]` relative to `logicalFrameSize`.
    *   Update `MlKitService` interface to:
        *   `Future<List<RecognizedTextLine>> extractTextLinesFromInputImage(InputImage inputImage, {required Size logicalFrameSize, String? languageCode})`
        *   `Future<List<RecognizedTextLine>> extractTextLinesFromImage(String imagePath, {String? languageCode})`
        *   `Future<String?> extractSuggestedTitle(String imagePath)` (replaces both `extractCardTitleFromImage` and `CardTextExtractorService.extractSuggestedTitle`)
        *   Retain `Future<String> translateTextOffline(String text, String targetLangCode)` (used by `scan_history_sheet.dart`) and `Future<void> dispose()`.
    *   Remove `CardScanMatch`, `extractCardDataFromImage`, `extractCardDataFromInputImage`, `_setTokenRegex`, `_noiseHeaderRegex`, `parseZonalRecognizedText`, and `estimateCentering` from `ml_kit_service.dart`.
    *   Update `DeviceMlKitService` (selecting `_japaneseRecognizer` when `languageCode == 'ja'`, `_latinRecognizer` otherwise; logging errors under `kDebugMode`) and `MockMlKitService({List<RecognizedTextLine> stubbedLines = const [], String? stubbedTitle, bool supported = false})`.

#### 2. `lib/core/services/card_text_extractor_service.dart` (Delete)
*   **Type / Scope**: Redundant Core OCR Facade
*   **Changes & Rationale**:
    *   Delete duplicate `TextRecognizer` wrapper after folding `extractSuggestedTitle` into `MlKitService`.

#### 3. `lib/features/catalog/presentation/catalog_screen.dart`, `lib/features/catalog/presentation/widgets/physical_item_tab.dart`, `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` (Modify)
*   **Type / Scope**: Existing `cardTextExtractorProvider` Callers
*   **Changes & Rationale**:
    *   Migrate all three existing callers (`catalog_screen.dart` L888–890, `physical_item_tab.dart` L336–338, `batch_scanner_sheet.dart` L252–254) from `ref.read(cardTextExtractorProvider).extractSuggestedTitle(image.path)` to `ref.read(mlKitServiceProvider).extractSuggestedTitle(image.path)` so Phase 1 compiles cleanly.

#### 4. `lib/core/utils/card_art_hasher.dart` (Delete)
*   **Type / Scope**: Dead Art-Hashing & Glare Utility
*   **Changes & Rationale**:
    *   Delete `computeLuminanceDHash`, `hammingDistance64`, and `detectFoilFromYPlane`; move `rankCandidates` into `lib/features/catalog/domain/scan_card_parser.dart` so `core/` has no catalog coupling.

---

### Phase 2: Domain Parser, Exact Catalog Resolution & Finish-Aware Pricing

#### 5. `lib/features/catalog/domain/scan_card_parser.dart` (Create)
*   **Type / Scope**: Domain Parser, Ranking & Frame Stabilizer
*   **Changes & Rationale**:
    *   Define `class CardScanMatch { final String title; final String? collectorNumber; final String? setCode; }`.
    *   Implement `class ScanCardParser`:
        *   `static const Rect defaultReticleBounds = Rect.fromLTRB(0.08, 0.12, 0.92, 0.88);` (matching `ScannerZonalReticle`'s centered `0.714` frame; lines outside `reticleBounds` are discarded before parsing).
        *   `static CardScanMatch parse(List<RecognizedTextLine> lines, {required CatalogProvider provider, Rect reticleBounds = defaultReticleBounds})`.
        *   Complete stop-word exclusion set for `setCode`: `{'THE', 'AND', 'FOR', 'CARD', 'ILLUS', 'WIZARDS', 'GAME', 'FREAK', 'NINTENDO', 'CREATURES', 'POKEMON', 'MAGIC', 'TM', 'INC', 'TCG', 'USA', 'LTD', 'LLC'}`.
        *   Collector number regexes: slash (`\b0*(\d{1,4})\s*/\s*\d{1,4}\b`), promo (`\b([A-Z]{2,4}\d{1,4})\b`, e.g., `SWSH001`), subset (`\b(TG\d{2}|GG\d{2}|SV\d{2,3})\b`), and hash (`#0*(\d{1,4})\b`).
        *   Noise header regex: `^(HP\s*\d+|\d+\s*HP|[0-9/#.\-+× ]+|STAGE\s*\d|BASIC|FASE\s*\d|BÁSICO|TRAINER|SUPPORTER|ITEM|STADIUM|TOOL|VSTAR|VMAX|EX|GX|EVOLVES\s+FROM.*)$`.
        *   Strip trailing Magic mana tokens (`\{[WUBRGC0-9X]+\}`) from title candidates and omit catch-all `fallbackTitle`.
    *   Implement `class ScanFrameStabilizer`:
        *   `CardScanMatch? ingest(CardScanMatch match)` requiring `2` consecutive frames with matching normalized `title` (length `>= 2`) or matching `setCode + collectorNumber` before returning the stabilized `CardScanMatch`; `void reset()` clears pending state on blank/mismatched frames.
    *   Include `List<CatalogResult> rankCandidates(List<CatalogResult> candidates, CardScanMatch match)` scoring exact `title`, `collectorNumber` (`localId`), and `setCode`.

#### 6. `lib/features/catalog/data/catalog_repository.dart` (Modify)
*   **Type / Scope**: Abstract Repository Contract
*   **Changes & Rationale**:
    *   Add `Future<List<CatalogResult>> resolveScanCandidate({required CatalogProvider provider, required String title, String? setCode, String? collectorNumber, required String cardLanguage});` while preserving `search({provider, query, languageCode})`.

#### 7. `lib/features/catalog/data/catalog_mappers.dart` (Modify)
*   **Type / Scope**: API Response Mapper
*   **Changes & Rationale**:
    *   Add `static CatalogResult? fromScryfallCard(Map<String, dynamic> cardJson)` for single-card `GET /cards/{set}/{number}` responses (shared by `fromScryfall` list mapping).
    *   Add `static CatalogResult fromTcgdexDetail(Map<String, dynamic> cardJson)` extracting `metadata['setCode'] = cardJson['set']?['id']?.toString()`, `priceNormal`, `priceFoil`, and `foilOnly`.
    *   Standardize price metadata across Scryfall and TCGdex:
        *   `metadata['priceNormal']` (`double?`): Scryfall `usd ?? (eur * 1.08)`; TCGdex `normal ?? cardmarket.trend`.
        *   `metadata['priceFoil']` (`double?`, replacing `usdFoil`): Scryfall `usd_foil ?? usd_etched ?? (eur_foil * 1.08)`; TCGdex `holofoil ?? reverse-holofoil`.
        *   `metadata['foilOnly']` (`bool`): `priceNormal == null && priceFoil != null`.
        *   Keep `CatalogResult.estimatedPrice = priceNormal ?? priceFoil` for existing consumers (`CatalogScreen`, `ProvisionalDeckScreen`).

#### 8. `lib/features/catalog/data/http_catalog_repository.dart` (Modify)
*   **Type / Scope**: HTTP Repository Implementation
*   **Changes & Rationale**:
    *   Implement `resolveScanCandidate`:
        *   Reuse `CatalogRepositoryException` / `CatalogErrorType` and `_searchCache` (150-entry cap, 10-minute TTL) with isolated keys `scan:${provider.sourceType}:$cardLanguage:${setCode ?? ''}:${collectorNumber ?? ''}:${title.toLowerCase()}`.
        *   **Scryfall:** Strip `/total` from `collectorNumber`. When `setCode` + `collectorNumber` are present, query `GET /cards/{set}/{number}/{lang}` (if `cardLanguage != 'en'`, falling back to `GET /cards/{set}/{number}` on `404`), then fall back to `!"$title" unique:prints` if `404` and `title.isNotEmpty`. Enforce `>=100ms` minimum interval between Scryfall requests and deduplicate identical in-flight `Future`s. Update `_enrichScryfallEnglishPrices` to populate `priceNormal`, `priceFoil`, and `foilOnly`.
        *   **TCGdex:** Query `/v2/{lang}/cards?name={title}` (falling back to `'en'` for `'ja'`/`'es'` if empty). Normalize `123/198` -> `123`, filter/prioritize summaries by `localId` before calling `_fetchTcgdexDetail`, and cap eager detail fetches to the top `2` matched candidates (returning remaining summaries for lazy detail fetch if needed). If `title.isEmpty` and `setCode` + `collectorNumber` are present, query `/v2/{lang}/sets/{setCode}/{collectorNumber}`.
        *   **YGOPRODeck:** Delegate `CatalogProvider.ygoprodeck` to `search(...)` for interface completeness.
    *   Log HTTP status codes, `429`s, and parse errors under `kDebugMode`.

---

### Phase 3: Providers, Scanner UI, Cleanup & Localization

#### 9. `lib/features/catalog/providers/catalog_providers.dart` (Modify)
*   **Type / Scope**: Riverpod Providers & Session Controller
*   **Changes & Rationale**:
    *   Remove `cardTextExtractorProvider`.
    *   Add `ScanSessionState` and `ScanSessionController` (`NotifierProvider<ScanSessionController, ScanSessionState>`), owning `cardLanguage` (`'en'` default, ephemeral per session), `ScanFrameStabilizer`, `DebouncedSearch`-style `_generation` sequence guard, and `8s` `rateLimited` cooldown state (`cooldownUntil`).

#### 10. `lib/features/catalog/providers/scan_queue_provider.dart` (Delete) & `lib/features/catalog/presentation/widgets/scan_queue_tray_bar.dart` (Delete)
*   **Type / Scope**: Unused Duplicate Staging Store & Widget
*   **Changes & Rationale**:
    *   Delete both unused files in Stage 1 since `CardScannerScreen` routes confirmed scans directly to `provisionalDeckProvider`.

#### 11. `lib/features/catalog/presentation/card_scanner_screen.dart` (Modify)
*   **Type / Scope**: Scanner Screen
*   **Changes & Rationale**:
    *   Initialize camera with `ResolutionPreset.high` and fixed `500ms` stream throttle; delegate OCR stabilization, sequence guard, `cardLanguage`, and `8s` `rateLimited` cooldowns to `ScanSessionController` (`scanSessionProvider`).
    *   Keep `CardScannerScreen` under `GEMINI.md`'s 150–200 line limit by extracting private sub-widgets (`_ScannerTopControls`, `_ScannerStatusBanner`) for the `EN / ES / JA` selector, `429`/offline/no-match badges (no-match triggers after 3 consecutive stabilized lookups returning empty), and manual `takePicture` -> `extractTextLinesFromImage` -> `ScanCardParser.parse` (single-frame bypass) / manual search fallback.
    *   Remove `computeLuminanceDHash`, `detectFoilFromYPlane`, `_proofImageUrl`, `centering_ratio`, `estimated_grade`, `art_dhash`, `proof_image_url`, and the `1.35x` multiplier; record `scanHistoryProvider` only on explicit user confirmation in `_confirmSelection`, passing real `priceFoil` vs. `priceNormal` and removing `hasProofPhoto` / `detectedFoil` arguments to `ScannerDetectedArHud`.

#### 12. `lib/features/catalog/presentation/widgets/scanner_ar_hud.dart` (Modify)
*   **Type / Scope**: Scanner Overlay & Confirmation HUD
*   **Changes & Rationale**:
    *   Import `CardScanMatch` from `scan_card_parser.dart` and remove `hasProofPhoto` and `detectedFoil` constructor parameters, `dHash` reticle box, `centeringRatio`/`estimatedGrade` badge, and `1.35x` multiplier.
    *   Reset selection/finish override when `candidates` changes.
    *   Always render the **Normal / Foil** toggle chip (defaulting to Foil when `foilOnly == true`, else Normal), displaying `priceFoil` or `priceNormal` (`AppLocalizations.scannerPriceUnavailable` when `null`), and localize edition fallback labels (`scannerEditionFallback(index)`).

#### 13. `lib/l10n/app_en.arb`, `lib/l10n/app_es.arb`, `lib/l10n/app_ja.arb`, `lib/l10n/app_pt.arb` & `lib/l10n/generated/` (Modify)
*   **Type / Scope**: Localization Catalogs (`flutter gen-l10n`, preserving all 4 existing UI locales including `app_pt.arb`)
*   **Changes & Rationale**:
    *   Add ARB keys: `scannerCardLangLabel`, `scannerRateLimitCooldown`, `scannerOfflineError`, `scannerNoMatchHint`, `scannerManualCapture`, `scannerManualSearch`, `scannerFinishNormal`, `scannerFinishFoil`, `scannerPriceUnavailable` (`"N/A"`), and `scannerEditionFallback` (`"Ed. {index}"` with `{ "index": { "type": "int" } }`), and regenerate `lib/l10n/generated/`.

---

### Phase 4: Tests & EGM Contract Documentation

#### 14. `test/features/catalog/scan_pipeline_test.dart` & `test/features/catalog/catalog_test.dart` (Modify)
*   **Type / Scope**: Unit & Pipeline Tests
*   **Changes & Rationale**:
    *   Remove obsolete `scan_queue_provider.dart` tests (lines 55–81 of `scan_pipeline_test.dart`).
    *   Add `ScanCardParser` & `ScanFrameStabilizer` tests: out-of-reticle line filtering, stop-word rejection (`THE`, `WIZARDS`), Pokémon noise headers (`Trainer`, `Evolves from`), promo collector regexes (`SWSH001`, `TG01/TG30`), and 2-frame stabilization requirement.
    *   Add `HttpCatalogRepository.resolveScanCandidate` tests with mocked `http.Client`: Scryfall `GET /cards/{set}/{number}` single-card JSON + `404` fallback to `!"$title" unique:prints`, TCGdex `localId` pre-filtering capping detail requests to `<= 2`, `priceNormal`/`priceFoil`/`foilOnly` assertions, and cache key isolation between `search` and `resolveScanCandidate`.
    *   Add `ScannerDetectedArHud` widget test verifying Normal/Foil toggle visibility and `"N/A"` / real price rendering.

#### 15. EGM Contract `README.md` Updates (Modify)
*   **Type / Scope**: EGM Documentation Contracts
*   **Changes & Rationale**:
    *   Update `lib/core/services/README.md` (unified `MlKitService`, deleted `card_text_extractor_service.dart`), `lib/core/utils/README.md` (deleted `card_art_hasher.dart`), `lib/features/catalog/README.md`, `lib/features/catalog/domain/README.md` (`ScanCardParser`, `ScanFrameStabilizer`, `CardScanMatch`, `rankCandidates`), `lib/features/catalog/data/README.md` (`resolveScanCandidate`, `fromScryfallCard`, `fromTcgdexDetail`), `lib/features/catalog/providers/README.md` (`ScanSessionController`, removed `scan_queue_provider.dart` & `cardTextExtractorProvider`), `lib/features/catalog/presentation/README.md`, and `lib/features/catalog/presentation/widgets/README.md` (removed `scan_queue_tray_bar.dart`).
