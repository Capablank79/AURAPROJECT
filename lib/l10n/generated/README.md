# Generated Localizations (`lib/l10n/generated`)

## Overview
Flutter `gen-l10n` generated localization bindings for **AuraDeck**. This package provides the abstract `AppLocalizations` contract, the `LocalizationsDelegate` integration, locale lookup logic, and concrete per-locale implementations for English (`en`), Spanish (`es`), Japanese (`ja`), and Portuguese (`pt`), generated from the parent `.arb` message catalogs.

## Interface
- `[app_localizations.dart:AppLocalizations]` — Abstract base class exposing `localeName`, `AppLocalizations.of(BuildContext context)`, `AppLocalizations.delegate`, `AppLocalizations.localizationsDelegates`, `AppLocalizations.supportedLocales`, and all localized string getters and parameterized message methods (onboarding, navigation, showcases/binders, item details/foil/gyroscope, catalog search/scanner, auth/plans, technical sheet/offline translation/WebP summary, Aura AI, decks/goldfish simulator, Space Store/Space Bank, trade/slab/ROI, pre-grader, batch scanner, and trash bin).
- `[app_localizations.dart:lookupAppLocalizations]` — `AppLocalizations lookupAppLocalizations(Locale locale)` factory function resolving `Locale` to its concrete `AppLocalizations` implementation.
- `[app_localizations.dart:_AppLocalizationsDelegate]` — Private `LocalizationsDelegate<AppLocalizations>` exposed via `AppLocalizations.delegate` (`isSupported`, `load`, `shouldReload`).
- `[app_localizations_en.dart:AppLocalizationsEn]` — Concrete `AppLocalizations` implementation for `'en'`.
- `[app_localizations_es.dart:AppLocalizationsEs]` — Concrete `AppLocalizations` implementation for `'es'`.
- `[app_localizations_ja.dart:AppLocalizationsJa]` — Concrete `AppLocalizations` implementation for `'ja'`.
- `[app_localizations_pt.dart:AppLocalizationsPt]` — Concrete `AppLocalizations` implementation for `'pt'`.

## Invariants
- `[app_localizations.dart:AppLocalizations.AppLocalizations]` canonicalizes the constructor `locale` string via `intl.Intl.canonicalizedLocale(locale.toString())` into `localeName`.
- `[app_localizations.dart:AppLocalizations.of]` asserts non-null `Localizations.of<AppLocalizations>(context, AppLocalizations)!`, requiring `AppLocalizations` to be mounted in the widget tree.
- `[app_localizations.dart:AppLocalizations.supportedLocales]` restricts compile-time supported locales to `Locale('en')`, `Locale('es')`, `Locale('ja')`, and `Locale('pt')`.
- `[app_localizations.dart:_AppLocalizationsDelegate]` supports only `languageCode` in `['en', 'es', 'ja', 'pt']`, loads synchronously via `SynchronousFuture<AppLocalizations>`, and returns `false` from `shouldReload`.
- `[app_localizations.dart:lookupAppLocalizations]` maps `locale.languageCode` (`'en'`, `'es'`, `'ja'`, `'pt'`) to `AppLocalizationsEn`, `AppLocalizationsEs`, `AppLocalizationsJa`, and `AppLocalizationsPt` respectively, and throws `FlutterError` for any unsupported locale.

## Side Effects
- None.

## Verification
- Run: `flutter test`
