# AuraDeck (`lib/`) Blueprint

## System Overview
AuraDeck is a Flutter application organized with a feature-first architecture under `lib/`. Shared models, theming, localization providers, GoRouter navigation, and platform services live in `core/`, localized `.arb` catalogs and generated bindings live in `l10n/`, and vertical product capabilities live in `features/`.

## Local Interface & Invariants
- `main.dart:main` — Async entry point that initializes Flutter bindings, awaits `SharedPreferences.getInstance()`, overrides `sharedPreferencesProvider` in `ProviderScope`, and mounts `AuraDeckApp`.
- `app.dart:AuraDeckApp` — Root `ConsumerWidget` configuring `MaterialApp.router` with `AuraTheme.dark`, `appLocaleProvider`, `appRouterProvider`, `AppLocalizations.supportedLocales`, and `AppLocalizations.delegate`.
- **Invariants**:
  - `main.dart:main` must override `sharedPreferencesProvider` before `AuraDeckApp` builds, otherwise reading `sharedPreferencesProvider` throws `UnimplementedError`.
  - `app.dart:AuraDeckApp` enforces dark mode (`AuraTheme.dark`), disables the debug banner (`debugShowCheckedModeBanner: false`), and resolves app title via `AppLocalizations.of(context).appTitle`.
- **Side Effects**:
  - `main.dart:main` initializes `WidgetsFlutterBinding` and reads `SharedPreferences.getInstance()` from disk before calling `runApp`.

## Subdirectories & System Boundaries
- `core`: [./core/README.md](./core/README.md) - Shared collection registries, constants, currency conversion, immutable domain models, Riverpod app providers, GoRouter configuration, abstract/mock/ML Kit services, theme, utils, and shared widgets.
- `features`: [./features/README.md](./features/README.md) - Feature-first modules (`auth`, `binder`, `catalog`, `grader`, `onboarding`, `profile`).
- `l10n`: [./l10n/README.md](./l10n/README.md) - Localization `.arb` catalogs (`en`, `es`, `ja`, `pt`) and generated `AppLocalizations` bindings.

## Global Invariants
- **Repository Decoupling**: Presentation and provider layers depend on abstract repository/service interfaces (`AuthRepository`, `BinderRepository`, `ReportRepository`, `CatalogRepository`, `DeckRepository`, `CardStrategyRepository`, `BillingService`, `MediaStorageService`, `MlKitService`).
- **Physical Verification Boundary**: `ItemModel.isPhysicallyVerified` gates `PortfolioValuation`, `deckInventoryMatchProvider`, `QrPosterSheet` valuation, and public trade status (unverified items remain `ItemTradeStatus.wishlistApi`).
- **Localization Discipline**: Supported locales are strictly `en`, `es`, `ja`, and `pt` (`AppConstants.supportedLanguageCodes` / `AppLocalizations.supportedLocales`).

## Global Side Effects
- **Local Persistence**: `SharedPreferences` stores locale, country, currency, exchange-rate cache, onboarding completion, daily grader quota, scan history, scan queue, and provisional guest deck state.
- **Network & Device APIs**: `HttpCatalogRepository` queries TCGdex, Scryfall, and YGOPRODeck over HTTPS; `ExchangeRateService` fetches USD rates from `open.er-api.com`; `DeviceMlKitService` / `CardScannerScreen` / `HolographicTiltWrapper` access camera, ML Kit OCR/translation, and `sensors_plus` accelerometer streams.

## System Verification
- Run: `flutter test`
