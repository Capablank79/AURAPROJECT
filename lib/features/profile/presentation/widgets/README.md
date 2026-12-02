# Profile Presentation Widgets

## Overview
Provides reusable Riverpod-connected profile card widgets for displaying and editing user identity details and selecting country/currency preferences.

## Interface
- `CountryCurrencyCard` (`country_currency_card.dart:CountryCurrencyCard`): `ConsumerWidget` rendering country and currency preference selectors backed by `selectedCountryProvider` and `preferredCurrencyProvider`.
- `ProfileIdentityCard` (`profile_identity_card.dart:ProfileIdentityCard`): `ConsumerWidget` accepting `required ProfileModel profile` to display identity details, plan badge, trade contact, and an edit dialog.

## Invariants
- `CountryCurrencyCard.build` (`country_currency_card.dart:CountryCurrencyCard.build`) falls back to `'🌍'` and `l10n.selectCountryPrompt` when `CurrencyRegistry.countryByCode(countryCode)` returns `null`.
- `CountryCurrencyCard._pickCountry` (`country_currency_card.dart:CountryCurrencyCard._pickCountry`) matches country search queries case-insensitively against `name`, `code`, and `defaultCurrencyCode`, and only updates state when `picked != null`.
- `CountryCurrencyCard._pickCurrency` (`country_currency_card.dart:CountryCurrencyCard._pickCurrency`) matches currency search queries case-insensitively against `code`, `name`, and `symbol`, and only updates state when `picked != null`.
- `_SearchableSheetState.build` (`country_currency_card.dart:_SearchableSheetState.build`) normalizes `_query.trim().toLowerCase()`, returns all `widget.items` when empty, and fixes sheet height to `MediaQuery.sizeOf(context).height * 0.72`.
- `ProfileIdentityCard.build` (`profile_identity_card.dart:ProfileIdentityCard.build`) displays `profile.displayName ?? profile.username`, switches between `l10n.proPlanLabel` and `l10n.freePlanLabel` via `profile.isPro`, and renders the trade contact chip only when `profile.tradeContact != null && profile.tradeContact.isNotEmpty`.
- `ProfileIdentityCard._showEditDialog` (`profile_identity_card.dart:ProfileIdentityCard._showEditDialog`) executes repository updates and provider invalidation only when the dialog returns `saved == true`.

## Side Effects
- `CountryCurrencyCard._pickCountry` (`country_currency_card.dart:CountryCurrencyCard._pickCountry`) opens `showModalBottomSheet<CountrySpec>` and awaits `ref.read(selectedCountryProvider.notifier).setCountry(picked)` when a country is picked.
- `CountryCurrencyCard._pickCurrency` (`country_currency_card.dart:CountryCurrencyCard._pickCurrency`) opens `showModalBottomSheet<CurrencySpec>` and awaits `ref.read(preferredCurrencyProvider.notifier).setCurrency(picked.code)` when a currency is picked.
- `_SearchableSheetState.build` (`country_currency_card.dart:_SearchableSheetState.build`) mutates local `_query` via `setState` on search input changes and pops the modal route via `Navigator.pop(context, item)` on selection.
- `ProfileIdentityCard._showEditDialog` (`profile_identity_card.dart:ProfileIdentityCard._showEditDialog`) opens `showDialog<bool>`, allocates `TextEditingController` instances (`nameCtrl`, `contactCtrl`), pops the dialog, awaits `ref.read(binderRepositoryProvider).updateProfileIdentity(...)`, and calls `ref.invalidate(activeProfileProvider)`.

## Verification
- Run: `flutter test`
