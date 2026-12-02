# AuraDeck — Handoff de Contexto para Continuar en Otra Máquina

* **Fecha:** 2026-12-02
* **Repositorio:** `https://github.com/Capablank79/AURAPROJECT.git` (`main`)
* **Estado de pruebas al corte:** `flutter analyze` (0 issues) · `flutter test` (65/65 passing)

---

## 1. Qué ya está implementado y funcionando

1. **Colección / Vitrinas & Lista de Escaneo ([`coleccion-lista-escaneo.md`](designs/coleccion-lista-escaneo.md)):**
   - Dos pestañas superiores en `BinderHomeScreen` (**Colección** | **Mazos**).
   - **PreGrader** (`AppConstants.preGraderEnabled = false`) bloqueado tras un Pro Teaser en `pre_grader_teaser_sheet.dart` y redirección `/grader -> /home`.
   - **Lista de Escaneo** unificada (`provisional_deck_provider.dart` + `provisional_deck_screen.dart`):
     - Invitados desde `/auth` entran directo a la cámara (`/provisional-deck?autostart=1`).
     - Feedback en vivo al capturar carta (flash dorado, háptica y toast flotante en `card_scanner_screen.dart`).
     - Vault Ticker animado, carrusel foil y banner de "Botín en juego" (`scan_list_vault_widgets.dart`).
     - Envío explícito a **Vitrina** (`computeFreeSlots` en `binder_slot_helper.dart`) o a **Mazo** (`decksProvider`).
   - **Crear Vitrina** unificado en 1 paso (`CreateBinderForm` en `create_binder_sheet.dart`, compartido con `onboarding_screen.dart`), sin el paso redundante de familia, con cuadrícula **`2x2` por defecto** y validación estricta del límite freemium (1 vitrina gratis de 360 espacios).
   - **Radar AuraDeck** (`vault_radar_carousel.dart`, `height: 148`) en Vitrinas reemplazando el bloque de Aura Pro; barra inferior limpia (`Vitrinas | Escanear | Perfil`).

2. **Identidad Inmersiva, Fuente `CCBackbeat`, BGM y base de Mazos ([`clash-ui-mazos-inmersivo.md`](designs/clash-ui-mazos-inmersivo.md)):**
   - Pantalla completa inmersiva (`SystemUiMode.immersiveSticky` en `lib/main.dart`).
   - Fuente `CCBackbeat` (`assets/fonts/sc_ccbackbeatregular.ttf`) + widgets 3D (`CrOutlinedText`, `CrBeveledButton`, `CrManaBadge` en `cr_vault_widgets.dart`).
   - Música ambiental loop (`assets/audio/vault_bgm.wav`) en `audio_bgm_service.dart` con toggle `BGM ON / MUTED` en `BinderHomeScreen`.
   - Pestaña **Mazos** activa (`decks_tab_view.dart`) con grilla 4×2, coste promedio, **Probar Mazo** (`DeckPlaytesterScreen`) y **Lista de Extracción** (`deckInventoryMatchProvider`).

---

## 2. Próximo Paso Acordado (Donde Quedamos)

El usuario revisó el análisis de **edhoptimizer.com** y aprobó crear el **diseño EGM para la evolución completa de `Mazos`**, tomando como referencia visual y funcional el mockup interactivo:

- **Mockup de referencia:** [`docs/mockups/auradeck_mazos_full_mockup.html`](mockups/auradeck_mazos_full_mockup.html)

### Alcance aprobado para el documento EGM de `Mazos`:
1. **Constructor Guiado multi-formato (*"Cuántas te faltan"*):**
   - **Commander / EDH (100):** Comandante + Tema + metas por rol (`Tierras`, `Ramp`, `Robo`, `Interacción`, `Sinergia`).
   - **Torneo Clásico (60 + 15 Sideboard):** `Standard`, `Modern`, `Pioneer`, `Pauper`, `Legacy` con arquetipos (*Aggro*, *Midrange*, *Control*, *Combo*) y límite de 4 copias.
   - **Pokémon TCG (60)** y **Yu-Gi-Oh! (40 + 15)**.
   - Sugerencias concretas priorizando primero **cartas que ya están en tus Vitrinas**, y luego catálogo online.
2. **Mini-panel de Salud del Mazo + Curva de Maná + Importar Lista:**
   - Curva de coste (`0` a `6+`), balance Tierras/Hechizos, `%` en bóveda + costo faltante por comprar, y botón **Importar** (Moxfield/Texto via `importLines`).
3. **Jugar (Goldfish Visual de Mesa):**
   - Evolucionar `DeckPlaytesterScreen` para bajar tierras, girarlas para sumar maná, jugar cartas de la mano al campo y avanzar turnos.
4. **Guía, Combos (Aura Pro) & Lista de Extracción Física (Pull List).**

---

## 3. Prompt sugerido para iniciar en la otra máquina

> *"Lee `GEMINI.md`, `docs/HANDOFF.md` y `docs/mockups/auradeck_mazos_full_mockup.html`. Continuemos generando el documento de diseño EGM para Mazos y luego ejecutemos `egm-review` antes de implementar."*
