# Models

## Overview
The `lib/core/models` module defines immutable value classes with JSON serialization, `copyWith` cloning, and derived getters for binders, decks, items, trashed item records, user profiles, and moderation reports.

## Interface
- `binder_model.dart:BinderModel`: Immutable model (`id`, `userId`, `title`, `family`, `collectionCode`, `customCollectionName`, `category`, `gridFormat`, `maxSlots`, `isFreeTier`, `theme`, `isPublic`, `isCompleted`, `createdAt`) with `fromJson`, `copyWith`, and `toJson`.
- `deck_model.dart:DeckCardEntry`: Immutable entry (`name`, `quantity`, `cost`, `estimatedUnitUsd`, `imageUrl`, `isFoil`, `role`, `isSideboard`) with `fromJson`, `toJson`, and `copyWith`.
- `deck_model.dart:DeckModel`: Immutable deck (`id`, `userId`, `title`, `gameType`, `format`, `commanderName`, `theme`, `cardIds`, `entries`, `createdAt`) with `fromJson`, `totalCards`, `mainboardCount`, `sideboardCount`, `copyWith`, and `toJson`.
- `item_model.dart:ItemTradeStatus`: Constant class (`none`, `forTrade`, `forSale`, `wishlistApi`).
- `item_model.dart:ItemVerificationOrigin`: Constant class (`scanned`, `photoWebp`, `apiUnverified`).
- `item_model.dart:ItemModel`: Immutable item (`id`, `binderId`, `userId`, `collectionCode`, `sourceType`, `externalId`, `name`, `imageUrl`, `isFoil`, `condition`, `estimatedPrice`, `positionIndex`, `metadata`, `notes`, `createdAt`) with `fromJson`, `isPhysicallyVerified`, `tradeStatus`, `slabGrader`, `slabScore`, `slabCert`, `hasSlab`, `purchaseCost`, `manaOrEnergyCost`, `withVaultMetadata`, `copyWith`, and `toJson`.
- `item_model.dart:TrashedItemRecord`: Immutable trash record (`item`, `binderTitle`, `deletedAt`) with `fromJson` and `toJson`.
- `profile_model.dart:ProfileModel`: Immutable profile (`id`, `username`, `displayName`, `avatarUrl`, `tradeContact`, `preferredLanguage`, `isPro`, `isAdmin`, `extraBinderCredits`, `availableSlots`, `revenuecatAppUserId`, `createdAt`) with `fromJson`, `initials`, `copyWith`, and `toJson`.
- `report_model.dart:ReportModel`: Immutable report (`id`, `itemId`, `reporterId`, `reason`, `status`, `createdAt`) with `fromJson`, `copyWith`, and `toJson`.

## Invariants
- `binder_model.dart:BinderModel`: `isCompleted` defaults to `false`; omitted `category` resolves to `collectionCode` when `collectionCode` is `'pokemon'` or `'magic'`, otherwise `'custom'`.
- `binder_model.dart:BinderModel.fromJson`: Defaults `category` to `'custom'`, `collectionCode` to `'figures'` when `rawCategory` is `'custom'` (otherwise `rawCategory`), `family` to `'objects'` when `rawCategory` is `'custom'` (otherwise `'cards'`), and `isCompleted` to `false`.
- `binder_model.dart:BinderModel.copyWith`: Preserves `id`, `userId`, and `createdAt`; omitted `category` is recomputed from the resulting `collectionCode` (`'pokemon'`/`'magic'` else `'custom'`).
- `binder_model.dart:BinderModel.toJson`: Serializes `createdAt` via `createdAt.toUtc().toIso8601String()`.
- `deck_model.dart:DeckCardEntry`: Defaults `cost` to `2`, `estimatedUnitUsd` to `4.5`, `isFoil` to `false`, `role` to `'synergy'`, and `isSideboard` to `false`; `fromJson` additionally defaults `quantity` to `1`. `toJson` omits `'image_url'` when `imageUrl` is `null` and omits `'is_foil'` / `'is_sideboard'` unless `true`.
- `deck_model.dart:DeckModel`: `entries` defaults to `const []`; `totalCards` returns `cardIds.length` when `entries` is empty and the sum of `entry.quantity` otherwise (`mainboardCount` / `sideboardCount` split by `isSideboard`); `copyWith` preserves `id`, `userId`, and `createdAt`; `toJson` serializes `createdAt` in UTC ISO-8601.
- `item_model.dart:ItemModel`: `fromJson` infers `collectionCode` from `sourceType` (`'api_scryfall'` -> `'magic'`, `'api_tcgdex'` -> `'pokemon'`, `'api_ygoprodeck'` -> `'yugioh'`, else `'figures'`) when absent, and defaults `isFoil` to `false`, `condition` to `'NM'`, and `metadata` to `{}`.
- `item_model.dart:ItemModel`: `isPhysicallyVerified` is `true` unless `metadata['verification_origin'] == ItemVerificationOrigin.apiUnverified`; `tradeStatus` returns `ItemTradeStatus.wishlistApi` whenever `!isPhysicallyVerified`, otherwise `metadata['trade_status']` if `'for_trade'` or `'for_sale'`, else `ItemTradeStatus.none`.
- `item_model.dart:ItemModel`: `slabGrader`, `slabScore`, and `slabCert` trim their respective metadata strings and return `null` when absent or empty; `hasSlab` is `slabGrader != null`; `manaOrEnergyCost` defaults to `2` when `metadata['cmc']` is `null`; `withVaultMetadata` copies metadata into a new map (`clearSlab == true` removes slab keys; `clearSlab == false` trims or removes empty `slabGrader`).
- `item_model.dart:ItemModel` & `TrashedItemRecord`: `ItemModel.copyWith` preserves `id`, `binderId`, `userId`, `sourceType`, `externalId`, and `createdAt`; `toJson` serializes `createdAt` / `deletedAt` in UTC ISO-8601.
- `profile_model.dart:ProfileModel`: `availableSlots` defaults to `0`; `fromJson` defaults `preferredLanguage` to `'es'`, `isPro` and `isAdmin` to `false`, and `extraBinderCredits` and `availableSlots` to `0`; `initials` uses trimmed `displayName` or `username`, returning `'AC'` when empty, first letters of first two whitespace tokens when >= 2 tokens exist, or first 1-2 uppercased characters otherwise; `copyWith` preserves `id` and `createdAt` and `clearTradeContact == true` forces `tradeContact` to `null`; `toJson` serializes `createdAt` in UTC ISO-8601.
- `report_model.dart:ReportModel`: `copyWith` preserves `id`, `itemId`, `reporterId`, `reason`, and `createdAt`, allowing only `status` to change; `toJson` serializes `createdAt` in UTC ISO-8601.

## Side Effects
- None.

## Verification
- Run: `flutter test`
