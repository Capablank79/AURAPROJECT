# Router

## Overview
The `lib/core/router` module defines `appRouterProvider`, a Riverpod `Provider<GoRouter>` configuring 13 authenticated, onboarding, and public routes with reactive auth-based redirection and refresh listening.

## Interface
- `app_router.dart:appRouterProvider`: `Provider<GoRouter>` exposing routes:
  - `/onboarding` -> `OnboardingScreen`
  - `/auth` -> `AuthScreen`
  - `/provisional-deck` -> `ProvisionalDeckScreen`
  - `/home` -> `BinderHomeScreen`
  - `/profile` -> `ProfileScreen(asScaffold: true)`
  - `/grader` (query params `imageUrl`, `title`) -> `PreGraderScreen`
  - `/binder/:binderId` -> `BinderDetailScreen`
  - `/binder/:binderId/item/:itemId` -> `ItemDetailScreen`
  - `/binder/:binderId/catalog` (query param `position`) -> `CatalogScreen`
  - `/u/:username/:binderId` -> `BinderDetailScreen(publicView: true, publicBasePath: '/u/$username/$binderId')`
  - `/u/:username/:binderId/item/:itemId` -> `ItemDetailScreen(publicView: true)`
  - `/public/binder/:binderId` -> `BinderDetailScreen(publicView: true)`
  - `/public/binder/:binderId/item/:itemId` -> `ItemDetailScreen(publicView: true)`

## Invariants
- `app_router.dart:appRouterProvider`: `initialLocation` resolves to `'/onboarding'` when `(preferences.getBool(onboardingCompleteKey) ?? false)` is `false`, else `'/auth'` when `authStateProvider` is `null`, else `'/home'`.
- `app_router.dart:appRouterProvider`: `redirect` returns `null` unconditionally for `matchedLocation` starting with `'/public/'` or `'/u/'`.
- `app_router.dart:appRouterProvider`: When `authStateProvider` is `null`, `redirect` permits only `'/auth'`, `'/provisional-deck'`, and `'/onboarding'` (only if `onboardingComplete` is `false`), redirecting all other non-public routes to `'/auth'`.
- `app_router.dart:appRouterProvider`: When `authStateProvider` is non-null, `redirect` sends `'/auth'` to `'/home'` (if `onboardingComplete`) or `'/onboarding'` (if not), and sends `'/onboarding'` to `'/home'` when `onboardingComplete` is `true`.
- `app_router.dart:appRouterProvider`: Public routes (`/u/:username/:binderId`, `/u/:username/:binderId/item/:itemId`, `/public/binder/:binderId`, `/public/binder/:binderId/item/:itemId`) always pass `publicView: true`.
- `app_router.dart:appRouterProvider`: Route builders non-null assert `pathParameters['binderId']!`, `['itemId']!`, and `['username']!`, and `/binder/:binderId/catalog` falls back to `positionIndex: 0` when query parameter `'position'` is absent or fails `int.tryParse`.

## Side Effects
- `app_router.dart:appRouterProvider`: Reads `sharedPreferencesProvider` (`preferences.getBool(onboardingCompleteKey)`) and `authStateProvider` on initialization and inside `redirect`.
- `app_router.dart:appRouterProvider`: Creates `ValueNotifier<int>(0)`, attaches `ref.listen(authStateProvider, ...)` to increment `refresh.value++` on auth changes for `GoRouter` `refreshListenable`, and registers `ref.onDispose(refresh.dispose)`.

## Verification
- Run: `flutter test`
