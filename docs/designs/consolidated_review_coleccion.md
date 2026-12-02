# Consolidated EGM Review: `coleccion-lista-escaneo.md`

- **Target Document:** [`docs/designs/coleccion-lista-escaneo.md`](file:///i:/PROYECTOAURA/docs/designs/coleccion-lista-escaneo.md)
- **Review Mode:** `egm-review` (Uninterrupted Full Flow — Stages 5, 6, 7, 8, and 9)
- **Overall Verdict:** **Needs Revision** — 3 Blockers, 7 Majors, 5 Nits identified before implementation.

---

## 🔴 Blockers (Must Fix Before Implementation)

### [B1] Missing Extraction Target Files for `BinderHomeScreen` (1,453 lines)
- **Sources:** Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`)
- **Location:** Goals (L22), Technical Plan §1 (L75), Phase 2 §7–8 (L178–190)
- **Issue:** Goals and Technical Plan §1 explicitly require extracting `_CollectionTabView` (preserving `_ShowcasesListView` and `_CollectionQuickSearchView`) and `_DecksComingSoonTab` into `lib/features/binder/presentation/widgets/` (supporting `GEMINI.md` §6's 150–200 line limit). However, Phase 2 only lists `decks_coming_soon_tab.dart` and edits `binder_home_screen.dart` in-place, omitting the extraction target file(s) for `_CollectionTabView` and its sub-views.
- **Required Fix:** List the exact new widget file(s) in Phase 2 (e.g., `lib/features/binder/presentation/widgets/collection_tab_view.dart` or individual sub-view files) and specify their public interfaces.

### [B2] Undefined Mechanism for `"Crear nueva vitrina"` Inside `ProvisionalDeckScreen`
- **Sources:** Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
- **Location:** Technical Plan §1 & §3 (L78, L91), Phase 2 §9 (L199), `binder_home_screen.dart#L500`
- **Issue:** `_CreateBinderSheet` and `_showFreemiumLimit` are private inside `binder_home_screen.dart`, so `ProvisionalDeckScreen` cannot invoke `"Crear nueva vitrina"` directly.
- **Required Fix:** Either extract `_CreateBinderSheet` / freemium limit check into a shared widget/helper under `lib/features/binder/presentation/widgets/`, or explicitly specify navigating back to `/home` to trigger binder creation.

### [B3] Guest `/auth` Redirect Mismatch & Missed `AuthScreen._openEmailDialog` Auto-Commit
- **Sources:** Stage 7 (`egm-design`), Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
- **Location:** Data Flow (L61–62), Phase 1 §4 (L158–162), `app_router.dart#L52-L54`, `auth_screen.dart#L142, L173`
- **Issue:**
  1. The Data Flow states `Guest -> Sign in via /auth -> Stay in Lista de Escaneo`, whereas `app_router.dart#L52-L54` unconditionally redirects authenticated users from `/auth` to `/home`.
  2. Phase 1 §4 removes `commitProvisionalDeckIfNeeded` from `AuthScreen._runAuthAction` (L142) but misses `AuthScreen._openEmailDialog` (L173), which also calls `_commitProvisionalDeck()`. Leaving email login wired to auto-commit to `decksProvider` breaks the core design invariant.
- **Required Fix:** Remove `_commitProvisionalDeck()` from **both** `_runAuthAction` and `_openEmailDialog` in `auth_screen.dart`, and either update the Data Flow/CUJ to reflect redirecting to `/home` (where the Lista de Escaneo banner returns the user) or add `?redirect=` handling in `app_router.dart`.

---

## 🟡 Majors (Should Fix Before Implementation)

### [M1] YAGNI Violation: Retaining Dead `commitProvisionalDeckIfNeeded` Function
- **Sources:** Stage 5 (`egm-zoom-out`), Stage 8 (`egm-zoom-out`)
- **Location:** Phase 1 §3 (L156), `provisional_deck_provider.dart#L176-L213`
- **Issue:** Keeping `commitProvisionalDeckIfNeeded` compiling with zero production callers solely for legacy tests violates YAGNI and contradicts removing auto-commit to hidden decks.
- **Required Fix:** Delete `commitProvisionalDeckIfNeeded` and update the affected test to exercise `commitProvisionalScansToBinder` instead.

### [M2] Reverse Dependency (`auth -> catalog`) for Logout Cleanup
- **Sources:** Stage 5 (`egm-zoom-out`, `egm-inventive-catalyst`), Stage 8 (`egm-zoom-out`)
- **Location:** Technical Plan §3 (L87), Risks & Mitigations (L104), Phase 1 §4 (L162)
- **Issue:** Clearing `provisionalDeckProvider` from `AuthController.signOut` couples `features/auth` to `features/catalog`.
- **Required Fix:** Have `ProvisionalDeckController.build()` listen to `authStateProvider` (`ref.listen(authStateProvider, (prev, next) { if (prev != null && next == null) clear(); })`), keeping `auth` decoupled and covering all sign-out paths automatically.

### [M3] `commitProvisionalScansToBinder` Signature Drift, `sourceType` vs. `'other_card'`, and Slot-Allocation Placement
- **Sources:** Stage 5 (`egm-zoom-out`, `egm-inventive-catalyst`), Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
- **Location:** Technical Plan §3 (L92), Phase 1 §3 (L152–155), `provisional_deck_provider.dart#L215-L250`
- **Issue:**
  1. Phase 1 §3 changes the parameter from `BinderModel binder` to `String binderId` without specifying caller updates or binder lookup.
  2. `sourceType` must be derived per `entry.collectionCode` (instead of `provisional.gameType`), while keeping `ItemModel.collectionCode = binder.collectionCode` for `'other_card'` binders.
  3. Free-slot allocation (`0..binder.maxSlots - 1`) belongs in a shared binder helper/repository method rather than ad-hoc loop logic in `catalog`.
  4. `toggleFoil` duplicate-key merge and `removeEntries` exact signature need explicit specification.
  5. `BinderCapacityException` UI handling is described vaguely as `"cleanly"` instead of specifying whether the picker shows `remainingSlots`, offers partial commit, or displays a concrete error snackbar/dialog.
- **Required Fix:** Lock down the exact signature, `sourceType` mapping, shared slot-allocation helper, and concrete `BinderCapacityException` UX.

### [M4] `_openQuickScan` Missing `CatalogProvider` and `collectionLabel` Parameters
- **Sources:** Stage 5 (`egm-inventive-catalyst`), Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
- **Location:** Phase 2 §8 (L188), `binder_home_screen.dart#L98-L209`
- **Issue:** After removing hidden deck creation from `_openQuickScan`, Phase 2 does not specify what `provider` (`CatalogProvider`) and `collectionLabel` are passed to `CardScannerScreen`.
- **Required Fix:** Specify how the game selection is supplied (e.g., via `_ScannerHubView` or a game selector sheet).

### [M5] Open Questions Contradiction & Remaining `"or"` Branches
- **Sources:** Stage 7 (`egm-design`, `egm-style`), Stage 8 (`egm-zoom-out`)
- **Location:** Open Questions (L36), Phase 1 §3–4 (L152, L155, L162)
- **Issue:** Line 36 claims all decisions are resolved, yet Phase 1 still contains `"or"` alternatives (`removeEntries` vs. `collectionCode`, `signOut` hook location, `reject or cap cleanly` on `BinderCapacityException`).
- **Required Fix:** Resolve every `"or"` branch to one concrete decision and replace `"cleanly"` with observable behavior.

### [M6] Undefined Domain & Project Terms for Unfamiliar Readers
- **Sources:** Stage 6 (`egm-comprehension`)
- **Location:** Throughout `coleccion-lista-escaneo.md`
- **Issue:** Terms such as `'other_card'`, `EGM`, `Stage 1`, and `Stage 2` appear without inline definitions.
- **Required Fix:** Add brief inline definitions on first mention.

### [M7] Altitude Mixing Between Architecture and Implementation Details
- **Sources:** Stage 5 (`egm-zoom-out`), Stage 7 (`egm-style`), Stage 8 (`egm-zoom-out`)
- **Location:** Technical Plan §1 & §3
- **Issue:** Private UI state identifiers (`_titleController`, `_topTabIndex`) leak into Architecture/Technical Plan sections.
- **Required Fix:** Keep Architecture sections at the component/responsibility level and reserve private field names for the Detailed Implementation Plan.

---

## 🟢 Nits (Optional Polish)

- **[N1]** Clarify whether `"Enviar a Mazo (Próximamente)"` is a disabled button with a badge/tooltip or an interactive button showing an explanatory snackbar/sheet.
- **[N2]** Document `scanHistoryProvider` partial clear behavior (single-item removal vs. full logout clear).
- **[N3]** Reuse existing `l10n` keys where available instead of introducing duplicates.
- **[N4]** Add a router test case verifying `/grader` redirect/gating behavior.
- **[N5]** Briefly explain `PreGrader` (optical centering) and `maxSlots` on first mention, and why `_SearchMatchesList` is being re-enabled.

---

## Traceability Matrix

| ID | Severity | Raised By | Design Doc Section |
|---|---|---|---|
| B1 | 🔴 Blocker | Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`) | Goals (L22), Tech Plan §1 (L75), Phase 2 §7–8 |
| B2 | 🔴 Blocker | Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`) | Tech Plan §1 & §3, Phase 2 §9 |
| B3 | 🔴 Blocker | Stage 7 (`egm-design`), Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`) | Data Flow (L61–62), Phase 1 §4 |
| M1 | 🟡 Major | Stage 5 (`egm-zoom-out`), Stage 8 (`egm-zoom-out`) | Phase 1 §3 (L156) |
| M2 | 🟡 Major | Stage 5 (`egm-zoom-out`, `egm-inventive-catalyst`), Stage 8 (`egm-zoom-out`) | Tech Plan §3 (L87), Risks (L104), Phase 1 §4 |
| M3 | 🟡 Major | Stage 5, Stage 8, Stage 9 | Tech Plan §3 (L92), Phase 1 §3 (L152–155) |
| M4 | 🟡 Major | Stage 5 (`egm-inventive-catalyst`), Stage 8, Stage 9 | Phase 2 §8 (L188) |
| M5 | 🟡 Major | Stage 7 (`egm-design`, `egm-style`), Stage 8 (`egm-zoom-out`) | Open Questions (L36), Phase 1 §3–4 |
| M6 | 🟡 Major | Stage 6 (`egm-comprehension`) | Terminology throughout |
| M7 | 🟡 Major | Stage 5, Stage 7 (`egm-style`), Stage 8 | Tech Plan §1 & §3 |
| N1–N5 | 🟢 Nit | Stages 5, 6, 7, 9 | UI copy, l10n, router tests |
