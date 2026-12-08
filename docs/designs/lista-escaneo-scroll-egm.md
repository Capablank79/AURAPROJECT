# Diseño EGM v2: «Lista de Escaneo» con Carrusel Fijo, Lista con Scroll Propio y Botón de Escaneo Reubicado

- **Estado:** Propuesto (Revisión EGM)
- **Fecha:** 2026-12-07
- **Ámbito:** `ProvisionalDeckScreen` (`lib/features/catalog/presentation/provisional_deck_screen.dart`), `ScanListShowcaseCarousel` (`lib/features/catalog/presentation/widgets/scan_list_showcase_carousel.dart`), `ScanListVaultTicker` (`lib/features/catalog/presentation/widgets/scan_list_vault_widgets.dart`), y `ScanListBottomBar` (`lib/features/catalog/presentation/widgets/scan_list_bottom_bar.dart`).

---

## 1. Diagnóstico Actual

1. **Pérdida del carrusel al hacer scroll (`provisional_deck_screen.dart:97-189`):**
   - Toda la pantalla está envuelta en un único `ListView`, por lo que al deslizar hacia abajo para revisar las cartas escaneadas (`ScanListEntryTile`), `ScanListVaultTicker` y `ScanListShowcaseCarousel` desaparecen de la vista.
   - Al ser la pantalla principal de trabajo tras escanear ("caballito de batalla"), el usuario necesita **mantener el carrusel visible arriba** mientras navega independientemente por la lista de cartas agregadas abajo.

2. **Ubicación subóptima del botón `"Abrir cámara para escanear"` (`provisional_deck_screen.dart:164-168`):**
   - El `FilledButton.icon` (`l10n.scanMoreCardsButton`) ocupa un bloque completo *entre* el carrusel y la lista de cartas:
     - Rompe la continuidad visual entre el carrusel y sus filas.
     - Consume ~56 px de alto valiosos en la zona media y también desaparece al hacer scroll.

3. **Presupuesto vertical en pantallas compactas (`360×640`):**
   - Si fijamos arriba `ScanListVaultTicker` + `ScanLootGuestBanner` (cuando `!isLoggedIn`) + `ScanListShowcaseCarousel(height: 196)` encima de un `Expanded(child: ListView.builder(...))`, en `360×640` (~440 px disponibles entre `AppBar` y `ScanListBottomBar`) quedarían < 90 px para la lista scrollable.

---

## 2. Propuesta de Diseño e Implementación

### 2.1. Reubicación del Botón de Escaneo (siempre accesible sin estorbar)
En lugar del botón intermedio entre carrusel y lista:
- **En estado vacío (`state.entries.isEmpty`):** se mantiene únicamente el CTA protagonista dentro de `ScanListHeroEmptyCard`.
- **Con cartas (`state.entries.isNotEmpty`):**
  1. **Acción fija en `AppBar.actions`** (junto al ícono de papelera): botón compacto tipo pill dorado `FilledButton.icon` / `ActionChip` o `TextButton.icon` con ícono `Icons.document_scanner_outlined` y etiqueta corta `l10n.scanToBinderButton` (`"Escanear"`), o bien
  2. **Botón integrado a la derecha de `ScanListVaultTicker`** (`onStartScan` opcional): una píldora dorada compacta `Icons.qr_code_scanner` + `"Escanear"` dentro de la misma fila del ticker de valorización (`ScanListVaultTicker`), dejando el `AppBar` limpio solo con título + papelera!
  - *Propuesta recomendada:* **Píldora dorada en `ScanListVaultTicker` + ícono rápido en `AppBar.actions`? No, solo UNO para evitar duplicación (DRY/YAGNI):** colocar la píldora dorada compacta **"Escanear"** (`FilledButton.icon` compacto o `InkWell` con borde/fondo `solarGold`) **integrada en el extremo derecho de `ScanListVaultTicker`** (o como `FloatingActionButton.extended` en `floatingActionButton`? Un FAB sobre `bottomNavigationBar` + `ListView` puede tapar el botón `+` de la última fila!). Integrarlo a la derecha de `ScanListVaultTicker` (fijo arriba, siempre visible y al alcance visual del total/carrusel, **0 px extra de alto**) es limpio, no tapa ninguna fila y evita duplicar botones.

### 2.2. Layout Dividido: Cabecera Fija + Scroll Vertical Independiente
Cuando `state.entries.isNotEmpty`:
```
Column(
  children: [
    // Zona superior fija (nunca desaparece al hacer scroll en la lista):
    Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Column(
        children: [
          ScanListVaultTicker(..., onScanTap: () => _openScanner(...)),
          if (!isLoggedIn) ...[
            SizedBox(height: 8),
            ScanLootGuestBanner(...), // versión slim 1 línea / compacta
          ],
          SizedBox(height: 8),
          ScanListShowcaseCarousel(
            height: carouselHeight, // responsivo según altura disponible
            entries: state.entries,
            formatUsd: formatUsd,
            onTapEntry: ...,
          ),
        ],
      ),
    ),
    const Divider(height: 1),
    // Zona inferior con scroll vertical propio e independiente:
    Expanded(
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 16),
        itemCount: state.entries.length,
        itemBuilder: (context, idx) => ScanListEntryTile(...),
      ),
    ),
  ],
)
```
- **Responsividad de altura en `LayoutBuilder` (para `360×640` y móviles altos):**
  - Si `constraints.maxHeight < 460` (ej. `360×640` invitado con `ScanListBottomBar`): usar `carouselHeight = 148` y versión compacta de `ScanListVaultTicker` + `ScanLootGuestBanner` (1 sola línea), garantizando al menos `~180–200 px` libres para el `ListView.builder` independiente!
  - En pantallas normales (`constraints.maxHeight >= 460`): `carouselHeight = 188`.
- **Estado vacío (`state.entries.isEmpty`):** se mantiene en un `ListView` simple con `ScanListHeroEmptyCard`.

### 2.3. Sincronización Opcional Carrusel ↔ Lista
- Cuando el usuario toca una fila o ajusta cantidad en la lista, o desliza el carrusel, ambos muestran los mismos `state.entries` reactivos de `provisionalDeckProvider`.

### 2.4. Claves l10n (`lib/l10n/app_{es,en,ja,pt}.arb`)
- Reutiliza `l10n.scanToBinderButton` (`"Escanear"`, `"Scan"`, `"スキャン"`, `"Escanear"`) — cero claves nuevas innecesarias (salvo si se requiere tooltip `l10n.scanMoreCardsButton` para accesibilidad `Semantics`).

---

## 3. Impacto en Pruebas Existentes
- `test/widget_test.dart:680-730` (`Lista de Escaneo hides guest warning when logged in and sends cards to chosen Vitrina`): verificar si busca `scanMoreCardsButton` (`"Abrir cámara para escanear"`) con cartas presentes.
- `test/vault_upgrades_test.dart:610-670` (`ProvisionalDeckScreen enlarges carousel card to CardPreviewScreen and fits guest footer at 360x640`): verificar que el scroll independiente del `ListView.builder` no genere overflow en `360×640` y que `"Escanear"` esté visible arriba junto al ticker mientras el carrusel permanece fijo al scrollear la lista.
