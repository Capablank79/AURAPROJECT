# `lib/features/catalog/presentation/`

Card scanning, catalog search, scan staging, and deck building UI.

- `provisional_deck_screen.dart`: Unified **Lista de Escaneo** staging queue with Vault Ticker, Holo showcase carousel, and explicit **Enviar a Vitrina** / **Enviar a Mazo** destinations.
- `widgets/decks_tab_view.dart`: **Mazos** tab with 4 sub-views (**Constructor | Salud | Guías | Jugar**), delegating to `deck_guided_builder_view.dart`, `deck_role_drawer.dart`, `deck_health_view.dart`, `deck_guides_view.dart`, `deck_create_dialog.dart`, and `deck_playtester_screen.dart` (tappable battlefield + mana pool).
- `card_scanner_screen.dart`: Live optical OCR scanner with capture flash, haptic feedback, and floating capture toast.
