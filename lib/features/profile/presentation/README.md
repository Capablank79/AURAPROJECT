# Profile Presentation

## Overview
Implements the user settings, portfolio valuation, slot/store monetization, collector badges, and admin moderation UI for the profile feature.

## Interface
- `showModerationSheet` (`moderation_sheet.dart:showModerationSheet`): `Future<void> showModerationSheet(BuildContext context)` presenting the moderation queue bottom sheet.
- `ProfileScreen` (`profile_screen.dart:ProfileScreen`): `ConsumerStatefulWidget` with `const ProfileScreen({this.asScaffold = false, super.key})` and `final bool asScaffold`.
- Subdirectories:
  - [Profile Presentation Widgets](./widgets/README.md): Reusable Riverpod-connected profile identity and country/currency preference cards.

## Invariants
- `showModerationSheet` (`moderation_sheet.dart:showModerationSheet`) presents `_ModerationSheet` inside a scroll-controlled modal bottom sheet with `SafeArea(top: false)` and a fixed height of `360`.
- `_ModerationSheet.build` (`moderation_sheet.dart:_ModerationSheet.build`) renders dismiss and mark-reviewed buttons only when `report.status == 'pending'`, emitting only `'dismissed'` or `'reviewed'`.
- `_ProfileScreenState.build` (`profile_screen.dart:_ProfileScreenState.build`) resolves `profile` as `activeProfileProvider.valueOrNull ?? authStateProvider`; `ProfileIdentityCard`, `_ValuationCard`, `_SpaceBankCard`, `_SpaceStoreCard`, and `_CollectorBadgesCard` render only when `profile != null`.
- `_ProfileScreenState.build` (`profile_screen.dart:_ProfileScreenState.build`) renders the admin mode switch and moderation panel button only when `profile.isAdmin` is `true`, and the sign-out button only when `authUser != null`.
- `_ProfileScreenState.build` (`profile_screen.dart:_ProfileScreenState.build`) restricts language `ChoiceChip`s to `'es'`, `'en'`, `'pt'`, and `'ja'`, returning a bare `ListView` when `asScaffold` is `false` or wrapping in `Scaffold`/`AppBar`/`AuraBackdrop`/`SafeArea` when `true`.
- `_ProfileScreenState._purchase` (`profile_screen.dart:_ProfileScreenState._purchase`) preserves `currentProfile?.availableSlots` for subscriptions and `standardBinder`/`compactBinder`/`packThreeBinders` products (adding `product.slots` only for other products), skips entitlement persistence and snackbar when `!result.success`, and always resets `_purchasing = false` in `finally` when `mounted`.
- `_ValuationCard.build` (`profile_screen.dart:_ValuationCard.build`) renders `'—'` for `costBasis` when `valuation.costBasis <= 0` and renders `apiReferencesCountLabel` only when `valuation.unverifiedApiItems > 0`.
- `_SpaceBankCard.build` (`profile_screen.dart:_SpaceBankCard.build`) computes allocated slots as the sum of `b.maxSlots` across all binders.
- `_SpaceStoreCard.build` (`profile_screen.dart:_SpaceStoreCard.build`) disables all purchase buttons while `purchasing` is `true` and disables the Pro upgrade button when `profile.isPro` is `true`.
- `_CollectorBadgesCard.build` (`profile_screen.dart:_CollectorBadgesCard.build`) unlocks `'Foil Hunter'` if any binder item has `isFoil`, `'3x3 Page'` if any binder has `>= 9` items, `'Slab Collector'` if `(valuation?.slabsCount ?? 0) > 0`, and `'Trade Ready'` if `(valuation?.tradeCount ?? 0) > 0`.

## Side Effects
- `showModerationSheet` (`moderation_sheet.dart:showModerationSheet`) opens a modal bottom sheet via `showModalBottomSheet<void>`.
- `_ModerationSheet.build` (`moderation_sheet.dart:_ModerationSheet.build`) watches `reportsProvider`; on dismiss/review tap awaits `reportRepositoryProvider.updateReportStatus(reportId: report.id, status: 'dismissed'|'reviewed')` and calls `ref.invalidate(reportsProvider)`.
- `_ProfileScreenState.build` (`profile_screen.dart:_ProfileScreenState.build`) watches `activeProfileProvider`, `bindersProvider`, `authStateProvider`, `portfolioValuationProvider`, and `appLocaleProvider`; updates locale via `appLocaleProvider.notifier.setLocale`, updates admin flag via `binderRepositoryProvider.updateProfileEntitlements(isAdmin: value)` + `ref.invalidate(activeProfileProvider)`, opens `showModerationSheet`, and signs out via `authStateProvider.notifier.signOut()`.
- `_ProfileScreenState._purchase` (`profile_screen.dart:_ProfileScreenState._purchase`) mutates `_purchasing` via `setState`, calls `billingServiceProvider.purchaseProduct` and `getEntitlements`, awaits `binderRepositoryProvider.updateProfileEntitlements`, invalidates `activeProfileProvider`, and shows a `SnackBar` via `ScaffoldMessenger.of(context)` when `mounted`.
- `_ValuationCard.build` (`profile_screen.dart:_ValuationCard.build`) watches `formatUsdProvider`.
- `_CollectorBadgesCard.build` (`profile_screen.dart:_CollectorBadgesCard.build`) watches `binderItemsProvider(b.id)` for every binder in `binders`.

## Verification
- Run: `flutter test`
