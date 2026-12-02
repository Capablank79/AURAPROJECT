# Diseño Inmersivo Estilo Clash Royale, Fuente `CCBackbeat`, Audio BGM y Rama `Mazos`

* **Autor:** Capablank79
* **Estado:** Proposed
* **Fecha:** 2026-12-02
* **Mockup de referencia:** `auradeck_clash_style_mockup.html`

---

## 1. Objetivo General

Llevar **AuraDeck** a una experiencia visual inmersiva de pantalla completa inspirada en **Clash Royale**, unificando:
1. **Pantalla completa inmersiva (`immersiveSticky`)** ocultando las barras nativas del sistema operativo.
2. **Tipografía `CCBackbeat` (`sc_ccbackbeatregular.ttf`)** con letras blancas y contorno oscuro para encabezados, pestañas y botones 3D biselados, manteniendo la paleta oficial `AuraColors` (`obsidianVoid`, `smokedCharcoal`, `solarGold`, `manaCyan`, `emeraldAura`, `psychicMagenta`).
3. **Música de fondo ambiental (BGM)** opcional con botón `BGM ON / MUTED` en la barra superior y pausa automática al pasar la app a segundo plano.
4. **Rama completa de `Mazos`** (habilitando la pestaña **Mazos** y el botón **Enviar a Mazo** en **Lista de Escaneo**) con constructor visual estilo Clash Royale (mazo activo arriba, promedio de coste, pull list física y **Goldfish Playtester**).

---

## 2. Arquitectura y Fases de Implementación

### Fase 1: Pantalla Completa, Fuente `CCBackbeat`, Componentes 3D y Audio BGM

1. **Fuente y Assets (`pubspec.yaml`, `assets/fonts/`, `assets/audio/`):**
   - Copiar `sc_ccbackbeatregular.ttf` a `assets/fonts/sc_ccbackbeatregular.ttf` y declararla bajo `family: CCBackbeat` en `pubspec.yaml`.
   - Agregar dependencia `audioplayers` (u `just_audio`) y una pista ambiental loop ligera en `assets/audio/vault_bgm.mp3` (con fallback silencioso en tests unitarios/widget).
2. **Modo Pantalla Completa Inmersiva (`lib/main.dart`):**
   - Llamar `SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)` en el arranque para ocultar la barra de estado y la barra de navegación nativa del teléfono.
3. **Sistema Visual Clash-Vault (`lib/core/theme/app_theme.dart`, `lib/core/widgets/cr_vault_widgets.dart`):**
   - `CrOutlinedText`: texto blanco (`#FFFFFF`) en fuente `CCBackbeat` con contorno/sombra oscura multi-direccional.
   - `CrBeveledButton`: botón 3D táctil con gradiente dorado (`solarGold`) o cyan (`manaCyan`), borde superior claro y sombra inferior sólida que se hunde al presionar.
   - `CrManaBadge`: gota/insignia de coste en `psychicMagenta` para cartas de mazo.
4. **Servicio y Provider de Música (`lib/core/services/audio_bgm_service.dart`):**
   - `BgmController` (`Notifier<bool>`) persistido en `SharedPreferences` (`auradeck_bgm_enabled_v1`, activado por defecto o configurable).
   - Observa `WidgetsBindingObserver` (`AppLifecycleState.paused / inactive` -> pausa el loop; `resumed` -> reanuda si está activo).
   - Botón compacto `🎵 BGM ON / MUTED` en el `AppBar` de `BinderHomeScreen`.

---

### Fase 2: Rama `Mazos` Estilo Clash Royale y Conexión con `Lista de Escaneo`

1. **Activar Feature Flag (`lib/core/constants/app_constants.dart`):**
   - Añadir `static const bool decksTabEnabled = true;` (y mantener `preGraderEnabled = false` hasta la etapa Pro).
2. **Nueva Vista `DecksTabView` (`lib/features/catalog/presentation/widgets/decks_tab_view.dart`):**
   - Reemplaza `DecksComingSoonTab` cuando `decksTabEnabled == true` (conservando `DecksComingSoonTab` sin borrar hasta validar).
   - **Selector de Mazo (`Mazo 1`, `Mazo 2`, `Mazo 3` + crear nuevo)** y **Indicador de Coste Promedio** (`avgCost`) en tiempo real.
   - **Grilla de Mazo Activo (4 columnas arriba):** Muestra las cartas equipadas con su insignia de coste (`CrManaBadge`), borde dorado si es `isFoil`, y al tocar una carta permite **intercambiarla** o ajustar cantidad.
   - **Acciones 3D principales:**
     - `CrBeveledButton` dorado **"Probar Mazo"** -> abre `DeckPlaytesterScreen` (`GoldfishEngine`).
     - `CrBeveledButton` cyan **"Pull List"** -> muestra en qué Vitrina y bolsillo físico está cada carta del mazo (`DecksScreen` logic reutilizada).
   - **Tu Colección abajo:** Grilla/lista rápida de cartas en tus Vitrinas (filtradas por el juego del mazo) para equiparlas al mazo con 1 toque.
3. **Conectar `"Enviar a Mazo"` en `ProvisionalDeckScreen` (`lib/features/catalog/presentation/provisional_deck_screen.dart`):**
   - Habilitar el botón **Enviar a Mazo** (quitando el badge *"Próximamente"*): abre un selector de mazo compatible (o crea uno nuevo), llama a `decksProvider.notifier.addCard(...)`, y limpia solo las entradas enviadas de **Lista de Escaneo** (igual que **Enviar a Vitrina**).

---

### Fase 3: Localización (`l10n`), Pruebas y Contratos EGM

1. **Localización (`lib/l10n/app_{es,en,ja,pt}.arb` + `flutter gen-l10n`):**
   - Claves nuevas para `bgmOnLabel`, `bgmMutedLabel`, `avgCostLabel`, `testDeckButton`, `pullListButton`, `tapToEquipHint`, `selectTargetDeckTitle`, `createNewDeckButton`.
2. **Pruebas (`test/`):**
   - Unit test para `BgmController` (persistencia y toggle) y cálculo de coste promedio de mazo.
   - Widget tests verificando:
     - Pestaña **Mazos** activa con grilla de mazo, coste promedio, **Probar Mazo** (`GoldfishEngine`) y **Pull List**.
     - Toggle `BGM ON / MUTED` en `BinderHomeScreen`.
     - **Enviar a Mazo** habilitado en `ProvisionalDeckScreen` enviando cartas escaneadas a `decksProvider`.
3. **Contratos EGM (`README.md`):**
   - Actualizar `lib/core/services/README.md`, `lib/core/widgets/README.md`, `lib/features/binder/presentation/README.md`, `lib/features/catalog/presentation/README.md`.

---

## 3. Verificación Esperada

- `flutter analyze` con **0 issues**.
- `flutter test` con **100% de pruebas pasando** (incluyendo las 64 actuales + nuevas pruebas de Mazos, BGM y Enviar a Mazo).
- Instalación y prueba manual en **SM S928B** (`R5CX90W90CB`) validando pantalla completa inmersiva, fuente `CCBackbeat` en blanco, música de fondo con pausa al minimizar, y flujo completo de Mazos.
