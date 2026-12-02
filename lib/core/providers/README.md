# Providers

## Overview
The `lib/core/providers` module defines Riverpod providers, preference key constants, and `StateNotifier` controllers backed by `SharedPreferences` to manage app locale, selected country, preferred currency, exchange rates, and USD formatting.

## Interface
- `app_providers.dart:localePreferenceKey`: `const String` (`'preferred_language'`).
- `app_providers.dart:onboardingCompleteKey`: `const String` (`'onboarding_complete'`).
- `app_providers.dart:countryPreferenceKey`: `const String` (`'selected_country_code'`).
- `app_providers.dart:currencyPreferenceKey`: `const String` (`'preferred_currency_code'`).
- `app_providers.dart:sharedPreferencesProvider`: `Provider<SharedPreferences>`.
- `app_providers.dart:appLocaleProvider`: `StateNotifierProvider<AppLocaleController, Locale>`.
- `app_providers.dart:AppLocaleController`: `StateNotifier<Locale>` with constructor `AppLocaleController(SharedPreferences, Locale)` and `Future<void> setLocale(Locale)`.
- `app_providers.dart:selectedCountryProvider`: `StateNotifierProvider<SelectedCountryController, String?>`.
- `app_providers.dart:SelectedCountryController`: `StateNotifier<String?>` with constructor `SelectedCountryController(SharedPreferences, Ref)` and `Future<void> setCountry(CountrySpec)`.
- `app_providers.dart:preferredCurrencyProvider`: `StateNotifierProvider<PreferredCurrencyController, String>`.
- `app_providers.dart:PreferredCurrencyController`: `StateNotifier<String>` with constructor `PreferredCurrencyController(SharedPreferences)` and `Future<void> setCurrency(String)`.
- `app_providers.dart:exchangeRateServiceProvider`: `Provider<ExchangeRateService>`.
- `app_providers.dart:exchangeRatesProvider`: `FutureProvider<Map<String, double>>`.
- `app_providers.dart:formatUsdProvider`: `Provider<String Function(double usdAmount)>`.

## Invariants
- `app_providers.dart:sharedPreferencesProvider`: Throws `UnimplementedError('SharedPreferences must be overridden.')` unless overridden.
- `app_providers.dart:AppLocaleController.setLocale`: Throws `ArgumentError.value` if `locale.languageCode` is not in `AppConstants.supportedLanguageCodes`.
- `app_providers.dart:AppLocaleController._initialLocale`: Falls back to `Locale('en')` when neither saved preference nor `systemLocale.languageCode` is in `AppConstants.supportedLanguageCodes`.
- `app_providers.dart:PreferredCurrencyController`: Initializes to `CurrencyRegistry.defaultCurrencyCode` when `currencyPreferenceKey` is unset, and `setCurrency` normalizes codes via `CurrencyRegistry.currencyByCode(currencyCode).code`.
- `app_providers.dart:formatUsdProvider`: Uses `CurrencyRegistry.fallbackRates` when `exchangeRatesProvider.valueOrNull` is `null`.

## Side Effects
- `app_providers.dart:AppLocaleController.setLocale`: Persists `locale.languageCode` to `SharedPreferences` under `localePreferenceKey` and updates state.
- `app_providers.dart:SelectedCountryController.setCountry`: Persists `country.code` to `SharedPreferences` under `countryPreferenceKey`, updates state, and invokes `preferredCurrencyProvider.notifier.setCurrency(country.defaultCurrencyCode)`.
- `app_providers.dart:PreferredCurrencyController.setCurrency`: Persists normalized currency code to `SharedPreferences` under `currencyPreferenceKey` and updates state.
- `app_providers.dart:exchangeRatesProvider`: Calls `ExchangeRateService.getRates()` on `exchangeRateServiceProvider`.

## Verification
- Run: `flutter test`
