# Diseño EGM: Rediseño Bóveda de «Vista Previa y Ficha de Carta» (`CardPreviewScreen`)

- **Estado:** Propuesto (Revisión EGM)
- **Fecha:** 2026-12-07
- **Ámbito:** `CardPreviewScreen` (`lib/features/catalog/presentation/card_preview_screen.dart`), `CardPreviewEditPanel` (`lib/features/catalog/presentation/widgets/card_preview_edit_panel.dart`), `DeckCardEntry` (`lib/core/models/deck_model.dart`), `ProvisionalDeckController` (`lib/features/catalog/providers/provisional_deck_provider.dart`), e integración desde `ScanListActions` (`openProvisionalEntryPreview`).

---

## 1. Diagnóstico Actual (Auditoría de Código)

1. **Scroll único largo que separa el arte de la edición (`card_preview_screen.dart:219-260`):**
   - `CardPreviewScreen` apila en un único `ListView`: `ItemDetailHero` (~360 px) + `ItemMetadataCard` (~260 px) + `CardPreviewEditPanel` (~380 px).
   - Para editar **Foil**, **Condición**, **Estado comercial** o **Slab**, el usuario debe desplazarse hasta el fondo y pierde de vista la carta (`ItemDetailHero`), impidiendo apreciar en vivo el reflejo holográfico al activar `Foil`.

2. **Ficha técnica incompleta al abrir desde Lista de Escaneo (`deck_model.dart`, `provisional_deck_provider.dart:117-166`):**
   - `DeckCardEntry` no persiste `cardType` (`type_line`), `rarity` ni `oracleText` cuando `addScannedCard(card)` guarda una carta escaneada.
   - Al abrir esa carta desde el carrusel o la lista de `Lista de Escaneo`, `ItemMetadataCard` muestra únicamente precio, expansión y código/número, sin reglas (`oracleText`), tipo ni rareza (a diferencia de cuando se abre desde búsqueda de catálogo o desde una vitrina).

3. **Sin navegación `< / >` entre cartas de Lista de Escaneo:**
   - Al revisar varias cartas escaneadas desde el carrusel o la lista, el usuario debe regresar a `ProvisionalDeckScreen` y tocar la siguiente carta una por una.

4. **Deuda de tamaño (`GEMINI.md <= 200` líneas):**
   - `card_preview_screen.dart` tiene **300 líneas** (supera el tope de 150–200 líneas).

---

## 2. Propuesta de Diseño e Implementación

### 2.1. Escenario Bóveda Compacto + Acciones Rápidas + Pestañas (`Ficha` / `Editar`)
Alinear `CardPreviewScreen` con la estética probada en `ItemDetailScreen` (`detalle-carta-vitrina-egm.md`):
- **Parte superior:** `ItemDetailHero` con reflejo Foil giroscópico/táctil en vivo.
- **Fila de KPIs / Acciones rápidas (1 toque debajo del Hero):**
  - Toggle pill instantáneo **Foil / Normal** (`_isFoil`, actualiza en vivo el halo dorado y el brillo del `ItemDetailHero` sin scrollear).
  - Selector rápido de **Condición** (`NM` / `LP` / `MP` / `HP` / `SEALED`) en `ChoiceChip` compacto o dropdown inline.
  - Badge de **Precio estimado** en `solarGold` (`formatUsd`).
- **Pestañas limpias (`DefaultTabController(length: 2)`):**
  - **Pestaña 1 (`l10n.itemSheetTabLabel` = `"Ficha"`):** `ItemMetadataCard` completo (precio, expansión, tipo, rareza, número, texto de reglas + traducción offline).
  - **Pestaña 2 (`l10n.itemEditTabLabel` = `"Editar"`):** `CardPreviewEditPanel` (precio estimado, costo de compra, estado comercial, certificadora/slab, notas).
- **CTA fijo inferior (`SafeArea`):**
  - Autenticado / desde Vitrina: `l10n.addToShowcaseButton` (`"Agregar a vitrina"`).
  - Invitado desde Lista de Escaneo: `l10n.saveDeckToAccountButton` (`"Iniciar sesión y guardar"`) -> `/auth`.

### 2.2. Enriquecimiento Completo de `DeckCardEntry`
- Añadir campos opcionales serializables a `DeckCardEntry` (`lib/core/models/deck_model.dart`): `String? cardType`, `String? rarity`, `String? oracleText`.
- Guardarlos en `ProvisionalDeckController.addScannedCard` desde `card.metadata['type']`, `card.metadata['rarity']`, `card.metadata['oracleText']`.
- Mapearlos en `DeckCardEntryCatalogX.toCatalogResult` (`lib/features/catalog/data/catalog_repository.dart`) para que `ItemMetadataCard` muestre **toda la ficha técnica + botón de traducción offline** al abrir desde Lista de Escaneo.

### 2.3. Navegación `< / >` desde Lista de Escaneo
- Permitir pasar opcionalmente `List<CatalogResult>? gallery` + `int initialIndex = 0` a `CardPreviewScreen` (sin romper llamadas actuales de 1 sola carta).
- Cuando `gallery != null && gallery!.length > 1`, mostrar botones `<` / `>` (`previousCardTooltip` / `nextCardTooltip`) en el `AppBar` para recorrer las cartas escaneadas sin volver atrás (reseteando el estado del editor al cambiar de carta o guardando borrador por índice).

### 2.4. Modularización (`<= 200` líneas por archivo)
- `lib/features/catalog/presentation/card_preview_screen.dart` (~175 líneas): estado, navegación `< / >`, layout con `TabBar` y CTA inferior.
- `lib/features/catalog/presentation/widgets/card_preview_quick_bar.dart` (~95 líneas): barra de acciones rápidas (Foil 1-tap + Condición + Precio) debajo del Hero.
- `lib/features/catalog/presentation/widgets/card_preview_edit_panel.dart` (~155 líneas): formulario completo de edición avanzada.

---

## 3. Impacto en Pruebas Existentes
- `test/widget_test.dart:382-386` (`catalog search opens condition and foil confirmation dialog before adding`): ahora el toggle Foil rápido está visible arriba sin necesidad de scrollear hasta el final (o revisar si busca el texto exacto `¿Es versión Foil / Holográfica?` que vive en la pestaña `Editar` vs el chip rápido `Foil`).
- Añadir test en `test/vault_upgrades_test.dart` verificando:
  1. `DeckCardEntry` preserva `cardType`, `rarity`, `oracleText` desde `addScannedCard` hasta `CardPreviewScreen`.
  2. Navegación `< / >` en `CardPreviewScreen` cuando se abre desde `ProvisionalDeckScreen` con múltiples cartas.
