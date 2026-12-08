# Consolidated EGM Review: `detalle-carta-vitrina-egm.md`

* **Target Document:** [`docs/designs/detalle-carta-vitrina-egm.md`](./detalle-carta-vitrina-egm.md)
* **Reviewers:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
* **Overall Verdict:** **Needs Revision** — 4 Blockers, 5 Majors, 4 Nits identificados antes de implementar.

---

## 🔴 Blockers (Corregir Antes de Implementar)

### [B1] Nombre inexistente `showPreGraderTeaserSheet`
* **Fuentes:** `egm-codebase-details`, `egm-implementation-readiness`
* **Ubicación:** `detalle-carta-vitrina-egm.md` L43, L67, L73 vs `lib/features/grader/presentation/pre_grader_teaser_sheet.dart#L6`
* **Problema:** La función real es `Future<void> showPreGraderProTeaserSheet(BuildContext context)` (import `../../grader/presentation/pre_grader_teaser_sheet.dart`). Llamar a `showPreGraderTeaserSheet` no compila.

### [B2] Pérdida de cambios sin guardar y conflicto de `ValueKey` entre Acciones Rápidas y Edición
* **Fuentes:** `egm-design`, `egm-zoom-out`
* **Ubicación:** `item_detail_screen.dart` L78–85, L110–151
* **Problema:** `_ItemDetailBody` usa `ValueKey('${item.id}-${item.isFoil}-${item.estimatedPrice}-...')`. Si `ItemDetailActionsBar` guarda `isFoil` o `tradeStatus` al instante e invalida `itemProvider`, el `ValueKey` cambia, desmonta `_ItemDetailBodyState`, borra texto sin guardar en `_notesController` / `_costController` / `_slab*` y reinicia `_activeTab` a `0`. Además, tener Foil/Estado en la barra rápida *y* en `ItemShowcaseControls` duplica dos modelos de guardado distintos.
* **Solución requerida:** Usar `ValueKey(item.id)` (o estado local `_currentItemId`) con `didUpdateWidget` para sincronizar cambios sin perder controladores sucios, **o** mover Foil / Estado / A Mazo exclusivamente a `ItemDetailActionsBar` y dejar en la pestaña Editar solo Precio, Costo, Slab y Notas.

### [B3] Navegación `< / >` en `publicView` salta `publicBinderProvider` y rompe rutas públicas
* **Fuentes:** `egm-design`, `egm-codebase-details`, `egm-implementation-readiness`
* **Ubicación:** `binder_providers.dart` L155–175, `app_router.dart` L96–145
* **Problema:** Leer `binderItemsProvider(binderId)` directamente cuando `publicView == true` omite la compuerta de `publicBinderProvider(binderId)`. Además, `app_router.dart` tiene 3 rutas (`/binder/:binderId/item/:itemId`, `/u/:username/:binderId/item/:itemId`, `/public/binder/:binderId/item/:itemId`) y el diseño dejaba indeciso `pushReplacement` vs estado local.
* **Solución requerida:** Decidir explícitamente por **estado local (`_currentItemId`)** en `ItemDetailScreen` (sin reconstruir rutas ni romper `/u/:username/...`), y en `publicView == true` validar `publicBinderProvider(binderId)` antes de listar los ítems ordenados por `positionIndex`.

### [B4] `item_detail_screen.dart` no cabe en `< 190` líneas sin extraer los handlers
* **Fuentes:** `egm-zoom-out`, `egm-design`
* **Ubicación:** `item_detail_screen.dart` L294–474 (178 líneas solo en `_verifyWithScanner`, `_save`, `_delete`, `_report`)
* **Problema:** Con `AppBar` `< / >`, 5 `TextEditingController`s, `didUpdateWidget` y los 4 handlers, el archivo superará las 300 líneas, violando `GEMINI.md` (`<= 200` líneas).
* **Solución requerida:** Extraer los handlers y/o el formulario de edición a un helper/widget dedicado (ej. `item_detail_edit_tab.dart` + `item_detail_actions.dart`).

---

## 🟡 Majors (Resolver en el Diseño)

* **[M1] Duplicación de 3 mini-KPIs con `ItemMetadataCard`:** En la pestaña por defecto (`Ficha`), `ItemMetadataCard` ya calcula y muestra Valor, ROI, Edición y `#`. Mantener `ItemDetailHero` minimalista (halo radial + `HolographicItemCard` + banner de verificación + título y badge de estado) evita duplicar tarjetas.
* **[M2] Riesgo de overflow horizontal/vertical en `360x640`:** 4 botones con texto en `ItemDetailActionsBar` o 3 KPIs en fila desbordan `320px` útiles en español/portugués; usar `Wrap` o píldoras compactas con ícono + texto corto, y añadir `maxLines: 1, overflow: TextOverflow.ellipsis` al `AppBar.title` junto a `< / >`.
* **[M3] Duplicación de "Verificar con Escáner":** Mantenerlo únicamente en `_AuthenticityStatusBanner` dentro de `ItemDetailHero`, no duplicado en `ItemDetailActionsBar`.
* **[M4] Firmas exactas e invalidaciones:** Definir constructores exactos de `ItemDetailHero` e `ItemDetailActionsBar`, ordenación por `positionIndex`, deshabilitar `<` en índice 0 y `>` en último, e invalidar `binderItemsProvider`, `itemProvider`, `portfolioValuationProvider` y `deckInventoryMatchProvider` al cambiar Foil/Estado.
* **[M5] Especificación completa de `l10n`:** Definir valores para `es/en/ja/pt` y aclarar si `itemEditTabLabel` reemplaza `tabShowcaseLabel`.

---

## 🟢 Nits

* **[N1]** Actualizar conteo real de `item_detail_screen.dart` (**595** líneas) y rango de `onPreGrade` (`L284–286`).
* **[N2]** Eliminar referencia genérica a `CrVaultWidgets` (usar `AuraColors` / `AuraBackdrop`).
* **[N3]** Alinear `Overview` / `Goals` / `Phase 1` sobre dónde vive *Verificar con Escáner*.
* **[N4]** Reusar claves `l10n` existentes (`estimatedPriceLabel`, `foilLabel`, `addToDeckButton`, etc.) donde aplique.
