# `lib/features/catalog/presentation/`

Card scanning, catalog search, scan staging, and deck building UI.

- `provisional_deck_screen.dart`: Unified **Lista de Escaneo** staging queue with Vault Ticker, Holo showcase carousel, and explicit **Enviar a Vitrina** / **Enviar a Mazo** destinations.
- `widgets/decks_tab_view.dart`: Clash-inspired **Mazos** tab with 4-column active deck grid, average cost badge, **Probar Mazo** (`DeckPlaytesterScreen`), **Pull List** (`deckInventoryMatchProvider`), and 1-tap equip from collection.
- `card_scanner_screen.dart`: Live optical OCR scanner with capture flash, haptic feedback, and floating capture toast.
