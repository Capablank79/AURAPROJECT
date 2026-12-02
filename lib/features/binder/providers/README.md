# Binder Providers

## Overview
Riverpod provider graph, grid layout helpers, and portfolio valuation aggregation for the `binder` feature.

## Interface
- `slotsPerSheetForFormat(String gridFormat)` (`binder_providers.dart`): Returns slots per sheet (`'2x2' -> 4`, `'4x3' -> 12`, default `9`).
- `gridCrossAxisCountForFormat(String gridFormat)` (`binder_providers.dart`): Returns column count (`'2x2' -> 2`, `'4x3' -> 4`, default `3`).
- `PortfolioValuation` (`binder_providers.dart`): Immutable valuation summary with `totalItems`, `totalValue`, `totalValueWithCost`, `unverifiedApiItems`, `costBasis`, `slabsCount`, `tradeCount`, `netRoi`, and `roiPercent`.
- `binderRepositoryProvider` (`binder_providers.dart`): Provides `BinderRepository` (currently `MockBinderRepository`).
- `reportRepositoryProvider` (`binder_providers.dart`): Provides `ReportRepository` (currently `MockReportRepository`).
- `billingServiceProvider` (`binder_providers.dart`): Provides `BillingService` (currently `MockBillingService`).
- `activeProfileProvider`, `bindersProvider`, `binderProvider`, `publicBinderProvider`, `binderItemsProvider`, `reportsProvider`, `trashedItemsProvider` (`binder_providers.dart`): `FutureProvider` / `FutureProvider.family` wrappers delegating to repository methods.
- `portfolioValuationProvider` (`binder_providers.dart`): `FutureProvider<PortfolioValuation>` aggregating across all binders and items.
- `itemProvider`, `publicItemProvider` (`binder_providers.dart`): `FutureProvider.family<ItemModel?, ({String binderId, String itemId})>` lookups.

## Invariants
- `portfolioValuationProvider` includes only `isPhysicallyVerified` items in `totalItems`, `totalValue`, `costBasis`, `slabsCount`, and `tradeCount`; unverified items increment `unverifiedApiItems`.
- `publicItemProvider` returns `null` if `publicBinderProvider(params.binderId)` resolves to `null`.
- `netRoi` and `roiPercent` evaluate to `0` when `costBasis <= 0`.

## Side Effects
- None (declarative Riverpod providers delegating reads to `BinderRepository`, `ReportRepository`, and `BillingService`).

## Verification
- Run: `flutter test`
