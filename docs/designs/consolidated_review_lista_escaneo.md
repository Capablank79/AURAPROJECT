# Revisión Consolidada EGM: Optimización de «Lista de Escaneo» (`ProvisionalDeckScreen`)

- **Documento revisado:** [lista-escaneo-egm.md](./lista-escaneo-egm.md)
- **Revisores ejecutados:** `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details`
- **Veredicto:** **APROBADO CON AJUSTES OBLIGATORIOS PRE-IMPLEMENTACIÓN** (todos los bloqueantes resueltos aquí).

---

## 1. Bloqueantes Detectados y Resolución Acordada

| # | Bloqueante | Origen | Resolución Definitiva para Implementación |
| :--- | :--- | :--- | :--- |
| **B1** | **Conversión duplicada `DeckCardEntry -> CatalogResult`** entre `provisional_deck_screen.dart` y `deck_detail_card.dart`. | `egm-zoom-out` | Añadir `DeckCardEntry.toCatalogResult({required String fallbackCollectionCode, String sourceType = 'api_scryfall'})` en `lib/core/models/deck_model.dart` y usarlo en `ProvisionalDeckScreen` (carrusel + filas) y `DeckDetailCard`. |
| **B2** | **Flujo invitado + sincronización en `CardPreviewScreen(pickBinderOnSave: true)`:** un invitado veía `unavailableBinder`, y un usuario autenticado que guardaba 1 copia mantenía la entrada en `provisionalDeckProvider` (riesgo de duplicado). | `egm-design`, `egm-implementation-readiness` | 1) En `CardPreviewScreen`, si `widget.pickBinderOnSave && ref.watch(authStateProvider) == null`, el CTA inferior muestra `l10n.saveDeckToAccountButton` (`"Iniciar sesión y guardar"`) y navega a `/auth`.<br>2) En `openProvisionalEntryPreview(context, ref, index, entry, gameType)`: si `CardPreviewScreen` devuelve `ConfirmCardSelection != null`, ejecutar `ref.read(provisionalDeckProvider.notifier).updateQuantity(index, -1)`. (Ediciones sin guardar son efímeras). |
| **B3** | **Invitado sin salida en estado vacío si `!context.canPop()`:** al ocultar `bottomNavigationBar` cuando `state.entries.isEmpty`, si no hay historial en el stack, `AppBar` no muestra botón atrás. | `egm-design`, `egm-implementation-readiness` | `bottomNavigationBar` devuelve `null` cuando `state.entries.isEmpty`, y en `AppBar.leading` si `!context.canPop()` se muestra un `IconButton(Icons.arrow_back)` conectado a `discardProvisionalAndExit(...)` (`context.go('/auth' | '/home')`). |
| **B4** | **Destino de `ScanLootGuestBanner` + CTA duplicado en `360×640`:** el plan olvidaba migrar `ScanLootGuestBanner` y duplicaba `"Iniciar sesión y guardar"` en banner + footer. | `egm-zoom-out`, `egm-design`, `egm-implementation-readiness`, `egm-codebase-details` | Mantener `ScanLootGuestBanner` junto a `ScanListHeroEmptyCard` y `ScanListVaultTicker` en `scan_list_vault_widgets.dart` (~195 líneas), quitando el botón redundante dentro de `ScanLootGuestBanner` para ahorrar ~56 px en `360×640`. El footer invitado (`ScanListBottomBar`) apila a 100% de ancho `FilledButton.icon` (`"Iniciar sesión y guardar"`) y `OutlinedButton.icon` (`"Descartar y salir"`, `maxLines: 1, overflow: TextOverflow.ellipsis`). |
| **B5** | **Tamaño `> 200` líneas y visibilidad privada `_` en `scan_list_actions.dart`:** mover `_sendToBinder` + `_sendToDeck` + `_discardAndExit` superaba 266 líneas y dejaba `ProvisionalDeckScreen` en ~303 líneas. | `egm-zoom-out`, `egm-implementation-readiness`, `egm-codebase-details` | Extraer: `scan_list_entry_tile.dart` (~130 líneas), `scan_list_showcase_carousel.dart` (~135 líneas), `scan_list_bottom_bar.dart` (~90 líneas), `scan_list_actions.dart` (~175 líneas unificando el `showModalBottomSheet` común con helper privado y funciones públicas sin `_`), `scan_list_vault_widgets.dart` (~195 líneas) y `provisional_deck_screen.dart` (~145 líneas). |

---

## 2. Claves ARB Exactas (`lib/l10n/app_{es,en,ja,pt}.arb`) + `flutter gen-l10n`

- **`scanHeroSubtitle` (actualizar en los 4 ARB, sin mención a Pokémon):**
  - `es`: `"Apunta a tus cartas Magic para valuarlas al instante y verlas cobrar vida en tu Lista de Escaneo."`
  - `en`: `"Point your camera at Magic cards to appraise them instantly and bring your Scan List to life."`
  - `ja`: `"Magicカードにカメラを向けると即座に査定し、スキャンリストに反映します。"`
  - `pt`: `"Aponte para suas cartas Magic para avaliá-las na hora e vê-las ganhar vida na Lista de Escaneamento."`
- **`scanCarouselHint` (nueva en los 4 ARB, sin placeholders):**
  - `es`: `"Toca una carta del carrusel para ampliarla, editarla o guardarla en tu vitrina"`
  - `en`: `"Tap a card in the carousel to enlarge, edit, or save it to your showcase"`
  - `ja`: `"カルーセルのカードをタップして拡大・編集・ショーケースへ保存"`
  - `pt`: `"Toque em uma carta do carrossel para ampliar, editar ou salvar na sua vitrine"`

---

## 3. Verificación y Pruebas Planificadas
- `flutter gen-l10n` + `flutter analyze` (`No issues found!`).
- Nuevos widget tests en `360×640`:
  1. Invitado con cartas: `"Iniciar sesión y guardar"` y `"Descartar y salir"` renderizan a ancho completo sin truncarse ni desbordar.
  2. Tocar una carta de `ScanListShowcaseCarousel` abre `CardPreviewScreen` ampliado.
  3. Estado vacío oculta botones inferiores redundantes y mantiene navegación de salida.
