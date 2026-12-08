# Revisión Consolidada EGM: «Vista Previa y Ficha de Carta» (`CardPreviewScreen`)

- **Documento revisado:** [card-preview-egm.md](./card-preview-egm.md)
- **Revisores ejecutados:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
- **Veredicto:** **APROBADO CON AJUSTES OBLIGATORIOS PRE-IMPLEMENTACIÓN** (todos los bloqueantes resueltos abajo).

---

## 1. Bloqueantes Detectados y Resolución Acordada

| # | Bloqueante | Origen | Resolución Definitiva para Implementación |
| :--- | :--- | :--- | :--- |
| **B1** | **`DefaultTabController` + `TabBarView` en `ListView` / `360×640`** y **clave inexistente `l10n.itemSheetTabLabel`**. | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | Usar exactamente el patrón de `ItemDetailScreen`: un único `ListView` vertical con `SegmentedButton<int>` (`l10n.tabSheetLabel` = `"Ficha"` y `l10n.itemEditTabLabel` = `"Editar"`) y renderizado condicional (`_activeTab == 0` → `ItemMetadataCard`, `_activeTab == 1` → `CardPreviewEditPanel`). |
| **B2** | **Duplicación de `Foil` / `Condición` y `notas` sin soporte en `CardPreviewEditPanel` / `ConfirmCardSelection`**, más impacto en `test/widget_test.dart:382-391`. | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | 1) Crear `CardPreviewQuickBar` debajo de `ItemDetailHero` con `FilterChip(l10n.foilBadge)` (1 toque en vivo), dropdown compacto de `Condición` (`NM/LP/MP/HP/SEALED`) y precio en `solarGold`.<br>2) Retirar `isFoilQuestion` y `condition` de `CardPreviewEditPanel` (evita duplicación y mantiene `<= 200` líneas) y **añadir `notesController` (`l10n.notesLabel`)** + `ConfirmCardSelection.notes` → `ItemModel.copyWith(notes: ...)`.<br>3) Actualizar `test/widget_test.dart:383-388` para tocar el chip rápido `FOIL` (`l10n.foilBadge`). |
| **B3** | **Índice incorrecto en `openProvisionalEntryPreview` al navegar `< / >` y pérdida de ediciones al cambiar de carta.** | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | 1) Añadir a `CardPreviewScreen`: `List<CatalogResult>? gallery`, `int initialIndex = 0`, y `void Function(int index, ConfirmCardSelection selection)? onSavedAtIndex`.<br>2) Guardar borradores por índice (`Map<int, _CardPreviewDraft>`) al navegar `< / >` e hidratar controllers/estado al cambiar `_currentIndex`.<br>3) En `openProvisionalEntryPreview(..., entries: state.entries, initialIndex: idx, gameType: state.gameType)` usar `onSavedAtIndex: (savedIdx, _) => ref.read(provisionalDeckProvider.notifier).updateQuantity(savedIdx, -1)`.<br>4) En `AppBar.actions`: `Chip(l10n.sourceApiPill)` (si `fromApiSearch`) seguido de `< / >` (`previousCardTooltip` / `nextCardTooltip`). |
| **B4** | **Enriquecimiento incompleto en `addScannedCard` (rama duplicado) y `commitProvisionalScansToBinder`.** | `egm-implementation-readiness`, `egm-codebase-details` | Añadir `cardType` (`card_type`), `rarity` (`rarity`) y `oracleText` (`oracle_text`) a `DeckCardEntry`, copiarlos en **ambas** ramas (`if (idx >= 0)` y `else`) de `addScannedCard`, propagarlos en `commitProvisionalScansToBinder` y mapearlos en `DeckCardEntryCatalogX.toCatalogResult` (`'type'`, `'rarity'`, `'oracleText'`). |
| **B5** | **Violación del límite de 200 líneas (`GEMINI.md`)** en `card_preview_screen.dart` (300 líneas) y `card_preview_edit_panel.dart` (200 líneas). | `egm-implementation-readiness` | Extraer `_onPrimarySave` + selector de vitrina a `widgets/card_preview_save_helper.dart` (~105 líneas), `card_preview_quick_bar.dart` (~85 líneas), `card_preview_edit_panel.dart` (~175 líneas) y `card_preview_screen.dart` (~185 líneas). |

---

## 2. Pruebas a Actualizar y Añadir
- `test/widget_test.dart:382-391`: usar el chip rápido `FOIL` en `CardPreviewQuickBar`.
- `test/vault_upgrades_test.dart:242-251` y `:600-683`: validar que `sourceApiPill` (`API`) sigue visible y que al abrir desde `ProvisionalDeckScreen` con varias cartas se muestran: ficha técnica completa (`cardType`, `rarity`, `oracleText`), navegación `< / >` y guardado descontando el índice correcto.
