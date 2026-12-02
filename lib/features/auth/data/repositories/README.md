# Auth Repositories

## Overview
Abstract authentication repository contract and exception type decoupling auth data sources from Riverpod providers and UI screens.

## Interface
- `AuthRepository` (`auth_repository.dart`): `abstract interface class` defining `currentUser`, `signInWithGoogle({required String preferredLanguage})`, `signInWithApple({required String preferredLanguage})`, `signInWithEmail({required String email, required String password, required String preferredLanguage})`, `updatePreferredLanguage(String languageCode)`, and `signOut()`.
- `AuthRepositoryException` (`auth_repository.dart`): `Exception` implementation storing `final String message` and returning `message` from `toString()`.

## Invariants
- `AuthRepository` must remain an `abstract interface class` so data source implementations can be swapped without modifying callers (`auth_repository.dart:AuthRepository`).
- `AuthRepositoryException.toString()` returns `message` (`auth_repository.dart:AuthRepositoryException`).

## Side Effects
- None

## Verification
- Run: `flutter test`
