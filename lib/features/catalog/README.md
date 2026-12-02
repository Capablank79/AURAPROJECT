# Catalog Feature

## Overview
Feature module encapsulating card catalog search (TCGdex, Scryfall, YGOPRODeck), live OCR/dHash card scanning, physical item photo upload, deck building, and solo goldfish playtesting.

## Subdirectories & Boundaries
- `data`: [`./data/README.md`](./data/README.md) - HTTP catalog repository, API mappers, debounced search, mock strategy/deck repositories, and repository interfaces.
- `domain`: [`./domain/README.md`](./domain/README.md) - Pure `GoldfishEngine` and `GoldfishState` for solo deck playtesting and draw probabilities.
- `models`: [`./models/README.md`](./models/README.md) - `ScanHistoryEntry` model for persisted scan history and offline translations.
- `presentation`: [`./presentation/README.md`](./presentation/README.md) - Catalog, scanner, deck builder, playtester, and provisional deck screens plus reusable widgets.
- `providers`: [`./providers/README.md`](./providers/README.md) - Riverpod providers for catalog services, decks, inventory matching, provisional deck staging, scan history, and scan queue.
