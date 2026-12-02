# Core

## Overview
The `lib/core` directory groups AuraDeck's shared domain models, static registries, global constants, currency utilities, Riverpod providers, GoRouter configuration, abstract and device/mock services, Material 3 dark theme, image/translation utilities, and reusable presentation widgets.

## Subdirectories & Boundaries
- Collections: [./collections/README.md](./collections/README.md) - Static registry of supported card and object collection specs (`CollectionRegistry`, `CollectionSpec`, `CollectionFamily`, `CatalogProvider`) and localization helpers (`CollectionL10n`).
- Constants: [./constants/README.md](./constants/README.md) - Compile-time API endpoints, binder slot capacities, debouncing/timeouts, and supported language codes (`ApiConstants`, `AppConstants`).
- Currency: [./currency/README.md](./currency/README.md) - Currency/country metadata and fallback USD rates (`CurrencyRegistry`), USD conversion/formatting (`CurrencyFormatter`), and `SharedPreferences`-cached HTTP exchange-rate fetching (`ExchangeRateService`).
- Models: [./models/README.md](./models/README.md) - Immutable value models with JSON serialization and `copyWith` for binders (`BinderModel`), decks (`DeckModel`, `DeckCardEntry`), items (`ItemModel`, `TrashedItemRecord`), profiles (`ProfileModel`), and reports (`ReportModel`).
- Providers: [./providers/README.md](./providers/README.md) - Riverpod providers and `SharedPreferences`-backed `StateNotifier` controllers for locale, country, currency, exchange rates, and USD formatting.
- Router: [./router/README.md](./router/README.md) - `appRouterProvider` (`GoRouter`) configuring authenticated, onboarding, and public showcase routes with auth-state redirection.
- Services: [./services/README.md](./services/README.md) - Abstract service interfaces and mock, no-op, or ML Kit implementations for billing (`BillingService`), WebP media storage (`MediaStorageService`), OCR title/card scanning (`CardTextExtractorService`, `MlKitService`), and offline translation.
- Theme: [./theme/README.md](./theme/README.md) - Official `AuraColors` palette constants and Material 3 dark `AuraTheme.dark`.
- Utils: [./utils/README.md](./utils/README.md) - Y-plane perceptual hashing and foil/candidate scoring (`CardArtHasher`), WebP image compression (`AuraImageCompressor`), and TCG token masking and fallback translation (`TcgTextTranslator`).
- Widgets: [./widgets/README.md](./widgets/README.md) - Stateless presentation widgets for bottom navigation (`AuraBottomBar`), brand/placeholder visuals (`AuraSigilLogo`, `AuraWordmark`, `AuraBackdrop`, `AuraCardCrestPlaceholder`), and collection selectors (`CollectionFamilySelector`, `CollectionSpecSelector`).
