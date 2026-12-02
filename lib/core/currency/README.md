# Currency

## Overview
The `lib/core/currency` module defines static currency/country metadata and fallback USD rates (`CurrencyRegistry`), USD-based conversion and decimal formatting utilities (`CurrencyFormatter`), and a `SharedPreferences`-cached HTTP exchange-rate fetcher targeting `https://open.er-api.com/v6/latest/USD` (`ExchangeRateService`).

## Interface
- `currency_formatter.dart:CurrencyFormatter`: Abstract final class with:
  - `CurrencyFormatter.convertFromUsd(double usdAmount, String currencyCode, Map<String, double> rates)`
  - `CurrencyFormatter.formatFromUsd(double usdAmount, {required String currencyCode, required Map<String, double> rates, bool includeCode = true})`
- `currency_registry.dart:CurrencySpec`: Value class holding `code`, `symbol`, `name`, `flag`, `fallbackRateFromUsd`, and `decimals` (default `2`).
- `currency_registry.dart:CountrySpec`: Value class holding `code`, `name`, `flag`, and `defaultCurrencyCode`.
- `currency_registry.dart:CurrencyRegistry`: Abstract final class exposing `defaultCurrencyCode` (`'USD'`), `currencies`, `countries`, `currencyByCode(String code)`, `countryByCode(String? code)`, and `fallbackRates`.
- `exchange_rate_service.dart:ExchangeRateService`: Service class accepting `SharedPreferences preferences` and optional `http.Client? client`, exposing `Future<Map<String, double>> getRates()`.

## Invariants
- `currency_registry.dart:CurrencyRegistry.currencyByCode`: Normalizes `code` with `toUpperCase()` and defaults to `currencies.first` (`'USD'`) when no matching `CurrencySpec` is found.
- `currency_registry.dart:CurrencyRegistry.countryByCode`: Returns `null` when `code` is `null` or empty, and normalizes non-empty codes with `toUpperCase()`, returning `null` if unmatched.
- `currency_formatter.dart:CurrencyFormatter.convertFromUsd`: Resolves `currencyCode` via `CurrencyRegistry.currencyByCode` and falls back to `spec.fallbackRateFromUsd` when `rates[spec.code]` is absent.
- `currency_formatter.dart:CurrencyFormatter.formatFromUsd`: Appends `' ${spec.code}'` only when `includeCode` is `true` and `spec.symbol == '\$'`, formatting converted values to `spec.decimals` digits.
- `exchange_rate_service.dart:ExchangeRateService.getRates`: Always merges `CurrencyRegistry.fallbackRates` underneath cached or fetched rates, filters fetched rates to positive numbers (`value is num && value > 0`) with uppercased keys, and treats cache as fresh only when UTC age is strictly less than 12 hours (`_cacheTtl`).

## Side Effects
- `exchange_rate_service.dart:ExchangeRateService`: Instantiates a default `http.Client()` when no `client` argument is provided.
- `exchange_rate_service.dart:ExchangeRateService.getRates`: Performs an HTTP GET request to `https://open.er-api.com/v6/latest/USD` with a 6-second timeout when cached rates are missing or stale.
- `exchange_rate_service.dart:ExchangeRateService._readCachedRates`: Reads key `'exchange_rates_usd_cache'` from `SharedPreferences`.
- `exchange_rate_service.dart:ExchangeRateService._isCacheFresh`: Reads key `'exchange_rates_usd_ts'` from `SharedPreferences`.
- `exchange_rate_service.dart:ExchangeRateService._saveCache`: Writes JSON-encoded rates to `'exchange_rates_usd_cache'` and current UTC epoch milliseconds to `'exchange_rates_usd_ts'` in `SharedPreferences`.

## Verification
- Run: `flutter test`
