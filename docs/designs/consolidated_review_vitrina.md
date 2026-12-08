# Consolidated EGM Review: `vitrina-egm-mejoras.md`

* **Target Document:** [`docs/designs/vitrina-egm-mejoras.md`](./vitrina-egm-mejoras.md)
* **Reviewers:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
* **Overall Verdict:** **Needs Revision** — 5 Blockers, 6 Majors, 4 Nits identificados antes de implementar.

---

## 🔴 Blockers (Corregir Antes de Implementar)

### [B1] Conflicto de gestos: `onLongPress` vs `LongPressDraggable<int>`
* **Fuentes:** `egm-zoom-out`, `egm-design`, `egm-codebase-details`, `egm-implementation-readiness`
* **Ubicación:** `lib/features/binder/presentation/widgets/binder_pocket_grid.dart#L92-L120`
* **Problema:** Las celdas ocupadas ya están envueltas en `LongPressDraggable<int>` para drag-and-drop y arrastrar a papelera. Añadir `onLongPress` para abrir `PocketQuickActionsSheet` colisiona en la arena de gestos.
* **Solución requerida:** Desambiguar explícitamente: mover el drag-and-drop detrás de un toggle **"Modo reordenar"** (y usar `onLongPress` para acciones rápidas en modo normal), o abrir las acciones rápidas desde un botón/ícono discreto `⋯` / `onDoubleTap` en la celda.

### [B2] Colisión de slots ocupados y páginas vacías al filtrar en modo dueño
* **Fuentes:** `egm-design`, `egm-codebase-details`, `egm-zoom-out`, `egm-implementation-readiness`
* **Ubicación:** `lib/features/binder/presentation/binder_detail_screen.dart#L249-L261` y `binder_pocket_grid.dart#L75-L82`
* **Problema:** `itemsByPosition` se construye desde `filtered`. En modo dueño (`!publicView`), cualquier bolsillo ocupado por una carta filtrada quedará `null` y se renderizará como `_EmptyPocketTile`: tocarlo intentará agregar en un `positionIndex` ya ocupado (`ItemPositionException`), y arrastrar sobre él intercambiará con una carta oculta. Además, un filtro estricto sobre 40 páginas deja 38 páginas vacías.
* **Solución requerida:** Cuando haya filtro o búsqueda activa en modo dueño, mostrar una grilla compacta de resultados filtrados (deshabilitando agregar en slot vacío y drag/swap), o pasar `occupiedPositions: Set<int>` de `allItems` para bloquear los bolsillos ocupados ocultos. Definir además los predicados exactos (`for_trade`, `for_sale`, `foil`, `unverified`, y campos de búsqueda).

### [B3] Concurrencia y capacidad al escanear directo a Vitrina (`onCardAdded`)
* **Fuentes:** `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`, `egm-zoom-out`
* **Ubicación:** `lib/features/binder/domain/binder_slot_helper.dart`, `binder_detail_screen.dart#L524-L544`, `card_scanner_screen.dart#L526-L549`
* **Problema:** `CardScannerScreen` no recibe `binderId` ni slots directamente (solo `onCardAdded`). Leer `binderItemsProvider` de forma asíncrona en escaneo continuo puede asignar el mismo `positionIndex` a dos cartas seguidas y no detiene el escáner al llenarse `maxSlots` (`BinderCapacityException`). Además, `binder_detail_screen.dart` duplica `computeFreeSlots` con `_findAvailablePosition`.
* **Solución requerida:** Eliminar `_findAvailablePosition`, consolidar en `lib/features/binder/domain/binder_slot_helper.dart` (`computeFreeSlots`) y usar una cola serializada con `Set<int> occupiedPositions` actualizado síncronamente dentro de `onCardAdded`, deteniendo el escáner con aviso si la vitrina alcanza `maxSlots`.

### [B4] `onMoveToTrash` borra permanentemente en lugar de enviar a Papelera
* **Fuentes:** `egm-codebase-details`, `egm-design`
* **Ubicación:** `lib/features/binder/presentation/binder_detail_screen.dart#L476-L485` y `binder_repository.dart#L54-L58`
* **Problema:** `BinderDetailScreen.onMoveToTrash` llama actualmente a `deleteItem(item.id)` (borrado permanente) en lugar de `moveItemToTrash(item.id)` y omite invalidar `trashedItemsProvider`.
* **Solución requerida:** Cambiar la acción "Mover a Papelera" para usar `moveItemToTrash(item.id)` e invalidar `trashedItemsProvider`, `binderItemsProvider`, `bindersProvider`, `portfolioValuationProvider` y `deckInventoryMatchProvider`.

### [B5] Rutas, firmas de widgets y alcance de refactorización indefinidos
* **Fuentes:** `egm-implementation-readiness`, `egm-zoom-out`
* **Ubicación:** `vitrina-egm-mejoras.md` Fases 1 y 2
* **Problema:** Faltan rutas/nombres públicos/parámetros exactos para los widgets extraídos de Fase 1 (`PocketQuickActionsSheet`, barra de filtros, etc.), y la Fase 2 propone dividir 9 archivos no tocados en el mismo PR (YAGNI / churn innecesario).
* **Solución requerida:** Acotar la modularización estrictamente a los archivos modificados (`binder_detail_screen.dart`, `binder_pocket_grid.dart`) y definir explícitamente archivos, firmas y estado Riverpod antes de implementar.

---

## 🟡 Majors (Resolver en el Diseño)

* **[M1] Saturación en `360x640` (`AppBar` y altura vertical del `PageView`):** `BinderDetailScreen` ya tiene 5 íconos en `AppBar`; añadir escáner/búsqueda satura los 360px. Consolidar acciones secundarias en `PopupMenuButton` y mantener búsqueda colapsable/modal para que el `GridView` (`4x3`) no haga overflow vertical.
* **[M2] `BinderShowcaseCard` ya implementa las métricas propuestas:** Solo falta eliminar `_SmallBadge(label: collectionLabel)` en `binder_showcase_card.dart#L80`; `occupiedCount` y `estimatedValue` ya se renderizan abajo.
* **[M3] Sincronización de precio al alternar `isFoil`:** En acciones rápidas, alternar `isFoil` debe recalcular `estimatedPrice` usando `metadata['priceFoil']` / `metadata['priceNormal']` para mantener la valorización coherente.
* **[M4] Flujo de mover entre páginas sin flicker:** Diseñar selector en 2 pasos (Página -> Mini-grilla Libre/Ocupado) y preservar `itemsAsync.valueOrNull` durante recargas para evitar parpadeos del `PageView`.
* **[M5] `decks_coming_soon_tab.dart` sigue referenciado:** `binder_home_screen.dart#L25,L151-L153` aún lo importa y referencia detrás de `AppConstants.decksTabEnabled`; eliminarlo requiere limpiar esas referencias en `binder_home_screen.dart`.
* **[M6] Especificación completa de claves `l10n` y archivo de tests:** Definir las claves y parámetros en los 4 `.arb` (`es`, `en`, `ja`, `pt`) y fijar el archivo de pruebas (`test/vault_upgrades_test.dart` / `test/features/binder/`).

---

## 🟢 Nits

* **[N1]** Alinear los nombres reales de claves de filtro (`'for_trade'`, `'for_sale'`, `'foil'`, `'unverified'`).
* **[N2]** Reutilizar o compartir lógica con `collection_quick_search_view.dart` donde aplique.
* **[N3]** Explicitar etiquetas `[Create]`, `[Modify]`, `[Delete]` por archivo en el plan.
* **[N4]** Listar explícitamente los `README.md` de `lib/features/binder/` a actualizar en lugar de `**/README.md`.
