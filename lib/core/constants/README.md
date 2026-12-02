# Constants

## Overview
The `lib/core/constants` module defines pure `abstract final` constant-holder classes (`ApiConstants` and `AppConstants`) exposing compile-time configuration values for TCG APIs, binder capacities/grids, timeouts/debouncing, and supported language codes, plus one pure path-builder method (`tcgdexCardsPath`).

## Interface
- `api_constants.dart:ApiConstants`: Abstract final class holding static API, binder, and MVP operational constants:
  - `ApiConstants.tcgdexHost` (`'api.tcgdex.net'`)
  - `ApiConstants.tcgdexCardsPath(String languageCode)` returning `'/v2/$languageCode/cards'`
  - `ApiConstants.scryfallHost` (`'api.scryfall.com'`)
  - `ApiConstants.scryfallSearchPath` (`'/cards/search'`)
  - `ApiConstants.scryfallUserAgent` (`'AuraDeck/1.0'`)
  - `ApiConstants.ygoprodeckHost` (`'db.ygoprodeck.com'`)
  - `ApiConstants.ygoprodeckCardInfoPath` (`'/api/v7/cardinfo.php'`)
  - `ApiConstants.supportedGridFormats` (`['2x2', '3x3', '4x3']`)
  - `ApiConstants.compactBinderSlots` (`160`)
  - `ApiConstants.standardBinderSlots` (`360`)
  - `ApiConstants.masterSetXlSlots` (`480`)
  - `ApiConstants.searchDebounceMs` (`500`)
  - `ApiConstants.apiTimeout` (`12 seconds`)
  - `ApiConstants.freeAiAnalysesPerDay` (`3`)
- `app_constants.dart:AppConstants`: Abstract final class holding static app-wide binder, debounce, and localization constants:
  - `AppConstants.searchDebounceMilliseconds` (`500`)
  - `AppConstants.compactBinderSlots` (`160`)
  - `AppConstants.standardBinderSlots` (`360`)
  - `AppConstants.proBinderSlots` (`480`)
  - `AppConstants.maxBinderSlots` (`900`)
  - `AppConstants.sheetSlots` (`9`)
  - `AppConstants.binderGridSize` (`9`)
  - `AppConstants.supportedLanguageCodes` (`['es', 'en', 'pt', 'ja']`)

## Invariants
- None.

## Side Effects
- None.

## Verification
- Run: `flutter test`
