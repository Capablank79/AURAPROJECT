# Purga a 100% Magic: The Gathering y Catálogo Scryfall Completo

* **Author:** Capablank79
* **Status:** Implemented
* **Date:** 2026-12-06

---

## 1. Decisión Estratégica y Motivación

**AuraDeck** pasa a enfocarse **exclusivamente en Magic: The Gathering (MTG)**.

En lugar de mantener una única aplicación genérica con múltiples motores de reglas, APIs dispares y selectores de juego en cada flujo, se adopta una estrategia de **apps especializadas sobre un núcleo reutilizable**:

1. **AuraDeck Magic (este repositorio):** Vitrinas + Escáner OCR + Constructor de Mazos + Goldfish de mesa, impulsados al 100% por **Scryfall**.
2. **AuraDeck Pokémon (futura réplica):** Reutilizará el núcleo de Vitrinas, Lista de Escaneo, Bóveda y Backend (Supabase/R2) conectando `TCGdex` y reglas propias de Pokémon TCG.
3. **AuraVault / Colecciones (futura réplica):** Reutilizará el sistema de Vitrinas con subida de fotos propias en WebP y perfil público para coleccionables físicos (figuras, cómics, vinilos, etc.).

### Beneficios inmediatos en esta app
* **Escáner y OCR más rápidos y fiables:** Un solo formato de carta, código de set y número de coleccionista para parsear.
* **Scryfall al 100%:** Todas las expansiones, artes alternativos (`unique=prints`), precios `normal`/`foil`, cartas de doble cara y legalidades en una sola API.
* **Constructor de Mazos y Goldfish sin compromisos:** Solo formatos MTG (`Commander 100`, `Standard`, `Modern`, `Pioneer`, `Pauper`, `Legacy 60+15`), eliminando adaptaciones forzadas para energía o Extra Deck.
* **UX sin fricción:** Se eliminan los selectores de juego/colección en onboarding, creación de vitrinas, escáner, búsqueda y creación de mazos.

---

## 2. Alcance de la Purga (Qué se elimina y qué se conserva)

### A. Eliminación de otros TCGs y colecciones físicas
* **Catálogo y Red:**
  * Eliminar soporte de `TCGdex` (Pokémon) y `YGOPRODeck` (Yu-Gi-Oh!) en:
    * [`lib/core/constants/api_constants.dart`](../../lib/core/constants/api_constants.dart)
    * [`lib/features/catalog/data/http_catalog_repository.dart`](../../lib/features/catalog/data/http_catalog_repository.dart)
    * [`lib/features/catalog/data/catalog_mappers.dart`](../../lib/features/catalog/data/catalog_mappers.dart)
* **Registro de Colecciones y Modelos:**
  * Simplificar [`lib/core/collections/collection_registry.dart`](../../lib/core/collections/collection_registry.dart) y [`lib/core/models/item_model.dart`](../../lib/core/models/item_model.dart) para operar únicamente con Magic (`magic` / `scryfall`), manteniendo compatibilidad de lectura si existen datos mock o persistidos previos.
* **Mazos (`DeckBlueprintRegistry`):**
  * Eliminar `pokemon60` y `yugioh40` (y sus roles exclusivos `pokemon`, `trainer`, `energy`, `monster`, `spell`, `trap`, `extra`) en:
    * [`lib/features/catalog/domain/deck_blueprint.dart`](../../lib/features/catalog/domain/deck_blueprint.dart)
    * [`lib/features/catalog/presentation/widgets/deck_create_dialog.dart`](../../lib/features/catalog/presentation/widgets/deck_create_dialog.dart)
    * [`lib/features/catalog/presentation/widgets/deck_role_drawer.dart`](../../lib/features/catalog/presentation/widgets/deck_role_drawer.dart)
    * [`lib/features/catalog/presentation/widgets/deck_role_l10n.dart`](../../lib/features/catalog/presentation/widgets/deck_role_l10n.dart)
* **UI, Lista de Escaneo y Vitrinas:**
  * Quitar selectores de tipo de juego/colección en creación de vitrinas, [`lib/features/catalog/presentation/provisional_deck_screen.dart`](../../lib/features/catalog/presentation/provisional_deck_screen.dart), [`lib/features/catalog/providers/provisional_deck_provider.dart`](../../lib/features/catalog/providers/provisional_deck_provider.dart), [`lib/features/binder/presentation/widgets/collection_quick_search_view.dart`](../../lib/features/binder/presentation/widgets/collection_quick_search_view.dart) y [`lib/features/binder/presentation/item_detail_screen.dart`](../../lib/features/binder/presentation/item_detail_screen.dart).
  * Limpiar datos mock no-Magic en [`lib/features/binder/data/mock_binder_repository.dart`](../../lib/features/binder/data/mock_binder_repository.dart).
* **Documentación y Localización:**
  * Actualizar [`GEMINI.md`](../../GEMINI.md) para reflejar el enfoque exclusivo en Magic: The Gathering.
  * Limpiar claves `l10n` obsoletas en `lib/l10n/app_{es,en,ja,pt}.arb` y regenerar con `flutter gen-l10n`.
  * Actualizar o retirar tests específicos de Pokémon/Yu-Gi-Oh! en `test/`.

### B. Mejora obligatoria en Scryfall (Todas las expansiones y diseños)
Junto con la purga, se corrigen las brechas pendientes para que **siempre** se obtengan todas las expansiones y diseños de cada carta, tanto para **Vitrina** como para **Mazos**:

1. **Búsqueda manual (Vitrina y Constructor de Mazos):**
   * Activar `unique: 'prints'` en `_searchMagic` (o añadir un flujo de expansión de ediciones por carta) para que al buscar una carta se puedan elegir todas sus expansiones y artes alternativos, no solo una edición agrupada.
2. **Escáner (`_resolveMagicScan` + `ScannerDetectedArHud`):**
   * Cuando `cardLanguage != 'en'` (p. ej. `es`), combinar o complementar con `lang:en` para no perder promos, *Secret Lair* o expansiones que nunca se imprimieron en español.
   * Soportar paginación (`has_more` / `next_page`) en Scryfall y ampliar o paginar el límite visual actual de `30` chips en [`lib/features/catalog/presentation/widgets/scanner_ar_hud.dart`](../../lib/features/catalog/presentation/widgets/scanner_ar_hud.dart) para cartas muy reimpresas.

---

## 3. Fases de Ejecución Propuestas

1. **Fase 1 — Purga de Modelos, Repositorios y Dominio:** Limpiar `CollectionRegistry`, `HttpCatalogRepository`, `CatalogMappers`, `DeckBlueprintRegistry` y `MockBinderRepository`.
2. **Fase 2 — Purga de UI y Flujos:** Simplificar Onboarding, Vitrinas, Escáner, Lista de Escaneo y Mazos para eliminar selectores de juego.
3. **Fase 3 — Scryfall Completo (Todas las expansiones y diseños):** Aplicar `unique: 'prints'`, fallback `lang:en` y paginación en Escáner, Vitrina y Mazos.
4. **Fase 4 — `l10n`, `GEMINI.md`, Contratos EGM y Tests:** Regenerar traducciones, actualizar contratos y verificar `flutter analyze` + `flutter test`.
