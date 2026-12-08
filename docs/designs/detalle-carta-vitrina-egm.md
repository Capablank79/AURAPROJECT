# Detalle de Carta en Vitrina (`ItemDetailScreen`): Rediseño Visual Bóveda, Acciones Rápidas y Modularización EGM

* **Author:** Capablank79
* **Status:** Implemented
* **Date:** 2026-12-07

---

## Overview

Al presionar una carta dentro de una **Vitrina** (`BinderDetailScreen`), se abre [`ItemDetailScreen`](../../lib/features/binder/presentation/item_detail_screen.dart). Actualmente esta pantalla presenta un layout plano (`ListView` lineal), chips duplicados con la ficha técnica, acciones clave (como alternar **Foil** o **Enviar a Mazo**) ocultas en la tercera pestaña, un botón de **PreGrader** roto que redirige a `/home`, y **599 líneas** en un solo archivo.

Este diseño EGM transforma `ItemDetailScreen` en una **experiencia de bóveda de lujo** coherente con `AuraColors` y `CrVaultWidgets`, sin romper el flujo Frontend-First.

---

## The Problem

1. **Presentación plana y duplicación de información:**
   * `HolographicItemCard` aparece sin escenario/iluminación contextual y seguida de 5–6 `_DetailChip` genéricos que duplican el precio y estado ya mostrados en `ItemMetadataCard`.
2. **Acciones frecuentes escondidas en la 3ª pestaña:**
   * Activar/desactivar **Foil**, cambiar el estado (*Colección / Cambio / Venta*) o **Enviar a Mazo** obliga a cambiar a `tabShowcaseLabel` (`_activeTab == 2`), hacer scroll y pulsar guardar.
3. **Sin navegación entre cartas de la Vitrina:**
   * Para revisar varias cartas seguidas dentro de una vitrina, el usuario debe salir a `BinderDetailScreen` y entrar carta por carta.
4. **Botón `PreGrader` roto cuando `preGraderEnabled == false`:**
   * En [`ItemDetailScreen`](../../lib/features/binder/presentation/item_detail_screen.dart#L268-L270), pulsar `onPreGrade` navega a `/grader`, cuya ruta redirige silenciosamente a `/home` (`AppConstants.preGraderEnabled = false`).
5. **Deuda técnica (`GEMINI.md` <= 200 líneas/archivo):**
   * `item_detail_screen.dart` tiene **599 líneas** mezclando carga de Riverpod, cabecera, formulario de edición, escaneo de verificación, papelera y reporte público.

---

## Goals

* **Escenario Hero de Bóveda (`ItemDetailHero`):** Halo radial dinámico detrás de `HolographicItemCard` según estado (`solarGold` para Foil/Mítica, `manaCyan` para Rara/Cambio, `psychicMagenta` para Sin verificar), con título localizado (`TcgTextTranslator.displayCardName`) y 3 mini-KPIs compactos (*Valor / ROI*, *Edición / Rareza*, *Estado*).
* **Barra de Acciones Rápidas (1 toque, cuando `!publicView`):**
  * **Foil ON/OFF** (actualiza `isFoil` + `estimatedPrice` desde `metadata['priceFoil']`/`priceNormal` inmediatamente en `BinderRepository.updateItem`).
  * **Estado rápido** (*Colección / Cambio / Venta*, deshabilitado si `!isPhysicallyVerified`).
  * **Enviar a Mazo** (`showDeckPickerSheet`).
  * **Verificar con Escáner** (si `!isPhysicallyVerified`, directo en la barra).
* **Navegación `< Anterior | Siguiente >` dentro de la Vitrina:**
  * Leer `binderItemsProvider(binderId)` (ordenado por `positionIndex`) para permitir recorrer las cartas de la vitrina directamente desde el `AppBar` con `context.pushReplacement` (o estado local).
* **Arreglar `onPreGrade`:**
  * Si `!AppConstants.preGraderEnabled`, abrir `showPreGraderTeaserSheet(context)` en lugar de navegar a `/grader`.
* **Modularización (`<= 200` líneas/archivo):**
  * Dividir `item_detail_screen.dart` en `item_detail_screen.dart`, `widgets/item_detail_hero.dart` y `widgets/item_detail_actions_bar.dart`.

## Non-Goals

* Cambiar la lógica interna de `HolographicItemCard`, `AuraAiStrategyTab` o `ItemMetadataCard` (solo consumirlos en el nuevo layout).
* Integración con backend Supabase o R2 (diferido a Fase 2).

---

## Detailed Implementation Plan

### Phase 1: Componentes Modulares Hero y Acciones Rápidas
1. **`[Create]` `lib/features/binder/presentation/widgets/item_detail_hero.dart` (< 170 líneas):**
   * `ItemDetailHero` (`ConsumerWidget`): renderiza el escenario radial de bóveda detrás de `HolographicItemCard`, banner de verificación si `!item.isPhysicallyVerified`, título localizado (`TcgTextTranslator.displayCardName`) y fila de 3 tarjetas KPI (*Valor/ROI*, *Edición & #*, *Estado*).
2. **`[Create]` `lib/features/binder/presentation/widgets/item_detail_actions_bar.dart` (< 140 líneas):**
   * `ItemDetailActionsBar` (`StatelessWidget`): fila compacta de acciones táctiles de 1 toque (**Foil**, **Estado**, **A Mazo**) cuando `!publicView`.

### Phase 2: Refactorización de `ItemDetailScreen`, Navegación y `PreGrader` Teaser
3. **`[Modify]` `lib/features/binder/presentation/item_detail_screen.dart` (< 190 líneas):**
   * Añadir botones `<` / `>` en el `AppBar` usando `binderItemsProvider(binderId)` para navegar entre cartas adyacentes de la vitrina.
   * Integrar `ItemDetailHero` + `ItemDetailActionsBar` + pestañas (`Ficha | Aura AI | Editar`).
   * Conectar el toggle rápido de **Foil** para guardar al instante (`updateItem` + invalidación de providers) manteniendo sincronizado `ItemShowcaseControls`.
   * Reemplazar `context.push('/grader?...')` por `AppConstants.preGraderEnabled ? context.push(...) : showPreGraderTeaserSheet(context)`.

### Phase 3: Localización, Contratos EGM y Tests
4. **`[Modify]` `lib/l10n/app_{es,en,ja,pt}.arb` + `flutter gen-l10n`:**
   * Claves para `previousCardTooltip`, `nextCardTooltip`, `itemKpiEdition`, `itemKpiStatus`, `itemEditTabLabel`.
5. **`[Modify]` `test/widget_test.dart`:**
   * Verificar toggle rápido de Foil en `ItemDetailScreen`, navegación `< / >`, `PreGraderTeaserSheet` al pulsar PreGrader, y layout `360x640` sin overflow.
6. **`[Modify]` `lib/features/binder/presentation/README.md` y `lib/features/binder/presentation/widgets/README.md`.**
