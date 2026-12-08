# Resumen de Cambios — Escáner, Lista de Escaneo y Vista Previa de Carta

> **Estado:** Cerrado temporalmente a la espera de pruebas en vivo con cámara física y eventuales reportes de bugs.  
> **Última verificación automatizada:** `flutter analyze` (`No issues found!`) · `flutter test` (`75/75` pruebas aprobadas) · `flutter build apk --release` (`132.4MB`, instalado con datos limpios vía `adb install -r` + `pm clear`).

---

## 1. Respaldo de Imágenes de Cartas (Scryfall CDN → Gatherer)
- **Problema:** `cards.scryfall.io` devolvía `403 Forbidden`, dejando cartas sin imagen en el escáner, resultados de búsqueda, carrusel y vista previa.
- **Solución:**
  - Widget reutilizable `AuraCardImage` (`lib/core/widgets/aura_card_image.dart`) con respaldo automático hacia Wizards Gatherer (`https://gatherer.wizards.com/Handlers/Image.ashx?multiverseid=...&type=card`) cuando la URL principal falla.
  - Extracción de `multiverseId` y `fallbackImageUrl` en [`CatalogMappers.fromScryfallCard`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/data/catalog_mappers.dart).
  - Integrado en el HUD del escáner (`scanner_ar_hud.dart`), resultados de búsqueda (`catalog_search_results.dart`), carrusel y lista de escaneo (`scan_list_carousel_tile.dart`, `scan_list_entry_tile.dart`), carta holográfica (`holo_foil_card_widget.dart`), [`CardPreviewScreen`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/presentation/card_preview_screen.dart) y [`_FullscreenCardViewer`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/binder/presentation/widgets/fullscreen_card_viewer.dart).

---

## 2. Rediseño de `CardPreviewScreen` (EGM + Ajustes de Uso)
Documentación de diseño asociada:
- [card-preview-egm.md](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/docs/designs/card-preview-egm.md)
- [consolidated_review_card_preview.md](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/docs/designs/consolidated_review_card_preview.md)
- [SITEMAP.md](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/docs/designs/SITEMAP.md)

Cambios implementados en [`CardPreviewScreen`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/presentation/card_preview_screen.dart):
1. **Carta siempre visible y fija arriba:**
   - La carta con efecto Foil giroscópico (`HolographicTiltWrapper` + `HoloFoilImageEffect` + `AuraCardImage`, y apertura en pantalla completa al tocarla), la barra rápida (`CardPreviewQuickBar`: Foil, Condición y Precio estimado) y el selector `SegmentedButton` (`Ficha` / `Editar`) permanecen fijos en la parte superior.
2. **Scroll vertical independiente solo en `Ficha` / `Editar`:**
   - El contenido debajo del `SegmentedButton` vive dentro de `Expanded(child: SingleChildScrollView(...))`, sin mover ni ocultar la carta al desplazarse.
3. **Eliminación completa de SLAB:**
   - Se removieron los campos `Certificadora (Slab)`, `Nota` y `N.º Cert.` de `CardPreviewEditPanel` y `ConfirmCardSelection` (`confirm_card_dialog.dart`, `catalog_save_helper.dart`, `online_search_results_list.dart`).
4. **Botón `Guardar cambios` condicional:**
   - En `bottomNavigationBar` se muestran botones ajustados con `Expanded` y elipsis en una línea (sin desbordamientos a `360x640`): `Guardar cambios` solo aparece cuando la pantalla se abre desde la Lista de Escaneo (`onDraftSavedAtIndex != null`), junto a la acción principal (`Agregar a vitrina` o `Iniciar sesión y guardar`).

---

## 3. Ficha Técnica Completa y en el Idioma Elegido
- **Conservación total de metadatos desde Scryfall hasta la Lista de Escaneo:**
  - [`CatalogMappers.fromScryfallCard`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/data/catalog_mappers.dart) extrae `lang`, `printedName`, `printedType` (`printed_type_line`), `printedText` (`printed_text`), `flavorText` (`flavor_text`), `manaCost`, `power`, `toughness`, `loyalty`, además de unir ambas caras mediante `_joinFaces` en cartas dobles.
  - [`DeckCardEntry`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/core/models/deck_model.dart), [`ProvisionalDeckController.addScannedCard`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/providers/provisional_deck_provider.dart) y [`DeckCardEntryCatalogX.toCatalogResult`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/data/catalog_repository.dart) preservan el mapa completo `metadata` para no perder los textos impresos oficiales al pasar por la Lista de Escaneo.
- **Localización automática de la ficha técnica:**
  - [`TcgTextTranslator`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/core/utils/tcg_text_translator.dart) añade `translateRarity` y `translateCardType` para localizar rareza y línea de tipos cuando una edición solo existe en inglés.
  - [`ItemMetadataCard`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/binder/presentation/widgets/item_metadata_card.dart) muestra **Coste de maná**, **Expansión**, **Tipo**, **Fuerza / Resistencia** (o **Lealtad**), **Rareza**, **Número**, **Ilustrador**, **Texto de reglas / habilidades** (priorizando `printedText` oficial de Wizards en el idioma elegido o traduciendo automáticamente en segundo plano con `fallbackTranslate` + `MlKitService.translateTextOffline`, manteniendo el botón `Ver texto original`) y **Texto de ambientación** (`flavorText` en cursiva).
  - [`_FullscreenCardViewer`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/binder/presentation/widgets/fullscreen_card_viewer.dart) también muestra el texto localizado + `flavorText` y usa `AuraCardImage`.
- **Etiquetas i18n añadidas en [`app_es.arb`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/l10n/app_es.arb) y [`app_en.arb`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/l10n/app_en.arb):**
  - `manaCostLabel`, `statsLabel`, `loyaltyLabel`, `artistLabel`, `flavorTextLabel`.

---

## 4. Título Completo en Barra Superior (Sin Recortes)
- [`TcgTextTranslator.splitDisplayCardName`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/core/utils/tcg_text_translator.dart) separa el nombre principal (`printedName` o traducido) del nombre original en inglés.
- [`CardPreviewScreen`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/catalog/presentation/card_preview_screen.dart) y [`_FullscreenCardViewer`](file:///C:/Users/JLLV/Desktop/PROYECTOAURA/lib/features/binder/presentation/widgets/fullscreen_card_viewer.dart) usan `titleSpacing: 0` en el `AppBar` para mostrar el nombre principal completo (hasta 2 líneas) y debajo el nombre original en texto secundario (`11px`).

---

## 5. Pendiente para Pruebas en Vivo (Siguiente Iteración)
- Probar con cámara física en condiciones reales de luz, reflejos y fundas (*sleeves*).
- Revisar casos límite en vivo (cartas dobles, tokens y ediciones antiguas) y corregir los bugs que aparezcan durante el uso real.
