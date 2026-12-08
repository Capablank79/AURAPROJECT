# Revisión Consolidada EGM v2: «Lista de Escaneo» (Cabecera Fija + Scroll Independiente)

- **Documento revisado:** [lista-escaneo-scroll-egm.md](./lista-escaneo-scroll-egm.md)
- **Revisores ejecutados:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
- **Veredicto:** **APROBADO CON AJUSTES OBLIGATORIOS PRE-IMPLEMENTACIÓN** (todos los bloqueantes resueltos abajo).

---

## 1. Bloqueantes Detectados y Resolución Acordada

| # | Bloqueante | Origen | Resolución Definitiva para Implementación |
| :--- | :--- | :--- | :--- |
| **B1** | **Falta de espacio horizontal en `ScanListVaultTicker` (`360 px`)** y competencia visual de doble botón dorado si se metía la píldora `"Escanear"` dentro del ticker. | `egm-zoom-out`, `egm-design` | Reubicar el botón `"Escanear"` (`l10n.scanToBinderButton`, ícono `Icons.qr_code_scanner`, estilo pill outlined `manaCyan` o `champagneGold`) en **`AppBar.actions`** (cuando `state.entries.isNotEmpty`, junto al botón de papelera). Consume **0 px** en el `body`, mantiene `ScanListVaultTicker` 100% legible a ancho completo y no compite con el CTA dorado inferior. |
| **B2** | **Presupuesto vertical sobreestimado en `360×640`** (~89–123 px para la lista si `ScanLootGuestBanner` quedaba fijo en la cabecera + `scanCarouselHint` en 2 líneas + ramas booleanas `compact` innecesarias). | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | 1) Mover `ScanLootGuestBanner` dentro del `ListView.builder` scrollable (ítem 0 cuando `!isLoggedIn`), ahorrando ~78 px en la cabecera fija y eliminando modos `compact` booleanos.<br>2) Fijar en la cabecera solo: `ScanListVaultTicker` + `ScanListShowcaseCarousel(height: (constraints.maxHeight * 0.34).clamp(140.0, 188.0))` con `scanCarouselHint` en `maxLines: 1, overflow: TextOverflow.ellipsis` + `Divider(height: 1, color: AuraColors.silverMuted.withValues(alpha: 0.18))`. Libera **`~195 px`** reales para el `ListView.builder` en `360×640`. |
| **B3** | **Violación del límite de 150–200 líneas (`GEMINI.md`)** en `provisional_deck_screen.dart` (219 líneas), `scan_list_vault_widgets.dart` (275 líneas) y `scan_list_showcase_carousel.dart` (347 líneas). | `egm-implementation-readiness`, `egm-codebase-details` | Modularizar en:<br>- `provisional_deck_screen.dart` (~125 líneas)<br>- `widgets/scan_list_body.dart` (~145 líneas): estado vacío + `LayoutBuilder` / `Column` fijo + `Expanded(ListView.builder)`<br>- `widgets/scan_list_hero_empty_card.dart` (~125 líneas)<br>- `widgets/scan_list_vault_widgets.dart` (~150 líneas: `ScanListVaultTicker` + `ScanLootGuestBanner`)<br>- `widgets/scan_list_showcase_carousel.dart` (~155 líneas, añade `this.height = 188`)<br>- `widgets/scan_list_carousel_tile.dart` (~165 líneas: `_CarouselCardTile` + `_PlaceholderTile`) |

---

## 2. Pruebas Planificadas (`test/vault_upgrades_test.dart`)
- Agregar **5 cartas** a `provisionalDeckProvider` en `360×640` (invitado y autenticado):
  1. Verificar que `ScanListShowcaseCarousel` y `ScanListVaultTicker` mantienen exactamente la misma posición `dy` tras hacer `tester.drag(find.byType(ListView), const Offset(0, -250))` (scroll propio independiente de la lista, cabecera fija) sin `RenderFlex overflow`.
  2. Verificar que con cartas presentes se muestra `"Escanear"` en el `AppBar` y **no** `"Abrir cámara para escanear"`, mientras que en estado vacío `ScanListHeroEmptyCard` conserva `"Abrir cámara para escanear"`.
