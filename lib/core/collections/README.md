# Collections

## Overview
The `lib/core/collections` module defines the static registry of supported card and object collection specifications (`CollectionRegistry`, `CollectionSpec`, `CollectionFamily`, `CatalogProvider`) alongside pure localization helper functions (`CollectionL10n`).

## Interface
- `collection_l10n.dart:CollectionL10n`: Abstract final class providing localized display helpers:
  - `CollectionL10n.familyTitle`
  - `CollectionL10n.familySubtitle`
  - `CollectionL10n.collectionName`
  - `CollectionL10n.binderCollectionLabel`
  - `CollectionL10n.suggestedBinderTitle`
- `collection_registry.dart:CollectionFamily`: Enum (`cards('cards')`, `objects('objects')`) with `code` field and `static fromCode`.
- `collection_registry.dart:CatalogProvider`: Enum (`scryfall('api_scryfall')`, `tcgdex('api_tcgdex')`, `ygoprodeck('api_ygoprodeck')`) with `sourceType` field.
- `collection_registry.dart:CollectionSpec`: Const class holding `code`, `family`, `monogram`, `icon`, `accentColor`, `catalogProvider`, `requiresCustomName`, `supportsApiSearch`, `supportsCardScanner`, and `allowsManualPhoto`.
- `collection_registry.dart:CollectionRegistry`: Abstract final class exposing `cardCollections`, `objectCollections`, `all`, `forFamily`, and `byCode`.

## Invariants
- `collection_l10n.dart:CollectionL10n.collectionName`: Returns trimmed `customName` whenever `customName?.trim()` is non-null and non-empty; otherwise maps known codes to `AppLocalizations` getters and falls back to returning `code` verbatim.
- `collection_l10n.dart:CollectionL10n.suggestedBinderTitle`: Returns `firstBinderNameHint` when `spec == null`, dedicated suggestions for `'magic'` and `'pokemon'`, `customBinderSuggestion` for `CollectionFamily.objects` without a non-empty `customName`, and `namedCollectionSuggestion` otherwise.
- `collection_registry.dart:CollectionFamily.fromCode`: Returns `CollectionFamily.objects` only when `code == 'objects'`, defaulting any other input to `CollectionFamily.cards`.
- `collection_registry.dart:CollectionSpec`: `supportsApiSearch` and `supportsCardScanner` are `true` iff `catalogProvider != null`, while `allowsManualPhoto` always returns `true`.
- `collection_registry.dart:CollectionRegistry.cardCollections`: Orders `'magic'` (`CatalogProvider.scryfall`) first, `'pokemon'` (`CatalogProvider.tcgdex`) second, `'yugioh'` (`CatalogProvider.ygoprodeck`) third, eight additional card specs without `catalogProvider`, and `'other_card'` (`requiresCustomName: true`) last.
- `collection_registry.dart:CollectionRegistry.objectCollections`: Defines `'figures'`, `'comics'`, `'retro_games'`, and `'other_object'` (`requiresCustomName: true`), all with `catalogProvider == null`.
- `collection_registry.dart:CollectionRegistry.byCode`: Resolves exact code matches from `all`, maps legacy `'custom'` to `objectCollections.first` (`'figures'`), and synthesizes a fallback `CollectionFamily.cards` spec with monogram `'?'` (if empty) or first character uppercased for unknown codes.

## Side Effects
- None.

## Verification
- Run: `flutter test`
