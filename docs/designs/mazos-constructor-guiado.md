# Mazos: Constructor Guiado Multi-Formato, Salud del Mazo y Goldfish de Mesa

*   **Author:** Capablank79
*   **Status:** Proposed
*   **Date:** 2026-12-04
*   **Reference Mockup:** [`docs/mockups/auradeck_mazos_full_mockup.html`](../mockups/auradeck_mazos_full_mockup.html)

---

## Overview

AuraDeck upgrades the active **Mazos** tab (`DecksTabView`) into a multi-format, binder-connected deck workspace organized into three focused sub-views: **Constructor**, **Salud**, and **Jugar**. Players can build **Commander (100)**, **Classic Tournament (60 + 15 Sideboard)** (*Standard, Modern, Pioneer, Pauper, Legacy*), **Pokémon TCG (60)**, and **Yu-Gi-Oh! (40 + 15 Extra Deck)** decks using live role-based targets (*"cuántas te faltan"*), suggestions that prioritize owned cards from user **Vitrinas** (user card binders/vaults), cost-curve diagnostics, Moxfield/text import, and interactive Goldfish tabletop tapping.

---

## The Problem

1.  **No guided deck structure or multi-format blueprints:** `DecksTabView` currently offers only a flat 4-column card grid, **Probar Mazo**, **Lista de Extracción**, and a 4-column collection equip grid. Players cannot select a structured format (*Commander 100*, *Classic 60+15*, *Pokémon 60*, *Yu-Gi-Oh! 40+15*), commander/insignia card, or archetype, and receive no feedback on missing roles or sideboard/extra-deck slots.
2.  **Missing deck health, cost curve, and import entry point:** Although `DecksController.importLines` already exists in `deck_providers.dart`, `DecksTabView` exposes no import UI, no `0..6+` cost-curve chart, and no Vitrina coverage vs. missing-purchase estimate. Moreover, `importLines` currently parses only `qty + name` with default `cost = 2`, breaking on Moxfield `(SET) 123` suffixes, `SIDEBOARD:` headers, and localized land/energy names.
3.  **Static Goldfish battlefield and sideboard mixing:** `GoldfishEngine` tracks `hand`, `library`, and `battlefield`, but lacks visual land/card tapping, manual mana tracking, and filtering to exclude sideboard/commander cards from `expandDeck`. `MockDeckRepository.addCard` also deduplicates by name alone, merging sideboard copies into the mainboard.

---

## Goals

*   Support four format families via a parameterized `DeckFormatProfile` model inside `DeckBlueprintRegistry`: **Commander (100: 1 + 99)**, **Classic Tournament (60 + 15 Sideboard)**, **Pokémon TCG (60)**, and **Yu-Gi-Oh! (40 + 15 Extra Deck)**, enforcing copy limits (`1` singleton in Commander except basic lands; `4` in Classic/Pokémon except basic lands/energies; `3` strict in Yu-Gi-Oh!) and total main/auxiliary zone capacities.
*   Extend `DeckCardEntry` and `DeckModel` with backward-compatible optional fields (`role`, `isSideboard`, `commanderName`, `theme`) and separate `mainboardCount` / `sideboardCount` getters.
*   Provide a **Constructor** sub-view showing per-role progress (`have / goal · Faltan N`), a direct **Importar Lista** (Moxfield/text) modal wired to `DecksController.importLines`, and concrete suggestions prioritizing owned Vitrina cards before curated offline staples and debounced online catalog searches.
*   Provide a **Salud** sub-view with a `0..6+` cost-curve bar chart (when enabled by `DeckFormatProfile.usesManaCurve`), resource-to-spell balance, copy-capped Vitrina ownership coverage, missing-cards USD estimate, archetype gameplan summary, Aura Pro (`activeProfileProvider`) teaser/insights, and physical **Lista de Extracción** (`DeckInventoryMatch`, which maps card names to exact Vitrina page/pocket locations).
*   Provide a **Jugar** launch/preview sub-view inside `DecksTabView` that opens `DeckPlaytesterScreen` full-screen with visual battlefield tapping/untapping and manual `+1 / -1` mana pool controls.

---

## Non-Goals

*   Real-time multiplayer tabletop gameplay or virtual AI opponent bots (deferred beyond Stage 2).
*   Supabase backend sync for decks or public deck sharing `/u/:username/deck/:deckId` (deferred to Backend Stage 2, following Stage 1 local Frontend-First development).
*   Hardcoded combo lookup tables in Dart or per-open LLM calls (Stage 1 relies on `DeckFormatProfile` strategy blurbs and the existing `AuraAiStrategyTab` on item details).

---

## Open Questions

*   None — all format profiles, role taxonomies, copy limits, and 3-sub-view boundaries are resolved for Stage 1.

---

## Critical User Journeys (CUJs)

### CUJ 1: Guided Multi-Format Deck Creation, Import & Role Filling
*   **Given**: A logged-in user opens the **Mazos** tab and taps **Crear nuevo mazo**.
*   **When**: The user selects a format (*Commander 100*, *Torneo Clásico 60+15*, *Pokémon 60*, or *Yu-Gi-Oh! 40+15*), chooses an archetype/theme and optional Commander/Insignia card (featured ace card for non-Commander formats), or imports a Moxfield/text list in **Constructor**.
*   **Then**: `DecksTabView` opens **Constructor** with live role targets (`have / goal · Faltan N`). Tapping a role lists compatible cards already owned in the user's Vitrinas first, followed by curated staples and debounced catalog search results, updating counts immediately while enforcing format copy and capacity limits.

### CUJ 2: Inspecting Deck Health & Launching Interactive Goldfish
*   **Given**: An active deck in **Mazos**.
*   **When**: The user switches to **Salud** or **Jugar** inside `DecksTabView`.
*   **Then**: **Salud** displays Vitrina ownership coverage, missing USD estimate, `0..6+` cost curve (for mana/energy formats), archetype plan, Aura Pro entitlement teaser/card, and **Lista de Extracción**; **Jugar** previews opening-hand stats and launches `DeckPlaytesterScreen` full-screen where players play lands/cards from hand, tap/untap battlefield cards, adjust mana (`+1 / -1`), and untap all on **Siguiente turno**.

---

## Technical Plan (Architecture)

The design adds optional metadata to `DeckModel`/`DeckCardEntry`, introduces pure Dart `DeckBlueprintRegistry` + `DeckHealthAnalyzer` domain services under `lib/features/catalog/domain/`, upgrades `GoldfishEngine`, and decomposes `DecksTabView` into modular sub-view widgets under `lib/features/catalog/presentation/widgets/` (each under 200 lines per `GEMINI.md` §6).

### Data Flow

```mermaid
flowchart TD
    A["DecksTabView (3 Sub-Views)"] --> B["1. Constructor (DeckGuidedBuilderView)"]
    A --> C["2. Salud (DeckHealthView)"]
    A --> D["3. Jugar (Launch Card -> DeckPlaytesterScreen)"]
    B -->|"Format quotas & limits"| E["DeckBlueprintRegistry (DeckFormatProfile)"]
    B -->|"Owned cards first"| F["bindersProvider + binderItemsProvider"]
    B -->|"Debounced fallback"| G["catalogRepositoryProvider"]
    B -->|"Mutate / Import"| H["DecksController (decksProvider -> DeckRepository)"]
    C -->|"Pure diagnostics"| I["DeckHealthAnalyzer (DeckHealthReport)"]
    C -->|"Physical pockets"| J["deckInventoryMatchProvider (Pull List)"]
    D -->|"Pure simulation"| K["GoldfishEngine (GoldfishState)"]
```

### Architectural Components & Boundaries

1.  **Models, Repository & Import (`lib/core/models/deck_model.dart`, `lib/features/catalog/data/`, `providers/deck_providers.dart`)**
    *   `DeckCardEntry` and `DeckModel` carry optional `role`, `isSideboard`, `commanderName`, and `theme` serialized in snake_case (`is_sideboard`, `commander_name`) for backward compatibility.
    *   `MockDeckRepository` keys card mutations by `(name, isSideboard)` so mainboard and sideboard/extra-deck entries never collide.
    *   `DecksController.importLines` parses Moxfield `COMMANDER:`/`SIDEBOARD:` headers, strips `(SET) 123` suffixes, resolves roles/costs from owned Vitrina metadata first, and falls back to localized (`es`, `en`, `ja`, `pt`) `inferRole` rules.

2.  **Pure Domain Blueprints, Health Analyzer & Goldfish (`lib/features/catalog/domain/`)**
    *   `deck_blueprint.dart`: `DeckBlueprintRegistry` maps `gameType`/`format` (including legacy `'Commander (EDH)'` and `null`) to `DeckFormatProfile`, providing format-specific role quotas, copy/capacity validation (`canAddCard`), and localized `inferRole`.
    *   `deck_health_analyzer.dart`: `DeckHealthAnalyzer.analyze` computes pure diagnostics (`manaCurve`, `averageCost`, resource/spell counts, copy-capped `ownedCount`, `ownedValueUsd`, `missingValueUsd`) tailored to `DeckFormatProfile`.
    *   `goldfish_engine.dart`: `GoldfishEngine` excludes sideboard and commander entries in `expandDeck`, adds backward-compatible tap/mana state to `GoldfishState`, and supports visual tapping/untapping plus manual mana adjustments.

3.  **Modular `DecksTabView` Sub-Views & Full-Screen Playtester (`lib/features/catalog/presentation/`)**
    *   `decks_tab_view.dart` delegates to `DeckGuidedBuilderView` (**Constructor**), `DeckHealthView` (**Salud**), a lightweight **Jugar** launch card pushing `DeckPlaytesterScreen`, and `DeckCreateDialog`.
    *   `DeckPlaytesterScreen` renders the interactive tabletop full-screen without nested `Scaffold`/scroll contention.

---

## Non-Functional Requirements

*   **Backward Compatibility:** Legacy `DeckModel` and `DeckCardEntry` JSON without `role`, `is_sideboard`, `commander_name`, or `theme` parse with safe defaults. Existing `GoldfishEngine` callers and tests remain compatible.
*   **Modularity (`GEMINI.md` §6):** Every new or modified widget file stays under 200 lines.
*   **Localization (`GEMINI.md` §4):** Zero hardcoded UI strings; all labels live in `app_es.arb`, `app_en.arb`, `app_ja.arb`, and `app_pt.arb`.

---

## Risks & Mitigations

*   **Copy-Limit & Zone-Capacity Violations:** Users could exceed `1` (Commander), `4` (Classic/Pokémon), or `3` (Yu-Gi-Oh!) copies across mainboard + sideboard/extra deck, or exceed `100` / `60+15` / `40+15`. *Mitigation:* Enforce both per-card copy limits (exempting basic lands/energies) and total zone capacities via `DeckBlueprintRegistry.canAddCard` before mutating `DecksController`.
*   **Moxfield & Non-English Import Distortion:** Pasted lists often include `(SET) 123` suffixes, `SIDEBOARD:` headers, or non-English (`es`/`ja`/`pt`) basic lands/energies, and default `cost = 2`. *Mitigation:* Strip set/collector suffixes in `importLines`, parse section headers, resolve metadata from owned Vitrinas first, apply localized `inferRole`, and assign `cost = 0` to inferred lands/energies.
*   **Catalog Rate Limits & Offline Errors:** Role-tap searches against Scryfall (`100ms` / `429`) or offline devices can fail. *Mitigation:* Show owned Vitrina matches and curated offline staples first, gate remote `CatalogRepository.search` behind `DebouncedSearch`, and surface `CatalogErrorType` fallback states gracefully.
*   **Small-Screen Portrait Overflow (`CCBackbeat` font):** Dense charts and grids can overflow in `360x640` with the wider `CCBackbeat` typeface. *Mitigation:* Wrap sub-views in `ListView`, use `Flexible`/`FittedBox` on metric rows, keep `DeckPlaytesterScreen` full-screen, to be verified by a `360x640` widget test.

---

## Alternatives Considered

### Alternative A: Embed Full `DeckPlaytesterScreen` Inline Inside `DecksTabView`
*   **Pros**: One fewer navigation push to reach the tabletop.
*   **Cons**: Nesting a full `Scaffold` and multi-zone tabletop inside `DecksTabView`'s `ListView` causes layout/scroll contention on `360x640` screens and drops local game state on sub-tab switches.
*   **Reason for Rejection**: Using a **Jugar** launch card in `DecksTabView` that pushes `DeckPlaytesterScreen` full-screen preserves unobstructed tabletop space and avoids nested-scroll bugs.

### Alternative B: Live EDHREC / LLM Network Scraping for Guides & Combos
*   **Pros**: Dynamic community percentages for obscure commanders.
*   **Cons**: Requires external scraping/API keys and violates Stage 1 Frontend-First offline determinism.
*   **Reason for Rejection**: `DeckFormatProfile` strategy blurbs + `AuraAiStrategyTab` execute locally without network requests and can be enriched by Supabase in Stage 2.

---

## Detailed Implementation Plan

The implementation is partitioned into 3 incremental phases (`flutter analyze` + `flutter test` after each phase).

### Phase 1: Models, Blueprints, Health Analyzer & Goldfish Engine

#### 1. `lib/core/models/deck_model.dart` (Modify)
*   **Type / Scope**: Domain Models
*   **Changes**:
    *   Add `final String? role;` and `final bool isSideboard;` (`@JsonKey` / snake_case `'is_sideboard'`) to `DeckCardEntry` (`fromJson`, `toJson`, `copyWith`).
    *   Add `final String? commanderName;` (`'commander_name'`) and `final String? theme;` to `DeckModel` (`fromJson`, `toJson`, `copyWith`).
    *   Add `int get mainboardCount` (sum of quantities where `!isSideboard`) and `int get sideboardCount` (sum where `isSideboard`); update `totalCards` to return `mainboardCount` (preserving `cardIds.length` fallback when `entries.isEmpty`).

#### 2. `lib/features/catalog/data/repositories/deck_repository.dart`, `lib/features/catalog/data/mock_deck_repository.dart` & `lib/features/catalog/providers/deck_providers.dart` (Modify)
*   **Type / Scope**: Deck Repository, Deduplication & Moxfield Import
*   **Changes**:
    *   Extend `DeckRepository.createDeck` with `{String? commanderName, String? theme}` and `addCard` with `{String? role, bool isSideboard = false}`, plus `Future<DeckModel> updateCardRole({required String deckId, required int entryIndex, required String? role})`.
    *   Update `MockDeckRepository.addCard` to match entries by composite `(name.toLowerCase(), isSideboard)` so mainboard and sideboard entries stay distinct.
    *   Update `DecksController.importLines` to parse `COMMANDER:` / `SIDEBOARD:` / `SB:` headers, strip trailing `(SET) 123` suffixes, resolve owned Vitrina metadata (`bindersProvider` / `binderItemsProvider`) first, call `DeckBlueprintRegistry.inferRole`, set `cost = 0` for `'land'`/`'energy'`, and enforce `canAddCard`.

#### 3. `lib/features/catalog/domain/deck_blueprint.dart` (Create)
*   **Type / Scope**: Format Profiles, Role Quotas & Copy/Capacity Rules
*   **Changes**:
    *   Define `enum DeckFormatKind { commander100, classic60, pokemon60, yugioh40 }`, `class DeckRoleTarget { final String role; final int goal; }`, `class DeckValidationResult { final bool allowed; final String? reasonKey; }`, and `class DeckFormatProfile` (`kind`, `gameType`, `mainTarget`, `auxTarget`, `copyLimit`, `usesManaCurve`, `usesManaPool`, `auxiliaryZoneKind`, `roleTargets`, `stapleQueriesByRole`).
    *   Define exact `DeckBlueprintRegistry` quotas:
        *   `commander100` (`gameType: 'magic'`, `1+99=100`, `copyLimit: 1`): `commander: 1`, `land: 37`, `ramp: 10`, `draw: 10`, `removal: 10`, `synergy: 32`.
        *   `classic60` (`gameType: 'magic'`, `60`, `auxTarget: 15`, `copyLimit: 4`) by archetype (`Aggro`: `land 20, threats 24, interaction 16`; `Midrange`: `land 24, threats 20, interaction 16`; `Control`: `land 26, interaction 24, draw 10`; `Combo`: `land 22, synergy 16, draw 14, interaction 8`).
        *   `pokemon60` (`gameType: 'pokemon'`, `60`, `copyLimit: 4`): `pokemon: 16`, `trainer: 32`, `energy: 12`.
        *   `yugioh40` (`gameType: 'yugioh'`, `40`, `auxTarget: 15` Extra Deck, `copyLimit: 3`, `usesManaCurve: false`, `usesManaPool: false`): `monster: 20`, `spell: 12`, `trap: 8`, `extra: 15`.
    *   Implement `resolveFormat(String gameType, String? format)` mapping legacy `'Commander (EDH)'` and `null` for `'magic'` -> `commander100`.
    *   Implement `DeckValidationResult canAddCard(DeckModel deck, String cardName, {required bool isSideboard, required String? role})` enforcing copy limits across main + aux combined (exempting localized basic lands/energies) and total main/aux capacities.
    *   Implement `String inferRole(String cardName, DeckFormatKind format)` with `es`/`en`/`ja`/`pt` basic land/energy keywords and common staple keywords.

#### 4. `lib/features/catalog/domain/deck_health_analyzer.dart` (Create)
*   **Type / Scope**: Pure Deck Diagnostics
*   **Changes**:
    *   Implement `DeckHealthReport analyze(DeckModel deck, DeckInventoryMatch inventory, {DeckFormatKind? formatOverride})` returning `manaCurve` (`Map<int, int>` for keys `0..6` where `6` aggregates `cost >= 6`, excluding `role == 'land'`/`'energy'`/`'commander'`), `averageCost`, `resourceCount`, `spellCount`, `ownedCount` (copy-capped via `min(entry.quantity, inventory.lookup(entry.name).length)`), `ownedValueUsd`, and `missingValueUsd`.

#### 5. `lib/features/catalog/domain/goldfish_engine.dart` (Modify)
*   **Type / Scope**: Interactive Goldfish Simulation
*   **Changes**:
    *   Add `{this.tappedBattlefieldIndices = const {}, this.availableMana = 0}` defaults to `GoldfishState` (preserving existing callers).
    *   Filter `!entry.isSideboard && entry.role != 'commander'` inside `GoldfishEngine.expandDeck`.
    *   Add `static GoldfishState toggleTapBattlefieldCard(GoldfishState current, int index)` (toggles index in `tappedBattlefieldIndices` without infinite-mana untap exploits).
    *   Add `static GoldfishState adjustMana(GoldfishState current, int delta)` (clamped `>= 0`).
    *   Update `nextTurn(GoldfishState current)` to clear `tappedBattlefieldIndices` and reset `availableMana = 0`.
    *   Update `playToField(GoldfishState current, int handIndex, {bool spendMana = false})`: when `spendMana == true` and `entry.role != 'land'`, deduct `entry.cost` only if `current.availableMana >= entry.cost` (otherwise return `current` unchanged).

---

### Phase 2: Modular Mazos Sub-Views & Full-Screen Goldfish

#### 6. `lib/features/catalog/presentation/widgets/deck_create_dialog.dart` (Create)
*   **Type / Scope**: Guided Format & Archetype Creation Dialog (< 200 lines)
*   **Changes**:
    *   Allow choosing `DeckFormatKind` (`commander100`, `classic60`, `pokemon60`, `yugioh40`), **Archetype/Theme**, and optional **Commander / Insignia** name, calling `DecksController.createDeck` and selecting `selectedDeckIdProvider`.

#### 7. `lib/features/catalog/presentation/widgets/deck_guided_builder_view.dart` (Create)
*   **Type / Scope**: Constructor Guiado Sub-View (< 200 lines)
*   **Changes**:
    *   Show commander/archetype header, **Importar** button (dialog calling `DecksController.importLines`), clickable role progress bars (`have / goal · Faltan N`), and concrete suggestions prioritizing owned Vitrina cards (`bindersProvider` + `binderItemsProvider`) first, then curated offline staples, then debounced `CatalogRepository.search` (`lib/features/catalog/data/catalog_repository.dart`, mapped via `DeckFormatKind -> CatalogProvider`, extracting mana cost from `CatalogResult.metadata` with `CatalogErrorType` offline/rate-limit fallback UI).

#### 8. `lib/features/catalog/presentation/widgets/deck_health_view.dart` (Create)
*   **Type / Scope**: Salud, Estrategia & Pull List Sub-View (< 200 lines)
*   **Changes**:
    *   Render Vitrina ownership coverage bar (`ownedCount`, `ownedValueUsd`, `missingValueUsd`), `0..6+` cost-curve bar chart (when `profile.usesManaCurve`), resource/spell balance card, archetype strategy summary, Aura Pro status/teaser card (reading `activeProfileProvider` `isPro`), and physical **Lista de Extracción** (`deckInventoryMatchProvider`).

#### 9. `lib/features/catalog/presentation/deck_playtester_screen.dart` & `lib/features/catalog/presentation/widgets/decks_tab_view.dart` (Modify)
*   **Type / Scope**: Full-Screen Interactive Goldfish & 3-Mode Mazos Shell (< 200 lines each)
*   **Changes**:
    *   Extract tabletop controls into a compact helper widget if needed so `deck_playtester_screen.dart` stays under 200 lines, adding tappable battlefield cards, `+1 / -1` mana pool chips, and `spendMana` toggle.
    *   Refactor `DecksTabView` (moving `_EmptyDecksVault` / `_showPullListSheet` cleanup) to host the deck selector strip, format badge, and 3-mode switcher (**Constructor | Salud | Jugar**), where **Jugar** renders a compact launch/preview card pushing `DeckPlaytesterScreen` full-screen.

---

### Phase 3: Localization, Tests & EGM Contract Documentation

#### 10. `lib/l10n/app_en.arb`, `app_es.arb`, `app_ja.arb`, `app_pt.arb` & `lib/l10n/generated/` (Modify)
*   **Type / Scope**: Localization Catalogs (`flutter gen-l10n`)
*   **Changes**:
    *   Add localized strings for format names, role labels (`roleLand`, `roleRamp`, `roleDraw`, `roleRemoval`, `roleSynergy`, `roleSideboard`, `rolePokemon`, `roleTrainer`, `roleEnergy`, `roleMonster`, `roleSpell`, `roleTrap`, `roleExtra`), sub-view tabs (`Constructor`, `Salud`, `Jugar`), missing-count badges, cost curve, import modal, copy-limit error, and mana-tap controls.

#### 11. `test/features/catalog/deck_builder_test.dart` & `test/widget_test.dart` (Create / Modify)
*   **Type / Scope**: Unit & Widget Tests
*   **Changes**:
    *   Unit tests for `DeckBlueprintRegistry` (4 formats, legacy `'Commander (EDH)'`, `inferRole` across `es`/`en`/`ja`/`pt`, combined main+sideboard `canAddCard`), `importLines` (Moxfield `SIDEBOARD:` + `(SET) 123`), `DeckHealthAnalyzer` (copy-capped ownership, land exclusion, bucket `6`), and `GoldfishEngine` (`expandDeck` filtering, tap/untap, `adjustMana`, `spendMana`).
    *   Widget tests verifying **Constructor | Salud | Jugar** inside `DecksTabView`, `DeckCreateDialog`, Moxfield import, and `360x640` portrait layout without overflow on both `DecksTabView` and `DeckPlaytesterScreen`.

#### 12. EGM (Elephant-Goldfish Method) Contract `README.md` Updates (Modify)
*   **Type / Scope**: EGM Documentation Contracts
*   **Changes**:
    *   Update `lib/core/models/README.md`, `lib/features/catalog/domain/README.md`, `lib/features/catalog/data/README.md`, `lib/features/catalog/providers/README.md`, and `lib/features/catalog/presentation/README.md`.
