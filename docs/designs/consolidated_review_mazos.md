# Consolidated EGM Review: `mazos-constructor-guiado.md`

* **Target Document:** [`docs/designs/mazos-constructor-guiado.md`](file:///i:/PROYECTOAURA/docs/designs/mazos-constructor-guiado.md)
* **Review Mode:** `egm-review` (Uninterrupted Full Flow — Stages 5, 6, 7, 8, and 9)
* **Overall Verdict:** **Needs Revision** — 5 Blockers, 4 Majors, 3 Nits identified before implementation.

---

## 🔴 Blockers (Must Fix Before Implementation)

### [B1] Multi-Format Semantics Mismatch & Missing `DeckBlueprintRegistry` / `DeckHealthAnalyzer` Contracts
* **Sources:** Stage 5 (`egm-zoom-out`, `egm-inventive-catalyst`), Stage 6 (`egm-comprehension`), Stage 7 (`egm-style`), Stage 8 (`egm-zoom-out`), Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Overview, Goals (L23), Open Questions (L38), Technical Plan §2 (L83–84), Phase 1 §3–4 (L140–148)
* **Issue:**
  1. The spec commits to 4 TCGs (`commander100`, `classic60`, `pokemon60`, `yugioh40`) while hardcoding MTG-only roles (`'land'`, `'ramp'`, `'sideboard'`) and a `0..6+` mana curve, yet claims `Open Questions: None`.
  2. `DeckBlueprint.canAddCard` (L102) conflicts with `DeckBlueprintRegistry` (L83, L143); exact role quotas for all 4 formats, legacy `format: 'Commander (EDH)'` mapping, and `DeckHealthAnalyzer.analyze(...)` exact signature are missing.
* **Required Fix:** Parameterize format descriptors (`DeckFormatProfile`: `usesManaCurve`, `resourceRoleLabel`, `auxiliaryZoneLabel` for Sideboard vs. Extra Deck, `copyLimit`, `mainTarget`, `auxTarget`), document exact role quotas + `canAddCard` rules for all 4 formats (including legacy `'Commander (EDH)'` -> `commander100`), and unify `DeckBlueprintRegistry` + `DeckHealthAnalyzer.analyze(...)` signatures.

### [B2] Contradictory & Over-Engineered `GoldfishEngine` Mana/Tap Rules
* **Sources:** Stage 5 (`egm-zoom-out`), Stage 6, Stage 7 (`egm-design`, `egm-style`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Technical Plan §2 (L85), Phase 1 §5 (L150–153)
* **Issue:**
  1. `freePlay` (L85) contradicts `spendMana == true` (L153).
  2. `toggleTapBattlefieldCard(int index)` omits the required `GoldfishState current` first argument; `GoldfishState` lacks default values (`tappedBattlefieldIndices = const {}`, `availableMana = 0`) for backward compatibility.
  3. Strict cost-gating fails on imported lands (`cost` defaults to `2`) and untapping after spending mana enables infinite-mana loops.
* **Required Fix:** Simplify to visual tap/untap (`toggleTapBattlefieldCard(GoldfishState current, int index)`) + manual `+1 / -1` mana pool controls in UI (or clamp/track `manaSpentThisTurn`), add `= const {}` / `= 0` defaults on `GoldfishState`, set `cost = 0` on inferred lands/energies, and keep `playToField(GoldfishState current, int handIndex, {bool spendMana = false})` backward-compatible.

### [B3] `DeckPlaytesterScreen` Inline Embedding & State Loss on Tab Switch
* **Sources:** Stage 5 (`egm-zoom-out`, `egm-inventive-catalyst`), Stage 6, Stage 7 (`egm-design`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Data Flow (L64), Technical Plan §3 (L88), Phase 2 §10 (L179–183)
* **Issue:** `DeckPlaytesterScreen` is a 210-line full `Scaffold` + `AppBar` with local widget state. Embedding it inside `DecksTabView`'s `ListView` crashes layout on `360x640` and loses game state on tab switches.
* **Required Fix:** Keep **Jugar** inside `DecksTabView` as a lightweight launch/preview card that pushes `DeckPlaytesterScreen` full-screen (or extract a `Scaffold`-free `DeckPlaytesterView` backed by a Riverpod `NotifierProvider.family` keyed by `deckId`).

### [B4] Mainboard vs. Sideboard Keying Collision & `GoldfishEngine.expandDeck` Leakage
* **Sources:** Stage 7 (`egm-design`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Technical Plan §1–2 (L78–80, L85), Phase 1 §1–2 & §5
* **Issue:**
  1. `MockDeckRepository.addCard` deduplicates by `name` only, merging sideboard copies into mainboard.
  2. `DeckModel.totalCards` mixes mainboard + sideboard/extra deck counts.
  3. `GoldfishEngine.expandDeck` shuffles `isSideboard` and `'commander'` cards into the main library.
* **Required Fix:** Key `MockDeckRepository.addCard` / `updateCardQuantity` by `(name.toLowerCase(), isSideboard)`, add `mainboardCount` / `sideboardCount` getters on `DeckModel`, and filter `!entry.isSideboard && entry.role != 'commander'` in `GoldfishEngine.expandDeck`.

### [B5] Incorrect File Paths & Cross-Section Symbol Drift
* **Sources:** Stage 7 (`egm-style`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Technical Plan §2 (L84), Phase 1 §2 (L134), Phase 1 §4 (L148)
* **Issue:** `lib/features/catalog/data/repositories/mock_deck_repository.dart` does not exist (actual path: `lib/features/catalog/data/mock_deck_repository.dart`, and `catalog_repository.dart` is at `lib/features/catalog/data/catalog_repository.dart`). Also `ownedCardCount` (L84) drifts to `ownedCount` (L148).
* **Required Fix:** Correct repository paths and standardize `ownedCount` across all sections.

---

## 🟡 Majors (Should Fix Before Implementation)

### [M1] YAGNI: Consolidate `Guía` Sub-View & Drop Hardcoded 4-Combo Table
* **Sources:** Stage 5 (`egm-zoom-out`), Stage 6, Stage 7 (`egm-design`), Stage 8, Stage 9 (`egm-implementation-readiness`)
* **Location:** Goals (L28), Technical Plan §2–3 (L84, L91), Phase 2 §9 (L174–177)
* **Issue:** Hardcoding 4 MtG 2-card combos in Dart and adding a 4th top-level `Guía` tab over static text + the existing Pull List sheet adds unnecessary complexity and leaves `is_pro` gating unspecified.
* **Required Fix:** Consolidate **Guía / Pull List + Aura Pro teaser** into **Salud** (or keep a 3-mode switcher **Constructor | Salud | Jugar** + Pull List) using `activeProfileProvider` (`profile.isPro`) without hardcoded combo tables in Dart.

### [M2] Contradictory `Importar Lista` Placement & Incomplete `importLines` Parsing
* **Sources:** Stage 5, Stage 6, Stage 7 (`egm-design`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Goals (L26), Technical Plan §3 (L89), Risks (L103), Phase 1 §2 (L134–138)
* **Issue:** Goals places **Importar Lista** in **Salud** while Phase 2 places it in **Constructor**; `importLines` lacks Moxfield `(SET) 123` stripping, `SIDEBOARD:`/`COMMANDER:` section parsing, `cost = 0` for inferred lands/energies, and `es`/`en`/`ja`/`pt` keyword support.
* **Required Fix:** Place **Importar** in **Constructor** (aligning Goals), update `importLines` in Phase 1 #2 to parse Moxfield headers/suffixes, check owned Vitrina metadata first, and support localized land/energy keywords.

### [M3] Copy-Capped Ownership Math & Role-Tap Catalog Search Specification
* **Sources:** Stage 5 (`egm-inventive-catalyst`), Stage 7 (`egm-design`), Stage 8, Stage 9 (`egm-implementation-readiness`, `egm-codebase-details`)
* **Location:** Technical Plan §2–3 (L84, L89), Phase 1 §4, Phase 2 §7
* **Issue:** `DeckHealthAnalyzer` needs copy-capped ownership (`min(entry.quantity, ownedCopies)`), land exclusion from `manaCurve`, and bucket `6` clamping (`>= 6`). `DeckGuidedBuilderView` needs `DeckFormatKind -> CatalogProvider` mapping, offline staple fallbacks, debouncing, and `CatalogErrorType` handling.
* **Required Fix:** Specify exact `DeckHealthAnalyzer` rules and `CatalogProvider` + `DebouncedSearch` + offline staple fallback behavior.

### [M4] Altitude Control Between Architecture & Detailed Plan
* **Sources:** Stage 5 (`egm-zoom-out`), Stage 7 (`egm-style`), Stage 8
* **Location:** Architectural Components (L77–93) vs. Detailed Implementation Plan (L126–184)
* **Issue:** Field-level signatures are duplicated verbatim in both sections, causing drift.
* **Required Fix:** Keep Architectural Components at the boundary/contract level and reserve exact signatures/fields for Detailed Implementation Plan.

---

## 🟢 Nits (Optional Polish)

* **[N1]** Define project terms inline (`Vitrinas` = binders/vault, `Insignia`, `Clash-style`, `DeckInventoryMatch`, `AuraAiStrategyTab`, `EGM`, `Stage 1/2`, `CCBackbeat`) and standardize `DeckCardEntry`/`DeckModel` snake_case JSON keys (`is_sideboard`, `commander_name`).
* **[N2]** Rephrase line 104 (*"verified by a 360x640 widget test"*) as a planned criterion (*"to be verified by..."*) and add edge-case tests in Phase 3 (Moxfield parsing, combined copy limits, Goldfish untap safety, `360x640` playtester).
* **[N3]** Clarify that `canAddCard` enforces both per-card copy limits and total deck/sideboard capacities (`100`, `60+15`, `40+15`), and fix Problem #1 wording on `DecksTabView`.

---

## Traceability Matrix

| ID | Severity | Raised By | Design Doc Section |
|---|---|---|---|
| B1 | 🔴 Blocker | Stages 5, 6, 7, 8, 9 | Overview, Goals, Open Questions, Tech Plan §2, Phase 1 §3–4 |
| B2 | 🔴 Blocker | Stages 5, 6, 7, 8, 9 | Tech Plan §2, Phase 1 §5 |
| B3 | 🔴 Blocker | Stages 5, 6, 7, 8, 9 | Data Flow, Tech Plan §3, Phase 2 §10 |
| B4 | 🔴 Blocker | Stages 7, 8, 9 | Tech Plan §1–2, Phase 1 §1–2 & §5 |
| B5 | 🔴 Blocker | Stages 7, 8, 9 | Tech Plan §2, Phase 1 §2 & §4 |
| M1 | 🟡 Major | Stages 5, 6, 7, 8, 9 | Goals, Tech Plan §2–3, Phase 2 §9 |
| M2 | 🟡 Major | Stages 5, 6, 7, 8, 9 | Goals, Tech Plan §3, Risks, Phase 1 §2 |
| M3 | 🟡 Major | Stages 5, 7, 8, 9 | Tech Plan §2–3, Phase 1 §4, Phase 2 §7 |
| M4 | 🟡 Major | Stages 5, 7, 8 | Tech Plan vs. Detailed Plan |
| N1–N3 | 🟢 Nit | Stages 5, 6, 7, 8, 9 | Terminology, Tests, JSON keys |
