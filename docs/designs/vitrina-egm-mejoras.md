# Vitrina (Binder): Mejoras de UX, Edición/Foil, Traducción y Modularización EGM

* **Author:** Capablank79
* **Status:** Implemented
* **Date:** 2026-12-07
* **Review:** [`consolidated_review_vitrina.md`](./consolidated_review_vitrina.md)

---

## Overview

**Vitrina** (`lib/features/binder/`) es el núcleo visual de **AuraDeck** (100% Magic: The Gathering). Este diseño incorpora todas las resoluciones de la revisión EGM (`B1`–`B5`, `M1`–`M6`) más los bugs reales detectados en `ItemDetailScreen` y flujos relacionados con Vitrina:

1. **Traducción consistente en toda Vitrina:** `ItemDetailScreen.AppBar`, `FullscreenCardViewer`, `CollectionQuickSearchView`, `TrashBinSheet` y diálogos deben usar `TcgTextTranslator.displayCardName(...)` para mostrar nombres traducidos (`Llanura (Plains)`).
2. **Edición rápida y guardado Foil fiable:**
   * Corregir `ValueKey` de `_ItemDetailBody` en `ItemDetailScreen` (incluir `isFoil` y `estimatedPrice`), sincronizar `estimatedPrice` al alternar `isFoil` usando `metadata['priceFoil']`/`priceNormal`, e invalidar `deckInventoryMatchProvider`.
   * Añadir menú rápido por bolsillo (`⋯` / botón secundario en tarjeta ocupada, sin chocar con `LongPressDraggable`) para **Editar / Foil / Mover a página o espacio / Enviar a Mazo / Mover a Papelera** directo dentro de la Vitrina.
3. **Filtros y búsqueda en modo dueño sin colisión de slots (`B2`):**
   * Cuando hay búsqueda o filtro activo (`foil`, `for_trade`, `for_sale`, `unverified`), mostrar una grilla compacta de coincidencias (deshabilitando agregar en bolsillo vacío y drag-and-drop en modo filtrado) para evitar `ItemPositionException` y páginas vacías.
4. **Escaneo directo a Vitrina con cola serializada (`B3`):**
   * Eliminar `_findAvailablePosition` duplicado y usar `computeFreeSlots` (`lib/features/binder/domain/binder_slot_helper.dart`) con una cola serializada y `Set<int> occupiedPositions` en `onCardAdded`, avisando cuando `maxSlots` se llena.
5. **Papelera real (`B4`):**
   * Cambiar `onMoveToTrash` en `BinderDetailScreen` y `_delete` en `ItemDetailScreen` para llamar a `moveItemToTrash(item.id)` (en vez de `deleteItem`) e invalidar `trashedItemsProvider`.
6. **Modularización acotada (`B5`) y `360x640` (`M1`):**
   * Consolidar acciones secundarias del `AppBar` de `BinderDetailScreen` en `PopupMenuButton` para evitar saturación en `360x640`.
   * Extraer sub-widgets solo de los archivos tocados (`binder_detail_screen.dart`, `binder_pocket_grid.dart`, `binder_home_screen.dart`) y eliminar `decks_coming_soon_tab.dart` junto con sus referencias en `binder_home_screen.dart`.

---

## Detailed Implementation Plan

### Phase 1: Traducción, Edición Foil, Papelera y `BinderShowcaseCard`
1. `[Modify]` `lib/features/binder/presentation/item_detail_screen.dart`:
   * Usar `TcgTextTranslator.displayCardName` en `AppBar.title` y diálogo de papelera.
   * Incluir `item.isFoil` y `item.estimatedPrice` en el `ValueKey` de `_ItemDetailBody`.
   * Recalcular `estimatedPrice` en `onFoilChanged` si `metadata['priceFoil']` / `metadata['priceNormal']` están presentes; invalidar `deckInventoryMatchProvider` en `_save()`.
   * Cambiar `_delete()` para usar `moveItemToTrash(widget.item.id)` e invalidar `trashedItemsProvider`.
2. `[Modify]` `lib/features/binder/presentation/widgets/fullscreen_card_viewer.dart`, `collection_quick_search_view.dart`, `trash_bin_sheet.dart`:
   * Aplicar `TcgTextTranslator.displayCardName` en títulos y etiquetas visibles.
3. `[Modify]` `lib/features/binder/presentation/widgets/binder_showcase_card.dart`:
   * Quitar el badge redundante `collectionLabel` (`Magic: The Gathering`).

### Phase 2: Vitrina (`BinderDetailScreen`, `BinderPocketGrid`, Acciones Rápidas y Escaneo Directo)
4. `[Create]` `lib/features/binder/presentation/widgets/pocket_quick_actions_sheet.dart`:
   * `showPocketQuickActionsSheet(BuildContext context, WidgetRef ref, {required BinderModel binder, required ItemModel item, required List<ItemModel> allItems, required VoidCallback onOpenDetail})`
   * Acciones: **Abrir ficha / Editar**, **Alternar Foil** (actualiza `isFoil` + `estimatedPrice`), **Mover a página / espacio** (selector de página + mini-grilla Libre/Ocupado con `swapItemPositions`), **Enviar a Mazo** (`showDeckPickerSheet`), y **Mover a Papelera** (`moveItemToTrash`).
5. `[Modify]` `lib/features/binder/presentation/widgets/binder_pocket_grid.dart`:
   * Añadir botón discreto `⋯` (`onQuickActions`) en la esquina superior derecha de cada tarjeta ocupada cuando `!publicView`, evitando conflicto con `LongPressDraggable<int>`.
6. `[Create]` `lib/features/binder/presentation/widgets/binder_filter_bar.dart`:
   * Barra compacta de filtros (`all`, `foil`, `for_trade`, `for_sale`, `unverified`) + campo de búsqueda colapsable para el dueño, más grilla compacta de resultados cuando hay filtro/búsqueda activa (`B2`).
7. `[Modify]` `lib/features/binder/presentation/binder_detail_screen.dart`:
   * Consolidar acciones secundarias del `AppBar` en `PopupMenuButton` (`M1`).
   * Añadir acción **Escanear a esta Vitrina** que abre `CardScannerScreen` con cola serializada basada en `computeFreeSlots` (`B3`) y tope en `binder.maxSlots`.
   * Reemplazar `deleteItem` en `onMoveToTrash` por `moveItemToTrash` + invalidación de `trashedItemsProvider` (`B4`).
   * Eliminar `_findAvailablePosition` duplicado y preservar `itemsAsync.valueOrNull` durante recargas para evitar flicker.
8. `[Modify]` `lib/features/binder/presentation/binder_home_screen.dart` & `[Delete]` `lib/features/binder/presentation/widgets/decks_coming_soon_tab.dart`:
   * Eliminar la referencia e import de `DecksComingSoonTab` y borrar el archivo muerto.

### Phase 3: Localización, Contratos y Tests
9. `[Modify]` `lib/l10n/app_{es,en,ja,pt}.arb` + `flutter gen-l10n`.
10. `[Modify]` `test/vault_upgrades_test.dart` y `test/widget_test.dart`:
    * Tests para traducción en `ItemDetailScreen`, guardado Foil, `moveItemToTrash`, filtros de dueño sin colisión, acciones rápidas de bolsillo y layout `360x640`.
11. `[Modify]` `lib/features/binder/presentation/README.md` y `lib/features/binder/presentation/widgets/README.md`.
