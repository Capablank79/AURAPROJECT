# Binder Data

## Overview
Data layer for the `binder` feature, containing the abstract repository contracts and the in-memory `MockBinderRepository` used during Frontend-First development.

## Interface
- `MockBinderRepository` (`mock_binder_repository.dart`): In-memory implementation of `BinderRepository` with default constructor and `MockBinderRepository.demo()` preset.
- Subdirectories:
  - `./repositories/README.md` — `BinderRepository` interface and domain exception hierarchy.

## Invariants
- `createBinder` validates `CollectionRegistry.byCode(collectionCode).requiresCustomName` (throwing `InvalidCustomCollectionException` if empty), clamps `maxSlots` to `[AppConstants.sheetSlots, AppConstants.maxBinderSlots]`, and enforces `extraBinderCredits`, `availableSlots`, or Pro/Admin entitlements (`BinderLimitException` / `BinderCapacityException`).
- `addItem` and `updateItem` enforce `item.collectionCode == binder.collectionCode`, `0 <= positionIndex < binder.maxSlots`, and unique `(binderId, positionIndex)` occupancy.
- `resizeBinder` rejects `newMaxSlots` below the occupied item count or above `AppConstants.maxBinderSlots`, crediting or debiting `availableSlots` for non-Pro/non-Admin profiles.
- `getPublicBinder` returns `null` when the binder is missing or `binder.isPublic == false`.
- `restoreItemFromTrash` restores to the original slot if free, otherwise to the first available slot in the original or matching-collection binder.

## Side Effects
- Mutates in-memory `_profile`, `_binders`, `_items`, `_trashedItems`, and `_nextId` counter on create, update, resize, complete, delete, swap, trash, and restore operations.

## Verification
- Run: `flutter test`
