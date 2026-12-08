# Revisión Consolidada EGM: Flujo «Agregar Carta a Vitrina» (`CatalogScreen`)

- **Documento revisado:** [agregar-carta-vitrina-egm.md](./agregar-carta-vitrina-egm.md)
- **Revisores ejecutados:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
- **Veredicto:** **APROBADO CON AJUSTES OBLIGATORIOS PRE-IMPLEMENTACIÓN** (todos los bloqueantes quedaron resueltos en este consolidado).

---

## 1. Bloqueantes Detectados y Resolución Acordada

| # | Bloqueante | Origen | Resolución Definitiva para Implementación |
| :--- | :--- | :--- | :--- |
| **B1** | **Duplicación de guardado y manejo incompleto de errores** entre `_CatalogBodyState.onDetectedCard` (`catalog_screen.dart:195-230`), `CardSearchTab` (`:538-558`) y `_addResult` (`:688-762`), con retorno inconsistente (`pop(true)` vs `maybePop()`). | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness` | Extraer un helper único `lib/features/catalog/presentation/widgets/catalog_save_helper.dart` con `Future<bool> confirmAndAddCatalogCard({required BuildContext context, required WidgetRef ref, required BinderModel binder, required int positionIndex, required CatalogResult result, required bool fromApiSearch})` que ejecute `showConfirmCardDialog` → `activeProfileProvider.future` → `toItem` + `withVaultMetadata` → `binderRepositoryProvider.addItem` → `invalidate(binderItemsProvider)` → manejo de `CollectionMismatchException` / `ItemPositionException` / `BinderCapacityException` / `BinderRepositoryException` → `Navigator.of(context).pop(true)`. Usarlo tanto desde `_launchDirectScanner` como desde `CardSearchTab`. |
| **B2** | **Ráfaga sin acceso a `ProvisionalDeckScreen` (Lista de Escaneo):** `BurstScanCard` enviaba cartas a `provisionalDeckProvider`, pero al cerrar `CardScannerScreen` el usuario volvía a `CatalogScreen` sin botón para abrir `ProvisionalDeckScreen`. | `egm-design` | En `BurstScanCard`, cuando `totalCards > 0`, mostrar un botón secundario explícito **"Ver Lista de Escaneo ({count})"** (navegando a `ProvisionalDeckScreen`), separado de la acción principal **"Iniciar escáner en ráfaga"**. Así el usuario puede escanear en ráfaga y enviar inmediatamente todas las cartas a su vitrina sin salir a buscar la pantalla manualmente. |
| **B3** | **Claves ARB incompletas/huérfanas:** faltaban los metadatos `@key` para placeholders y no se decidía qué eliminar (`addToPocketTitle`, `openScannerCameraButton`, `batchScannerButton`, `scannerSubtitle`, `batchScanner*`). | `egm-implementation-readiness`, `egm-codebase-details` | 1) Actualizar `addItemButton` en los 4 ARB (`es/en/ja/pt`) a `"Agregar carta"` / `"Add card"` / `"Adicionar carta"` / `"カードを追加"`.<br>2) **Eliminar** `addToPocketTitle`, `openScannerCameraButton`, `batchScannerButton`, `scannerSubtitle` y las claves huérfanas de `batch_scanner_sheet.dart` (`batchScannerTitle`, `batchScannerHint`, `batchScanNextButton`, `batchGalleryButton`, `batchEmptyMessage`, `batchCommitButton`, `batchCommittedMessage`) de los 4 ARB.<br>3) Agregar `addToShowcaseTitle` (`@placeholders: {name: String}`), `targetPocketBadge` (`@placeholders: {number: int}`), `burstScanCardTitle`, `burstScanCardHint` (`@placeholders: {count: int, name: String}`), `viewScanListButton` (`@placeholders: {count: int}`) y `galleryScanHint` con sus bloques `@key` completos en `app_es.arb` y traducciones en `en/ja/pt`. |
| **B4** | **Firmas/estado incompletos en `_launchDirectScanner` y `ValueKey` en `CardSearchTab`:** `collectionLabel` es variable local de `build()`, `_launchingScanner` faltaba en `_CatalogBodyState`, `_AddMode.scanner` quedaba muerto, y `ValueKey('search-$_scannedQuery')` no relanzaba búsquedas repetidas ni protegía vitrinas sin API. | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | 1) Reducir `enum _CatalogTab { search, photo }` y modelar **Escanear** en `CatalogModeBar` como acción directa (`onScanTap: () => _launchDirectScanner(collectionLabel)`), validando `_spec.supportsCardScanner` antes de abrir la cámara.<br>2) Declarar `bool _launchingScanner = false;` en `_CatalogBodyState`.<br>3) Reemplazar `ValueKey('search-$_scannedQuery')` por `didUpdateWidget` en `CardSearchTab` para actualizar `_queryController` y relanzar `_queueSearch()` cuando llegue un nuevo título escaneado (si `_spec.supportsApiSearch`). |

---

## 2. Mejoras Arquitectónicas y Modularización (`<= 200` líneas/archivo)

Para cumplir estrictamente `GEMINI.md` (ningún widget > 150–200 líneas) y evitar sobrecargar `CardSearchTab`:
1. `lib/features/catalog/presentation/catalog_screen.dart` (~150 líneas): `CatalogScreen`, `_CatalogBody`, `_launchDirectScanner`.
2. `lib/features/catalog/presentation/widgets/catalog_mode_bar.dart` (~110 líneas): `LockedCollectionBanner` (con `targetPocketBadge`) + `CatalogModeBar` (`Buscar` / `Escanear` acción directa / `Foto`).
3. `lib/features/catalog/presentation/widgets/catalog_save_helper.dart` (~90 líneas): `confirmAndAddCatalogCard(...)` compartido.
4. `lib/features/catalog/presentation/widgets/burst_scan_card.dart` (~115 líneas, unificando el nombre `BurstScanCard`): tarjeta explicativa de ráfaga (oculta cuando `_queryController.text.isNotEmpty` o `_loading == true`) con contador en vivo de `provisionalDeckProvider`, botón **"Iniciar ráfaga"**, botón **"Ver Lista de Escaneo ({count})"** (si `count > 0`) y acción compacta **"Galería (OCR)"**.
5. `lib/features/catalog/presentation/widgets/card_search_tab.dart` (~150 líneas): barra de búsqueda Scryfall + banner `apiPolicyBanner` + OCR desde galería (`_scanFromGallery` con `PlatformException` -> `imagePermissionError`) + `BurstScanCard` en estado vacío.
6. `lib/features/catalog/presentation/widgets/catalog_search_results.dart` (~150 líneas): listado de resultados con `TcgTextTranslator.displayCardName` y errores `CatalogErrorType`.
7. **Eliminar código muerto:** `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` (369 líneas sin referencias).
8. **Mejora en `CardScannerScreen`:** cuando `onCardAdded != null` (modo ráfaga), mostrar un pill/botón **"Listo (N)"** que cierre el escáner con claridad.

---

## 3. Impacto Verificado en Producción y Tests

- **Widgets de producción que cambian de `"Agregar pieza"` → `"Agregar carta"`:**
  - `lib/features/binder/presentation/binder_detail_screen.dart:582`
  - `lib/features/catalog/presentation/widgets/scanner_ar_hud.dart:338`
  - `lib/features/catalog/presentation/catalog_screen.dart:48, 52, 65, 668`
- **Tests a actualizar + nuevos casos:**
  - `test/widget_test.dart:169, 172, 510` (`'Agregar carta'` y `'Agregar a vitrina: <título>'` + `'Bolsillo #2'`)
  - `test/vault_upgrades_test.dart:412` (`'Agregar carta'`)
  - Nuevos widget tests: apertura directa de `CardScannerScreen` en 1 toque sin pantalla intermedia `openScannerCameraButton`, retorno limpio si se cancela la cámara, y visibilidad/uso de `BurstScanCard` + `Ver Lista de Escaneo (N)`.
