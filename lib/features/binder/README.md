# binder

## Overview
Feature module implementing collectible binder management, paginated pocket grids, gyroscope-driven holographic foil rendering, item inspection, and portfolio valuation.

## Subdirectories & Boundaries
- Data: [./data/README.md](./data/README.md) - Repository contracts (`BinderRepository`) and in-memory `MockBinderRepository` implementation for binders, items, trash, and profiles.
- Presentation: [./presentation/README.md](./presentation/README.md) - Screens (`BinderHomeScreen`, `BinderDetailScreen`, `ItemDetailScreen`) and reusable pocket grid, foil shader, metadata, and modal sheet widgets.
- Providers: [./providers/README.md](./providers/README.md) - Riverpod dependency injection, grid layout helpers, and `PortfolioValuation` aggregation.
