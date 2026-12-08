# Diseño EGM: Flujo «Agregar Carta a Vitrina» (`CatalogScreen`)

- **Estado:** Propuesto (Revisión EGM)
- **Fecha:** 2026-12-07
- **Ámbito:** Pantalla `CatalogScreen` (`lib/features/catalog/presentation/catalog_screen.dart`), etiquetas `addItemButton` / `addToPocketTitle` (`lib/l10n/app_{es,en,ja,pt}.arb`), modo escáner inmediato, explicación/unificación del modo ráfaga y modularización estricta (`<= 200` líneas por widget según `GEMINI.md`).

---

## 1. Diagnóstico Actual (Auditoría de Código y Capturas)

1. **Terminología heredada no MTG (`"Agregar pieza"` / `"Agregar al bolsillo N"`):**
   - `addItemButton` en `lib/l10n/app_es.arb:157` dice `"Agregar pieza"` (`"Add item"` en `en`, `"アイテムを追加"` en `ja`, `"Adicionar peça"` en `pt`). Como AuraDeck es 100% Magic: The Gathering (`magic-only-purge.md`), el botón debe decir **"Agregar carta"** (`"Add card"`, `"カードを追加"`, `"Adicionar carta"`).
   - El `AppBar` de `CatalogScreen` (`catalog_screen.dart:115`) usa `l10n.addToPocketTitle(widget.positionIndex + 1)` → `"Agregar al bolsillo 2"`, ocultando el nombre de la vitrina activa (`widget.binder.title`, ej. *"Comander"*). El usuario pidió que el título diga **"Agregar a vitrina: \<nombre\>"** (manteniendo el número de bolsillo `#N` visible en un chip/subtítulo dentro del cuerpo para no perder contexto posicional).

2. **Doble toque innecesario al elegir «Escanear»:**
   - En `catalog_screen.dart:245-259`, tocar el `_ModeTile` **"Escanear"** solo cambia `_mode = _AddMode.scanner`, renderizando `_CardScannerMode` (`catalog_screen.dart:765-852`), que muestra un ícono, texto y un botón **"Abrir cámara escáner"** (`openScannerCameraButton`).
   - Esto obliga al usuario a confirmar dos veces para abrir la cámara. Al tocar **"Escanear"** debe abrirse `CardScannerScreen` **automáticamente sin preguntar**.
   - Si el usuario cierra `CardScannerScreen` sin confirmar una carta (botón atrás), debe regresar limpio al modo anterior (`_AddMode.search`), evitando quedar atrapado en una pantalla puente redundante.

3. **Opción «Escáner por lote (Ráfaga)» sin explicación de uso + código muerto:**
   - `batchScannerButton` (`"Escáner por lote (Ráfaga)"`) lanza `CardScannerScreen` con `onCardAdded: ref.read(provisionalDeckProvider.notifier).addScannedCard(card)` (`catalog_screen.dart:873-886`), pero en pantalla no explica:
     - qué diferencia hay frente al escáner normal (1 carta directa al bolsillo `#N`),
     - dónde quedan las cartas escaneadas en ráfaga (en la **Lista de Escaneo** / `provisionalDeckProvider`), ni
     - cómo pasarlas después a la vitrina (`Enviar a Vitrina`).
   - Adicionalmente, `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` (369 líneas) ya no está importado en ninguna parte y constituye código muerto.

4. **Violación severa de límite de líneas (`GEMINI.md`):**
   - `lib/features/catalog/presentation/catalog_screen.dart` tiene **923 líneas** (supera en >4.5× el límite de 150–200 líneas por archivo de widget), mezclando `CatalogScreen`, `_CatalogBody`, `_LockedCollectionBanner`, `_ModeTile`, `CardSearchTab` y `_CardScannerMode`.

---

## 2. Propuesta de Diseño e Implementación

### 2.1. Etiquetas y Títulos (`lib/l10n/app_{es,en,ja,pt}.arb`)
| Clave ARB | Español (`es`) | Inglés (`en`) | Portugués (`pt`) | Japonés (`ja`) |
| :--- | :--- | :--- | :--- | :--- |
| `addItemButton` *(actualizar)* | `Agregar carta` | `Add card` | `Adicionar carta` | `カードを追加` |
| `addToShowcaseTitle` *(nueva)* | `Agregar a vitrina: {name}` | `Add to showcase: {name}` | `Adicionar à vitrine: {name}` | `ショーケースに追加: {name}` |
| `targetPocketBadge` *(nueva)* | `Bolsillo #{number}` | `Pocket #{number}` | `Bolso #{number}` | `ポケット #{number}` |
| `burstScanCardTitle` *(nueva)* | `Escáner en ráfaga (Lote)` | `Burst Scanner (Batch)` | `Scanner em rajada (Lote)` | `連続スキャン（一括）` |
| `burstScanCardHint` *(nueva)* | `Escanea varias cartas seguidas sin salir de la cámara. Se guardan en tu Lista de Escaneo ({count}) para enviarlas juntas a «{name}» o a un mazo.` | `Scan multiple cards in a row without leaving the camera. They are saved to your Scan List ({count}) so you can send them together to "{name}" or a deck.` | `Escaneie várias cartas seguidas sem sair da câmera. Elas ficam salvas na Lista de Escaneamento ({count}) para enviar juntas para "{name}" ou um deck.` | `カメラを閉じずに複数枚を連続スキャンします。スキャンリスト（{count}）に保存され、「{name}」やデッキへまとめて送れます。` |
| `galleryScanHint` *(nueva)* | `OCR desde foto de galería` | `OCR from gallery photo` | `OCR por foto da galeria` | `ギャラリー写真からOCR` |

- `AppBar` de `CatalogScreen` usará `l10n.addToShowcaseTitle(widget.binder.title)` con `maxLines: 1, overflow: TextOverflow.ellipsis` y un badge compacto `l10n.targetPocketBadge(widget.positionIndex + 1)` dentro de `_LockedCollectionBanner` (junto al badge de colección MTG).
- `addToPocketTitle` se conserva temporalmente solo si algún otro punto lo usa (verificado: únicamente `catalog_screen.dart:115` y `test/widget_test.dart:172`, por lo que puede reemplazarse limpiamente por `addToShowcaseTitle`).

### 2.2. Escáner Automático al Tocar «Escanear»
- Al tocar `_ModeTile` de **Escanear** (`_AddMode.scanner`), `_selectMode` NO cambia a una pestaña intermedia con botón `"Abrir cámara escáner"`, sino que invoca directamente `_launchDirectScanner()`:
  ```dart
  Future<void> _launchDirectScanner() async {
    if (_launchingScanner) return;
    _launchingScanner = true;
    try {
      final scanned = await Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => CardScannerScreen(
            collectionLabel: collectionLabel,
            provider: _spec.catalogProvider,
          ),
        ),
      );
      if (!mounted) return;
      if (scanned is CatalogResult) {
        await _confirmAndSaveScannedCard(scanned);
      } else if (scanned is String && scanned.isNotEmpty) {
        setState(() {
          _scannedQuery = scanned;
          _mode = _AddMode.search;
        });
      }
    } finally {
      _launchingScanner = false;
    }
  }
  ```
- De este modo:
  1. **Un solo toque** en «Escanear» abre la cámara de inmediato (sin preguntar ni pedir otro tap).
  2. El ícono de escáner dentro del campo de búsqueda (`CardSearchTab`) mantiene exactamente el mismo flujo directo.
  3. El selector superior queda con **Buscar** (`_AddMode.search`), **Escanear** (acción directa de cámara) y **Foto** (`_AddMode.photo`, para foto manual propia).

### 2.3. Clarificación de «Escáner en Ráfaga (Lote)» y Galería
En lugar de esconder la ráfaga y la galería detrás de un botón ambiguo en una pestaña muerta, dentro de la vista `CardSearchTab` (debajo de la barra de búsqueda cuando aún no hay resultados o como tarjeta colapsable/compacta de utilidades de escaneo):
- **Tarjeta «Escáner en ráfaga (Lote)»** (`BurstScanCard`):
  - Título: `l10n.burstScanCardTitle` + chip con contador actual de `provisionalDeckProvider.totalCards` si `> 0`.
  - Subtítulo explicativo claro: `l10n.burstScanCardHint(count, widget.binder.title)` — deja explícito *cómo se usa* (escaneo continuo sin cerrar cámara → Lista de Escaneo → enviar en lote a la vitrina activa o a un mazo).
  - Al tocarla abre `CardScannerScreen` con `onCardAdded` conectado a `provisionalDeckProvider.notifier.addScannedCard`.
- **Acción compacta «Galería (OCR)»** (`Icons.photo_library_outlined`) junto a la barra de búsqueda o en `BurstScanCard`, para detectar título desde imagen guardada sin mantener `_CardScannerMode`.
- **Limpieza:** Eliminar `lib/features/catalog/presentation/widgets/batch_scanner_sheet.dart` (369 líneas sin referencias).

### 2.4. Modularización (`<= 200` líneas por archivo)
Dividir `lib/features/catalog/presentation/catalog_screen.dart` (923 líneas) en archivos independientes bajo `lib/features/catalog/presentation/widgets/`:
1. `catalog_screen.dart` (~180 líneas): `CatalogScreen`, `_CatalogBody` y `_launchDirectScanner` / `_confirmAndSaveScannedCard`.
2. `widgets/catalog_mode_bar.dart` (~90 líneas): `_LockedCollectionBanner` (con `targetPocketBadge`) + `CatalogModeBar` (`Buscar` / `Escanear` / `Foto`).
3. `widgets/card_search_tab.dart` (~200 líneas): `CardSearchTab` con buscador Scryfall, `BurstScanBanner` explicativo y trigger de OCR desde galería.
4. `widgets/catalog_search_results.dart` (~160 líneas): Lista de resultados Scryfall con `TcgTextTranslator.displayCardName` y manejo de errores tipados (`CatalogErrorType`).

---

## 3. Impacto en Pruebas Existentes
- `test/widget_test.dart`:
  - Línea 169: `find.text('Agregar pieza')` → `find.text('Agregar carta')`.
  - Línea 172: `find.text('Agregar al bolsillo 2')` → `find.text('Agregar a vitrina: ${binder.title}')` (y verificar `find.text('Bolsillo #2')`).
  - Línea 510: `find.text('Agregar pieza')` → `find.text('Agregar carta')`.
- `test/vault_upgrades_test.dart`:
  - Línea 412: `find.text('Agregar pieza')` → `find.text('Agregar carta')`.
- Nuevos tests recomendados:
  - Verificar que `CatalogScreen` muestra el título `"Agregar a vitrina: <nombre>"` y el badge `"Bolsillo #N"`.
  - Verificar que el banner de ráfaga explica explícitamente su funcionamiento y muestra el nombre de la vitrina activa.
