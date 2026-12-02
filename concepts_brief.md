# Colección, Lista de Escaneo y PreGrader Pro Teaser

* **Author:** Capablank79
* **Date:** 2026-12-01

## Overview

AuraDeck needs a clean separation between **Colección (Vitrinas)** and **Mazos**, with a unified **Lista de Escaneo** (scan staging list) fed by the Magic & Pokémon scanner. Logged-in users see two top tabs in the main screen (**Colección** | **Mazos**, with **Mazos** marked *"Próximamente"* until the next stage), **PreGrader** becomes a disabled Pro feature with an engaging teaser, and scanned cards stay in **Lista de Escaneo** (lost if the user does not sign in) until the user explicitly sends them to a **Vitrina** or **Mazo**.

## Analysis

### Code Audit: What Is Extra, Broken, or Overlapping Today

1. **Scanner bypasses "Lista de Escaneo" and auto-writes to hidden Decks:**
   - `BinderHomeScreen._openQuickScan` auto-creates a `'magic'` deck in `decksProvider` and writes scanned cards directly there, bypassing `ProvisionalDeckScreen` and `BinderModel`.
   - `AuthScreen._runAuthAction` calls `commitProvisionalDeckIfNeeded` on login, auto-committing `provisionalDeckProvider` to `decksProvider` without clearing `provisionalDeckProvider`.
   - Once logged in, there is no navigation button from `_ScannerHubView` to `ProvisionalDeckScreen` (`/provisional-deck`).
2. **`commitProvisionalScansToBinder` has slot-collision and mixed-game bugs:**
   - `commitProvisionalScansToBinder` hardcodes `positionIndex: 0` for every item in the batch and never checks `binder.maxSlots`.
   - `ProvisionalDeckState` stores one `gameType` for the entire list while `ProvisionalDeckScreen` lets the user toggle between Magic and Pokémon at any time—corrupting mixed scans with the last-selected `sourceType`. `DeckCardEntry` also lacks `externalId` and `collectionCode`.
   - `importPendingScansButton` in `_ShowcasesListView` blindly commits to `matching.first` instead of letting the user pick a Vitrina.
3. **Duplicated staging flows and dead code in `BinderHomeScreen` (1,453 lines):**
   - `batch_scanner_sheet.dart` duplicates `ProvisionalDeckScreen` with a separate local queue.
   - `_CollectionQuickSearchView` hardcodes `final bool _onlineMode = true;`, leaving `_SearchMatchesList` (local binder search) unreachable dead code.
   - `ProvisionalDeckScreen` shows the "will be lost without login" warning even when `authStateProvider != null`, and `SharedPreferences` (`auradeck_provisional_deck_v1`) is never cleared on logout.
4. **Unguarded `/grader` route & inconsistent `isPro` checks:**
   - Disabling only the `AppBar` icon in `BinderHomeScreen` leaves `/grader` reachable via `go_router`.
   - `aura_ai_strategy_tab.dart` reads `authStateProvider?.isPro`, while `BinderHomeScreen` and `PreGraderScreen` read `activeProfileProvider` (`profile.isPro`).

### Inventive Resolutions & Trade-Offs

- **Single Neutral Staging List ("Lista de Escaneo"):** Repurpose `ProvisionalDeckScreen` + `ProvisionalDeckController` as the sole **Lista de Escaneo** (removing auto-commit on login and rewiring `_openQuickScan` to feed it). Store `collectionCode` and `externalId` per entry so Magic and Pokémon cards can coexist in the same list without corruption. *Trade-off:* Requires a backward-compatible `fromJson` fallback for existing `auradeck_provisional_deck_v1` entries.
- **Explicit Destination Dispatch with Safe Slot Allocation:** From Lista de Escaneo, **"Enviar a Vitrina"** opens a Vitrina picker (grouped/filtered by `collectionCode`, with "Crear vitrina" fallback) and allocates free `positionIndex` slots up to `binder.maxSlots`, removing only committed items from the list. **"Enviar a Mazo"** is badged *"Próximamente"* (disabled) while the **Mazos** top tab is *"Próximamente"*, preventing dead-end writes into an unviewable tab.
- **Session-Scoped Guest Lifecycle:** Keep `SharedPreferences` draft survival across `/provisional-deck -> /auth` OAuth redirects, show the "lost without login" warning **only** when `authStateProvider == null`, and clear `auradeck_provisional_deck_v1` on explicit logout so accounts never leak scan lists.
- **Declarative PreGrader Pro Teaser & Thin Shell:** Gate `/grader` and its `AppBar` button behind a single feature flag + Pro teaser sheet explaining optical centering (PSA/BGS) for Aura Pro. Extract `BinderHomeScreen`'s top tabs (`_CollectionTabView`, `_DecksComingSoonTab`) into separate widget files to respect `GEMINI.md`'s 150–200 line limit.

## Goals vs. Non-Goals

* **In-Scope Goals:**
  * Two top tabs in `BinderHomeScreen`: **Colección** (Vitrinas) and **Mazos** (*"Próximamente"*).
  * **PreGrader** disabled for Stage 1 behind a dedicated **Pro Teaser** sheet/guard (preserving `PreGraderScreen` code untouched for later).
  * Unified **Lista de Escaneo** (repurposing `ProvisionalDeckScreen` & `provisionalDeckProvider`) fed by the scanner both with and without login, with no auto-commit on login, per-entry `collectionCode`/`externalId`, explicit **Vitrina picker** + free-slot allocation, and logout cleanup.
  * Re-enable local binder search (`_SearchMatchesList`) in Colección and keep `BinderHomeScreen` modular.
  * All new labels localized in `app_es.arb`, `app_en.arb`, `app_ja.arb`, `app_pt.arb`.

* **Out-of-Scope Non-Goals:**
  * Implementing the full **Mazos** tab, deck builder, or `DeckPlaytesterScreen` enhancements (deferred to the next stage after Colección).
  * Deleting `DecksScreen`, `GoldfishEngine`, `PreGraderScreen`, or `AuraAiStrategyTab` underlying code (keep working code intact).
  * Supabase / Cloudflare R2 backend integration (deferred to Stage 2).

## Alternatives Weighed

1. **Keep "Enviar a Mazo" active while "Mazos" tab is "Próximamente":** *Rejected* because users would send cards to a destination they cannot view, edit, or delete in the UI.
2. **Keep `ProvisionalDeckScreen` strictly in-memory when logged out:** *Rejected* because OS process kill during `/auth` (Google/Apple login) would wipe the guest's scanned cards mid-signup; instead, keep `SharedPreferences` as a local draft buffer and clear on logout.
3. **Create a brand-new `ScanListProvider` alongside `ProvisionalDeckController`:** *Rejected* to avoid maintaining two parallel staging stores; repurposing `ProvisionalDeckController` preserves existing route `/provisional-deck` and tests.

## Key Decisions & Staging for Next Steps

1. **"Enviar a Mazo" State:** Keep "Enviar a Mazo" visible in **Lista de Escaneo** (`ProvisionalDeckScreen`) badged **"Próximamente"** (disabled) while the **Mazos** top tab in `BinderHomeScreen` is *"Próximamente"*.
2. **Unified Scanner -> Lista de Escaneo -> Vitrina Picker:** Rewire `_openQuickScan` to feed `provisionalDeckProvider` ("Lista de Escaneo") instead of auto-creating hidden decks; remove `commitProvisionalDeckIfNeeded` auto-commit from `AuthScreen`; add per-entry `collectionCode`/`externalId` on `DeckCardEntry` (backward-compatible `fromJson`); replace `matching.first` auto-import with an explicit **Vitrina picker** + free-slot allocation (`positionIndex` < `binder.maxSlots`); clear `auradeck_provisional_deck_v1` on logout and show the "lost without login" banner only when unauthenticated.
3. **Local Search & Non-Breaking Scope:** Re-enable the **En mis vitrinas | Catálogo online** toggle in `_CollectionQuickSearchView` (`_SearchMatchesList`), and keep `batch_scanner_sheet.dart` intact inside `CatalogScreen`.
4. **PreGrader Pro Teaser:** Gate `/grader` and the `BinderHomeScreen` `AppBar` icon behind a Pro/Coming-Soon teaser sheet explaining optical centering (PSA/BGS) for Aura Pro, keeping `PreGraderScreen` code intact.
