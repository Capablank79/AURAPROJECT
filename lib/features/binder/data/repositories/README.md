# Binder Repositories

## Overview
Abstract repository contract and domain exception hierarchy for binder, item, trash, and collector profile persistence in the `binder` feature.

## Interface
- `BinderRepository` (`binder_repository.dart`): Abstract interface defining async operations for profiles (`getActiveProfile`, `updateProfileEntitlements`, `updateProfileIdentity`), binders (`getBinders`, `getBinder`, `getPublicBinder`, `createBinder`, `updateBinder`, `resizeBinder`, `completeBinder`, `deleteBinder`), items (`getItems`, `addItem`, `insertItemsBatch`, `updateItem`, `swapItemPositions`, `deleteItem`), and trash (`getTrashedItems`, `moveItemToTrash`, `restoreItemFromTrash`, `permanentlyDeleteFromTrash`, `emptyTrash`).
- `BinderRepositoryException` (`binder_repository.dart`): Base exception for repository failures.
- `BinderLimitException` (`binder_repository.dart`): Thrown when a free account attempts to exceed its binder limit.
- `BinderCapacityException` (`binder_repository.dart`): Thrown when binder slot capacity or position bounds are exceeded.
- `ItemPositionException` (`binder_repository.dart`): Thrown when an item position is already occupied.
- `PrivateBinderException` (`binder_repository.dart`): Thrown when accessing a non-public binder in public context.
- `CollectionMismatchException` (`binder_repository.dart`): Thrown when an item's `collectionCode` does not match its binder's `collectionCode` (exposes `expectedCollectionCode` and `actualCollectionCode`).
- `InvalidCustomCollectionException` (`binder_repository.dart`): Thrown when a custom collection lacks a required custom name.

## Invariants
- UI and Riverpod providers depend strictly on `BinderRepository`, never on concrete storage implementations.
- Item `collectionCode` must match the parent binder's `collectionCode`.
- Item `positionIndex` must remain non-negative, within `[0, binder.maxSlots)`, and unique per binder.

## Side Effects
- None (pure interface and exception definitions; concrete implementations perform state or backend mutations).

## Verification
- Run: `flutter test`
