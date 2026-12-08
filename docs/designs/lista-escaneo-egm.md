# Diseño EGM: Optimización de «Lista de Escaneo» (`ProvisionalDeckScreen`)

- **Estado:** Propuesto (Revisión EGM)
- **Fecha:** 2026-12-07
- **Ámbito:** `ProvisionalDeckScreen` (`lib/features/catalog/presentation/provisional_deck_screen.dart`), `ScanListShowcaseCarousel` / `ScanListVaultWidgets` (`lib/features/catalog/presentation/widgets/scan_list_vault_widgets.dart`), claves `app_{es,en,ja,pt}.arb`, e integración con `CardPreviewScreen`.

---

## 1. Diagnóstico Actual (Auditoría de Código)

1. **Carrusel sin interacción ni vista ampliada (`ScanListShowcaseCarousel`):**
   - `scan_list_vault_widgets.dart:220-319` renderiza un `ListView.separated` horizontal de tarjetas `96×152` sin `GestureDetector`/`InkWell`.
   - Tocar una carta en el carrusel no hace nada; el usuario espera poder escoger cualquier carta del carrusel y **agrandarla** (con su arte en grande, reflejo Foil, ficha técnica, edición y opción de guardar en vitrina vía `CardPreviewScreen`, reutilizando el flujo recién unificado en todo el ciclo).
   - Además, mostrar un indicador visual o estilo carrusel con `PageView` / tarjetas interactivas más cómodas (`110×168` o `CarouselView`/horizontal con `onTap`) mejora la legibilidad y deja claro que se puede tocar para ampliar.

2. **Barra inferior rota/cortada en modo invitado (`provisional_deck_screen.dart:602-635`):**
   - Cuando `isLoggedIn == false`, `bottomNavigationBar` usa un `Row` con `Expanded(flex: 1)` para `discardProvisionalDeckButton` (`"Descartar y salir"`) y `Expanded(flex: 2)` para `saveDeckToAccountButton` (`"Iniciar sesión y guardar"`).
   - En pantallas móviles de `360–412 px`, `"Descartar y salir"` ocupa ~1/3 del ancho (~100 px) y **no cabe**, cortándose o desbordándose en múltiples líneas.
   - Adicionalmente, cuando la lista está vacía (`state.entries.isEmpty`), mostrar en el footer ambos botones deshabilitados (`Iniciar sesión y guardar` + `Descartar y salir`) agrega ruido visual innecesario si ya está la tarjeta protagonista `ScanListHeroEmptyCard` con el CTA `"Abrir cámara para escanear"`.

3. **Copy residual no MTG (`app_es.arb:746`):**
   - `scanHeroSubtitle` aún dice `"Apunta a tus cartas Magic o Pokémon para valuarlas al instante..."` (vestigio previo a `magic-only-purge.md`).

4. **Deuda técnica de tamaño (`GEMINI.md <= 200` líneas por widget):**
   - `provisional_deck_screen.dart` tiene **640 líneas** (>3× el límite).
   - `scan_list_vault_widgets.dart` tiene **413 líneas** (>2× el límite).

---

## 2. Propuesta de Diseño e Implementación

### 2.1. Carrusel interactivo con ampliación (`ScanListShowcaseCarousel`)
- Convertir cada tarjeta del carrusel en un elemento interactivo (`InkWell` / `GestureDetector` con feedback visual y `Semantics(button: true)`) de tamaño `108×164` con borde sutil dorado/cyan y badge de cantidad (`xN`) + precio + chip compacto `FOIL` si aplica.
- Al tocar cualquier carta del carrusel (`onTapEntry(entry)`), abrir `CardPreviewScreen` en pantalla completa (`pickBinderOnSave: true`), donde la carta se **agranda** (`ItemDetailHero` con reflejo Foil giroscópico), muestra su **ficha técnica completa** (`ItemMetadataCard`), permite **editarla** y ofrece el botón **"Agregar a vitrina"** (reutilizando exactamente el mismo helper compartido con las filas de la lista, sin duplicar la construcción de `CatalogResult`).
- Agregar un subtítulo o hint compacto sobre el carrusel (ej. `scanCarouselHint`: *"Toca una carta para ampliarla, editarla o enviarla a tu vitrina"*) para hacer evidente la interacción.

### 2.2. Barra inferior limpia y sin desbordes (`ScanListBottomBar`)
- **Cuando `state.entries.isEmpty`:**
  - En modo autenticado o invitado, ocultar la barra inferior de acciones de guardado/descarte (el botón de `ScanListHeroEmptyCard` `"Abrir cámara para escanear"` es el único CTA necesario; en invitado basta mostrar una acción discreta `"Volver"` o la flecha atrás del `AppBar`, evitando botones deshabilitados que confunden).
- **Cuando `state.entries.isNotEmpty`:**
  - **Modo autenticado (`isLoggedIn == true`):** mantener los 2 botones apilados a ancho completo:
    1. `FilledButton.icon`: `l10n.sendToBinderButton` (`"Enviar a Vitrina"`)
    2. `OutlinedButton.icon`: `l10n.sendToDeckButton` (`"Enviar a Mazo"`)
  - **Modo invitado (`isLoggedIn == false`):** reemplazar el `Row` 1:2 apretado por un `Column(mainAxisSize: MainAxisSize.min)` de botones a **ancho completo**:
    1. `FilledButton.icon` (`minimumSize: Size.fromHeight(48)`): `l10n.saveDeckToAccountButton` (`"Iniciar sesión y guardar"`)
    2. `TextButton.icon` o `OutlinedButton.icon` (`minimumSize: Size.fromHeight(44)`): `l10n.discardProvisionalDeckButton` (`"Descartar y salir"`) — ahora ocupa **100% del ancho**, con `maxLines: 1, overflow: TextOverflow.ellipsis`, por lo que cabe holgadamente en `360 px` sin recortes ni saltos de línea.

### 2.3. Limpieza de Copy (`lib/l10n/app_{es,en,ja,pt}.arb`)
- Actualizar `scanHeroSubtitle` en los 4 idiomas para eliminar `"o Pokémon"` y reflejar solo **Magic: The Gathering**.
- Agregar `scanCarouselHint` en los 4 ARB (`es/en/ja/pt`) y regenerar `app_localizations*.dart`.

### 2.4. Modularización (`<= 200` líneas por archivo según `GEMINI.md`)
Dividir `provisional_deck_screen.dart` (640 líneas) y `scan_list_vault_widgets.dart` (413 líneas) en archivos independientes:
1. `provisional_deck_screen.dart` (~190 líneas): pantalla principal, estado y coordinación.
2. `widgets/scan_list_actions.dart` (~180 líneas): lógica de `_sendToBinder`, `_sendToDeck`, `_discardAndExit` y `_openEntryPreview(BuildContext, DeckCardEntry)` compartido por el carrusel y las filas.
3. `widgets/scan_list_empty_hero.dart` (~130 líneas): `ScanListHeroEmptyCard`.
4. `widgets/scan_list_showcase_carousel.dart` (~150 líneas): `ScanListVaultTicker` + `ScanListShowcaseCarousel` interactivo.
5. `widgets/scan_list_bottom_bar.dart` (~90 líneas): `ScanListBottomBar` (autenticado e invitado sin desbordes).
6. Eliminar `scan_list_vault_widgets.dart` tras migrar sus widgets (o re-exportarlos si algún test los importa directamente).

---

## 3. Impacto en Pruebas Existentes
- Verificar imports en `test/widget_test.dart` y `test/vault_upgrades_test.dart` por si referencian `scan_list_vault_widgets.dart`.
- Añadir widget tests en `360×640`:
  1. En invitado con cartas escaneadas, verificar que `"Iniciar sesión y guardar"` y `"Descartar y salir"` renderizan en ancho completo sin overflow/truncamiento.
  2. Tocar una carta en `ScanListShowcaseCarousel` abre `CardPreviewScreen` en grande.
  3. En estado vacío, `ScanListHeroEmptyCard` se muestra limpio sin botones inferiores deshabilitados redundantes.
