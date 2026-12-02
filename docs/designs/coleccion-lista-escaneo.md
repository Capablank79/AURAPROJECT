# Colección, Lista de Escaneo y PreGrader Pro Teaser

*   **Author:** Capablank79
*   **Status:** Proposed
*   **Date:** 2026-12-01

--------------------------------------------------------------------------------

## Overview

AuraDeck separates collectible binder management (**Colección / Vitrinas**) from game deck building (**Mazos**), connected through a single staging queue (**Lista de Escaneo**, repurposed from `ProvisionalDeckScreen` and `provisionalDeckProvider`). In **Stage 1** (local Colección + Lista de Escaneo scope), the logged-in home screen displays two top tabs (**Colección** | **Mazos** badged *"Próximamente"*), **PreGrader** (an optical card-centering and border-grading assistant) is gated behind a disabled Pro teaser for Aura Pro, and all scanned cards stay in **Lista de Escaneo** until the user explicitly sends them to a Vitrina (whose capacity is bounded by `maxSlots`, the binder's maximum pocket count) or a Mazo once Mazos launches.

## The Problem

1.  **Scanner bypasses Lista de Escaneo and writes to hidden Decks:** `BinderHomeScreen._openQuickScan` auto-creates a Magic deck in `decksProvider` and writes scanned cards directly there, while `AuthScreen._runAuthAction` auto-commits `provisionalDeckProvider` to `decksProvider` on login without clearing `provisionalDeckProvider`. Logged-in users also have no entry point to `ProvisionalDeckScreen` from the scanner hub.
2.  **Slot collisions and mixed-game corruption on binder import:** `commitProvisionalScansToBinder` hardcodes `positionIndex: 0` for every imported card, skips `binder.maxSlots` checks, and stamps all cards with a single `ProvisionalDeckState.gameType` instead of tracking `collectionCode` and `externalId` per card. `importPendingScansButton` also auto-commits to `matching.first` without a Vitrina picker.
3.  **Unreachable local search & monolithic `BinderHomeScreen`:** `BinderHomeScreen` is 1,453 lines, `_CollectionQuickSearchView` hardcodes `_onlineMode = true` (leaving `_SearchMatchesList` unreachable), and `ProvisionalDeckScreen` shows the "lost without login" banner even when logged in while never clearing `auradeck_provisional_deck_v1` on logout.
4.  **Unguarded PreGrader route:** `/grader` in `app_router.dart` has no Pro/disabled guard, and `BinderHomeScreen` opens `PreGraderScreen` directly without a Pro teaser.

## Goals

*   Add two top tabs in `BinderHomeScreen` (**Colección** | **Mazos** *"Próximamente"*) while extracting tab views into modular widget files under `lib/features/binder/presentation/widgets/`.
*   Gate PreGrader (`/grader` and the `BinderHomeScreen` `AppBar` action) behind a Pro teaser sheet explaining optical centering (PSA/BGS) for Aura Pro, keeping `PreGraderScreen` code intact.
*   Repurpose `ProvisionalDeckScreen` and `provisionalDeckProvider` as the single **Lista de Escaneo** fed by the scanner (with and without login), removing auto-commit on login and `_openQuickScan` hidden deck writes.
*   Support mixed Magic & Pokémon entries in **Lista de Escaneo** (`collectionCode` + `externalId` per entry with backward-compatible `fromJson`), explicit **Vitrina picker** with free-slot allocation (`positionIndex < binder.maxSlots`), **"Enviar a Mazo"** badged *"Próximamente"*, and logout cleanup of `auradeck_provisional_deck_v1`.
*   Re-enable the **En mis vitrinas | Catálogo online** toggle (`_SearchMatchesList`) in `_CollectionQuickSearchView`, keeping `batch_scanner_sheet.dart` intact inside `CatalogScreen`.

## Non-Goals

*   Implementing the full **Mazos** tab, deck builder, or `DeckPlaytesterScreen` enhancements (deferred to the next stage).
*   Deleting `DecksScreen`, `GoldfishEngine`, `PreGraderScreen`, or `AuraAiStrategyTab`.
*   **Stage 2** features: Supabase / Cloudflare R2 backend sync and full Mazos deck-building/playtesting.

## Open Questions

*   None — all scope, naming, and state-lifecycle decisions for Stage 1 Colección and Lista de Escaneo are resolved.

## Critical User Journeys (CUJs)

### CUJ 1: Scanning into Lista de Escaneo and Sending to a Vitrina
*   **Given**: A logged-in or guest user scans Magic and/or Pokémon cards via `CardScannerScreen`.
*   **When**: Each card is confirmed in the scanner HUD.
*   **Then**: Cards accumulate in **Lista de Escaneo** (`ProvisionalDeckScreen`) without auto-sending to any binder or deck. Guests see a warning that the list is not saved to an account unless they sign in. Logged-in users tap **Enviar a Vitrina**, pick a target Vitrina (or create one), and only the committed cards are assigned free `positionIndex` slots and removed from Lista de Escaneo.

### CUJ 2: Exploring Top Tabs and PreGrader Pro Teaser
*   **Given**: A logged-in user opens `BinderHomeScreen`.
*   **When**: The user switches between **Colección** and **Mazos** tabs, or taps the **PreGrader** icon (or navigates to `/grader`).
*   **Then**: **Colección** shows Vitrinas, local/online search, and a direct button to Lista de Escaneo; **Mazos** shows a clean *"Próximamente"* roadmap card; and **PreGrader** opens a Pro teaser sheet explaining optical centering without entering an active grading flow.

--------------------------------------------------------------------------------

## Technical Plan (Architecture)

The reorganization keeps existing `BinderRepository`, `PreGraderScreen`, `DecksScreen`, and `BatchScannerSheet` code intact while consolidating all live-camera scanning into **Lista de Escaneo** (`provisionalDeckProvider` + `ProvisionalDeckScreen`), splitting `BinderHomeScreen` into modular tab views, and guarding PreGrader behind a Pro teaser.

### Data Flow

```mermaid
flowchart TD
    A["CardScannerScreen (Magic / Pokemon)"] -->|"onCardAdded"| B["provisionalDeckProvider (Lista de Escaneo)"]
    B -->|"Guest (auth == null)"| C["In-session draft + warning: Sign in to save"]
    C -->|"Sign in via /auth"| D["Redirect to /home (Lista de Escaneo banner returns to /provisional-deck)"]
    B -->|"Logged in: Enviar a Vitrina"| E["Vitrina Picker Modal (filter by collectionCode)"]
    E -->|"Select / Create Vitrina"| F["commitProvisionalScansToBinder (free slots < maxSlots)"]
    F -->|"Remove committed items"| G["BinderDetailScreen / PortfolioValuation"]
    B -->|"Enviar a Mazo"| H["Disabled / Badged: Proximamente"]
    I["BinderHomeScreen"] --> J["Tab 1: Coleccion (Vitrinas + Local/Online Search + Lista de Escaneo CTA)"]
    I --> K["Tab 2: Mazos (Proximamente Roadmap Card)"]
    I -->|"PreGrader Icon / /grader route"| L["PreGrader Pro Teaser Sheet (feature disabled)"]
```

### Architectural Components & Boundaries

1.  **Two-Tab Home Shell & Modular Extraction (`lib/features/binder/presentation/`)**
    *   Extract the Colección tab view (preserving the showcases list and quick-search sub-views) and the Mazos *"Próximamente"* tab into dedicated widget files under `lib/features/binder/presentation/widgets/`, and extract the binder-creation sheet + freemium limit check into a shared `create_binder_sheet.dart` helper so both `BinderHomeScreen` and `ProvisionalDeckScreen` can invoke it.
    *   Add a two-tab top switcher (**Colección** | **Mazos** with a *"Próximamente"* badge) inside the `showcases` bottom tab, preserving the selected top-tab index across bottom-tab switches.
    *   In the quick-search view, re-enable the **En mis vitrinas | Catálogo online** toggle so local binder search (`_SearchMatchesList`) is reachable without network calls.
    *   Rewire `_openQuickScan` in `BinderHomeScreen` to open a compact game-selector sheet (`CollectionRegistry`) and push `CardScannerScreen` feeding `provisionalDeckProvider` ("Lista de Escaneo") instead of auto-creating a hidden Magic deck in `decksProvider`.

2.  **PreGrader Pro Teaser & Route Guard (`lib/core/router/app_router.dart`, `lib/features/grader/`)**
    *   Add a single feature flag (`AppConstants.preGraderEnabled = false`) and a reusable `showPreGraderProTeaserSheet(BuildContext context)` widget explaining optical centering (PSA/BGS) for Aura Pro.
    *   Update `BinderHomeScreen`'s PreGrader `AppBar` action (with a visible Pro/Lock badge) and `/grader` in `app_router.dart` so when `preGraderEnabled == false`, tapping PreGrader opens the Pro teaser sheet and deep-linking `/grader` redirects to `/home` instead of entering `PreGraderScreen`.

3.  **Unified Lista de Escaneo (`lib/features/catalog/providers/provisional_deck_provider.dart`, `provisional_deck_screen.dart`)**
    *   Extend `DeckCardEntry` with nullable `collectionCode` and `externalId` fields (backward-compatible with `fromJson` defaulting to parent `game_type` and slugged name) so Magic and Pokémon cards coexist accurately in the same list.
    *   Remove `_commitProvisionalDeck()` / `commitProvisionalDeckIfNeeded` from both `AuthScreen._runAuthAction` and `AuthScreen._openEmailDialog`, and delete the unused `commitProvisionalDeckIfNeeded` function so signing in preserves scanned items inside **Lista de Escaneo** without auto-sending them to `decksProvider`.
    *   Have `ProvisionalDeckController.build()` listen to `authStateProvider` so signing out automatically clears `provisionalDeckProvider` (`auradeck_provisional_deck_v1`) and `scanHistoryProvider` without introducing an `auth -> catalog` dependency.
    *   In `ProvisionalDeckScreen` (localized as **Lista de Escaneo**):
        *   Show the "will be lost without login" warning banner **only** when `authStateProvider == null`.
        *   Remove the deck-title input field from the staging screen.
        *   Add an explicit **"Enviar a Vitrina"** button (opening a Vitrina picker modal filtered/grouped by `collectionCode` with a shared *"Crear nueva vitrina"* flow) and keep **"Enviar a Mazo"** visible as a disabled button badged *"Próximamente"*.
    *   Place free-slot calculation (`0..binder.maxSlots - 1`) in a shared `binder_slot_helper.dart` (`computeFreeSlots`), update `commitProvisionalScansToBinder` to derive `sourceType` per entry while preserving `ItemModel.collectionCode = binder.collectionCode` (for `'other_card'`, i.e., mixed/custom physical collectibles binders), show a localized `SnackBar` with remaining slots on `BinderCapacityException`, and remove only the committed items from `provisionalDeckProvider`.
    *   In `_ShowcasesListView`, replace the auto-commit `importPendingScansButton` (`matching.first`) with a banner that opens `/provisional-deck` (Lista de Escaneo) so the user always chooses the destination Vitrina.

## Non-Functional Requirements

*   **Non-Breaking Compatibility:** `DeckCardEntry.fromJson` must parse legacy `'auradeck_provisional_deck_v1'` entries lacking `collectionCode`/`externalId`, and existing `PreGraderScreen`, `DecksScreen`, `GoldfishEngine`, and `BatchScannerSheet` code remains compiling and tested.
*   **Localization:** All new strings ("Colección", "Mazos", "Próximamente", "Lista de Escaneo", "Enviar a Vitrina", "Enviar a Mazo", "En mis vitrinas", "Catálogo online", PreGrader Pro teaser copy) are defined in `app_en.arb`, `app_es.arb`, `app_ja.arb`, and `app_pt.arb` and consumed via `AppLocalizations.of(context)`.

## Risks & Mitigations

*   **Mixed-Game Batch Sent to Single-Game Vitrina:** A user may scan both Magic and Pokémon cards into Lista de Escaneo. *Mitigation:* Group or filter entries by `collectionCode` inside **"Enviar a Vitrina"**, committing only entries matching the chosen Vitrina and leaving unmatched-game entries in Lista de Escaneo.
*   **Binder Capacity Overflow During Import:** A target Vitrina may have fewer free slots than the scanned batch. *Mitigation:* Check `binder.maxSlots - existingItems.length` before calling `insertItemsBatch` and show a clear capacity error (`BinderCapacityException`) without clearing uncommitted cards.
*   **Account Leakage on Shared Devices:** `SharedPreferences` persists `auradeck_provisional_deck_v1` across `/auth` OAuth transitions. *Mitigation:* `ProvisionalDeckController.build()` listens to `authStateProvider` and clears both `provisionalDeckProvider` and `scanHistoryProvider` when the user signs out (`prev != null && next == null`).

--------------------------------------------------------------------------------

## Alternatives Considered

### Alternative A: Keep "Enviar a Mazo" Active While "Mazos" Tab Is "Próximamente"
*   **Pros**: Allows immediate writes to `decksProvider` from Lista de Escaneo without gating the button.
*   **Cons**: Users would send scanned cards into a destination they cannot view, edit, or delete while the **Mazos** tab is locked as *"Próximamente"*.
*   **Reason for Rejection**: Keeping "Enviar a Mazo" disabled with a *"Próximamente"* badge until the Mazos stage prevents dead-end transfers.

### Alternative B: Store Guest Lista de Escaneo Strictly In-Memory
*   **Pros**: Guarantees automatic loss on process termination without explicit logout cleanup.
*   **Cons**: If the OS kills the app during `/provisional-deck -> /auth` (Google/Apple OAuth redirect), the guest's scanned cards would be wiped mid-signup.
*   **Reason for Rejection**: Retaining `SharedPreferences` as a local draft buffer while clearing on logout (`authStateProvider` transition to `null`) protects in-progress signups without leaking data across accounts.

### Alternative C: Create a Brand-New `ScanListProvider` Separate from `ProvisionalDeckController`
*   **Pros**: Clean-slate naming without touching `DeckCardEntry`.
*   **Cons**: Introduces a parallel staging store alongside `provisionalDeckProvider` and breaks existing `/provisional-deck` routes and tests.
*   **Reason for Rejection**: Repurposing `ProvisionalDeckController` and `ProvisionalDeckScreen` preserves existing route contracts and tests while eliminating duplicated staging state.

### Alternative D: Delete `BatchScannerSheet` Inside `CatalogScreen`
*   **Pros**: Removes a secondary batch-scan modal.
*   **Cons**: `BatchScannerSheet` is already scoped to an open binder pocket in `CatalogScreen` and works without interfering with the main Lista de Escaneo or top tabs.
*   **Reason for Rejection**: Preserving working binder-pocket code avoids unnecessary regression risk in Stage 1.

--------------------------------------------------------------------------------

## Detailed Implementation Plan

The implementation is partitioned into 3 incremental, buildable phases (`flutter analyze` + `flutter test` after each phase).

### Phase 1: Models, Staging State, Auth Cleanup & Route Guard

#### 1. `lib/core/constants/app_constants.dart` (Modify)
*   **Type / Scope**: Global Feature Constants
*   **Changes & Rationale**:
    *   Add `static const bool preGraderEnabled = false;` as the single source of truth for gating PreGrader as a disabled Pro teaser in Stage 1.

#### 2. `lib/core/models/deck_model.dart` (Modify)
*   **Type / Scope**: Card Entry DTO
*   **Changes & Rationale**:
    *   Add optional `final String? collectionCode;` and `final String? externalId;` to `DeckCardEntry` (included in `copyWith`, `toJson`, and `fromJson` with null-safe fallback so legacy `'auradeck_provisional_deck_v1'` JSON remains valid).

#### 3. `lib/features/catalog/providers/provisional_deck_provider.dart` (Modify)
*   **Type / Scope**: Lista de Escaneo State & Binder Commit
*   **Changes & Rationale**:
    *   In `ProvisionalDeckController.build()`, attach `ref.listen(authStateProvider, (prev, next) { if (prev != null && next == null) { clear(); ref.read(scanHistoryProvider.notifier).clear(); } })` so logout cleanup is automatic and `auth` remains decoupled from `catalog`.
    *   Update `ProvisionalDeckController.addScannedCard(CatalogResult card, {bool isFoil = false})` to record `collectionCode: card.collectionCode` and `externalId: card.externalId` per `DeckCardEntry`, distinguishing entries by composite key `(name.toLowerCase(), isFoil, collectionCode)` (and merging quantities on `toggleFoil` if an entry with the target foil state already exists).
    *   Add `void removeEntries(Set<String> entryKeys)` keyed by `(name.toLowerCase(), isFoil, collectionCode)` so committing a single game's cards to a Vitrina leaves other-game cards in Lista de Escaneo.
    *   Update `commitProvisionalScansToBinder({required WidgetRef ref, required BinderModel binder})`:
        *   Filter entries matching `binder.collectionCode` (all entries if `binder.collectionCode == 'other_card'`, i.e., a mixed/custom physical collectibles binder).
        *   Derive `sourceType` per `entry.collectionCode` (`pokemon` -> `api_tcgdex`, `yugioh` -> `api_ygoprodeck`, else `api_scryfall`) while keeping `ItemModel.collectionCode = binder.collectionCode`.
        *   Fetch existing items via `repo.getItems(binder.id)`, call `computeFreeSlots(existingItems, binder.maxSlots)` (from `lib/features/binder/domain/binder_slot_helper.dart`), throw `BinderCapacityException` if `freeSlots.length < expandedItems.length`, call `repo.insertItemsBatch`, invalidate `binderItemsProvider(binder.id)`, `bindersProvider`, and `portfolioValuationProvider`, and remove only the committed entries via `removeEntries`.
    *   Delete `commitProvisionalDeckIfNeeded` completely (no longer needed once auto-commit on login is removed).

#### 4. `lib/features/auth/presentation/auth_screen.dart` (Modify)
*   **Type / Scope**: Auth Flow Cleanup
*   **Changes & Rationale**:
    *   Remove `_commitProvisionalDeck()` from **both** `AuthScreen._runAuthAction` and `AuthScreen._openEmailDialog` so signing in via Google, Apple, or Email keeps scanned cards inside Lista de Escaneo instead of auto-creating a deck. (`AuthController.signOut` in `auth_providers.dart` needs no `catalog` dependency thanks to the `authStateProvider` listener in `ProvisionalDeckController`).

#### 5. `lib/core/router/app_router.dart` (Modify)
*   **Type / Scope**: Router Guard
*   **Changes & Rationale**:
    *   In `redirect`, when `location == '/grader'` and `!AppConstants.preGraderEnabled`, redirect to `'/home'` so deep links cannot bypass the disabled PreGrader Pro teaser.

---

### Phase 2: Two-Tab Home, Modular Views, PreGrader Teaser & Lista de Escaneo UI

#### 6. `lib/features/binder/domain/binder_slot_helper.dart` (Create)
*   **Type / Scope**: Shared Free-Slot Allocation Helper
*   **Changes & Rationale**:
    *   Provide `List<int> computeFreeSlots(List<ItemModel> existingItems, int maxSlots)` returning available `positionIndex` values in `0..maxSlots - 1` not occupied by `existingItems`.

#### 7. `lib/features/grader/presentation/pre_grader_teaser_sheet.dart` (Create)
*   **Type / Scope**: Reusable Pro Teaser Sheet
*   **Changes & Rationale**:
    *   Provide `Future<void> showPreGraderProTeaserSheet(BuildContext context)` presenting an engaging explanation of optical centering (PSA 10 / BGS Black Label, border calibration, and shareable grade cards) as an upcoming Aura Pro feature, with a single dismiss/close action.

#### 8. `lib/features/binder/presentation/widgets/decks_coming_soon_tab.dart` (Create)
*   **Type / Scope**: Mazos ("Próximamente") Tab View
*   **Changes & Rationale**:
    *   Lightweight stateless tab widget explaining the upcoming Mazos features (deck lists, physical pull lists from Vitrinas, and solo Goldfish playtesting) with a *"Próximamente"* badge and zero coupling to `DecksController` or `GoldfishEngine`.

#### 9. `lib/features/binder/presentation/widgets/create_binder_sheet.dart` (Create)
*   **Type / Scope**: Shared Binder Creation Sheet & Freemium Limit Flow
*   **Changes & Rationale**:
    *   Extract `_CreateBinderSheet` and `_showFreemiumLimit` from `binder_home_screen.dart` into `Future<bool> showCreateBinderFlow(BuildContext context, WidgetRef ref)` so both `BinderHomeScreen` and `ProvisionalDeckScreen` can create a Vitrina without duplicating freemium checks.

#### 10. `lib/features/binder/presentation/widgets/collection_tab_view.dart` (Create)
*   **Type / Scope**: Extracted Colección Tab, Showcases List & Quick Search Views
*   **Changes & Rationale**:
    *   Extract `_CollectionTabView`, `_ShowcasesListView`, and `_CollectionQuickSearchView` from `binder_home_screen.dart` (keeping each file under `GEMINI.md` §6's 150–200 line limit; split `collection_quick_search_view.dart` if needed).
    *   Replace `importPendingScansButton` auto-commit (`matching.first`) in `ShowcasesListView` with a compact banner opening `/provisional-deck`.
    *   In `CollectionQuickSearchView`, replace hardcoded `final bool _onlineMode = true;` with mutable state and a `SegmentedButton<bool>` toggling between **En mis vitrinas** (`_SearchMatchesList`) and **Catálogo online** (`_OnlineSearchResultsList`).

#### 11. `lib/features/binder/presentation/binder_home_screen.dart` (Modify)
*   **Type / Scope**: Two-Tab Shell & Scanner Rewire
*   **Changes & Rationale**:
    *   Add top tab switcher (**Colección** | **Mazos** *"Próximamente"*) inside the `showcases` bottom tab, storing `_topTabIndex` in `_BinderHomeScreenState` so switching bottom tabs preserves the selected top tab.
    *   Update the PreGrader `AppBar` `IconButton` to display a visible Pro/Lock badge and call `showPreGraderProTeaserSheet(context)` when `!AppConstants.preGraderEnabled`.
    *   Rewire `_openQuickScan` to open a compact game-selector bottom sheet (Magic / Pokémon / Yu-Gi-Oh via `CollectionRegistry`), push `CardScannerScreen` with the chosen `spec.catalogProvider` and `spec.label`, and feed `provisionalDeckProvider.notifier.addScannedCard(card)` instead of auto-creating a hidden deck in `decksProvider`. Add a direct button in `_ScannerHubView` to open `/provisional-deck` (**Lista de Escaneo**).

#### 12. `lib/features/catalog/presentation/provisional_deck_screen.dart` (Modify)
*   **Type / Scope**: Lista de Escaneo Screen & Vitrina Picker
*   **Changes & Rationale**:
    *   Update titles and labels to **Lista de Escaneo** (`AppLocalizations`).
    *   Show the "lost without login" warning banner **only** when `authStateProvider == null`.
    *   Remove the deck-name `TextField` (`_titleController`) from the staging list.
    *   Replace the single bottom save button with two explicit destination actions when logged in (or a single "Sign in to save" CTA when guest):
        *   **Enviar a Vitrina:** Opens a Vitrina picker modal filtering compatible binders by `collectionCode` (with a *"Crear nueva vitrina"* option calling `showCreateBinderFlow(context, ref)`), invokes `commitProvisionalScansToBinder`, and on `BinderCapacityException` displays a localized `SnackBar` showing remaining free slots while keeping uncommitted entries in Lista de Escaneo.
        *   **Enviar a Mazo:** Visible but disabled (`onPressed: null`) with a *"Próximamente"* badge until the Mazos stage.

---

### Phase 3: Localization, Tests & EGM Contract Documentation

#### 13. `lib/l10n/app_en.arb`, `lib/l10n/app_es.arb`, `lib/l10n/app_ja.arb`, `lib/l10n/app_pt.arb` & `lib/l10n/generated/` (Modify)
*   **Type / Scope**: Localization Catalogs (`flutter gen-l10n`)
*   **Changes & Rationale**:
    *   Reuse existing `l10n` keys where present (`comingSoonBadge`, etc.) and add localized strings for: `tabCollection`, `tabDecks`, `scanListTitle`, `sendToBinderButton`, `sendToDeckButton`, `selectTargetBinderTitle`, `noCompatibleBinderHint`, `binderCapacityError`, `searchInBindersLabel`, `searchOnlineCatalogLabel`, `preGraderProTeaserTitle`, `preGraderProTeaserBody`, `decksComingSoonTitle`, and `decksComingSoonBody`. Regenerate `lib/l10n/generated/`.

#### 14. `test/features/catalog/provisional_deck_test.dart`, `test/widget_test.dart`, `test/vault_upgrades_test.dart` (Modify)
*   **Type / Scope**: Unit & Widget Tests
*   **Changes & Rationale**:
    *   Update `provisional_deck_test.dart` (replacing `commitProvisionalDeckIfNeeded` coverage with `commitProvisionalScansToBinder`), adding tests for mixed Magic/Pokémon entries, `computeFreeSlots`, `BinderCapacityException`, and clearing on `authStateProvider` logout.
    *   Add widget/router tests verifying the **Colección | Mazos (Próximamente)** top tabs, **PreGrader Pro Teaser** sheet, `/grader` -> `/home` redirect when `!AppConstants.preGraderEnabled`, **Lista de Escaneo** guest-only warning + Vitrina picker, and **En mis vitrinas** local search toggle.

#### 15. EGM (Elephant-Goldfish Method) Contract `README.md` Updates (Modify)
*   **Type / Scope**: EGM Documentation Contracts
*   **Changes & Rationale**:
    *   Update `lib/core/constants/README.md`, `lib/core/models/README.md`, `lib/core/router/README.md`, `lib/features/auth/presentation/README.md`, `lib/features/binder/domain/README.md`, `lib/features/binder/presentation/README.md`, `lib/features/binder/presentation/widgets/README.md`, `lib/features/catalog/providers/README.md`, `lib/features/catalog/presentation/README.md`, and `lib/features/grader/presentation/README.md`.
