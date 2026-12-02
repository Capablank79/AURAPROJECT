# Auth Providers

## Overview
Riverpod providers and `AuthController` managing the active `ProfileModel?` authentication state and delegating sign-in/sign-out operations to `AuthRepository`.

## Interface
- `authRepositoryProvider` (`auth_providers.dart`): `Provider<AuthRepository>` providing `MockAuthRepository()`.
- `authStateProvider` (`auth_providers.dart`): `NotifierProvider<AuthController, ProfileModel?>` exposing `AuthController`.
- `AuthController` (`auth_providers.dart`): `Notifier<ProfileModel?>` with `build()`, `signInWithGoogle()`, `signInWithApple()`, `signInWithEmail({required String email, required String password})`, and `signOut()`.

## Invariants
- `authRepositoryProvider` defaults to `MockAuthRepository()` (`auth_providers.dart:authRepositoryProvider`).
- `AuthController.build()` watches `authRepositoryProvider` and initializes state from `currentUser` (`auth_providers.dart:AuthController.build`).
- Sign-in methods read `appLocaleProvider.languageCode` and forward it as `preferredLanguage` to `AuthRepository` (`auth_providers.dart:AuthController`).

## Side Effects
- Mutates `AuthController.state` to the authenticated `ProfileModel` on sign-in or `null` on `signOut()`, and invokes `authRepositoryProvider` methods (`auth_providers.dart:AuthController`).

## Verification
- Run: `flutter test`
