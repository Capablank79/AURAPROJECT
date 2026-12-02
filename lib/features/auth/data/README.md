# Auth Data

## Overview
Authentication data layer providing the in-memory `MockAuthRepository` implementation and the abstract repository contract in `./repositories/README.md`.

## Interface
- `MockAuthRepository` (`mock_auth_repository.dart`): Implements `AuthRepository` with constructor `MockAuthRepository({ProfileModel? initialUser})`, `currentUser`, `signInWithGoogle`, `signInWithApple`, `signInWithEmail`, `updatePreferredLanguage`, `signOut`, and `static ProfileModel demoUser({String preferredLanguage = 'es'})`.
- Subdirectories:
  - [repositories](./repositories/README.md) (`AuthRepository`, `AuthRepositoryException`)

## Invariants
- `MockAuthRepository.signInWithEmail` rejects empty trimmed emails, emails without `@`, or empty passwords by throwing `AuthRepositoryException('Invalid email or password.')` (`mock_auth_repository.dart:MockAuthRepository.signInWithEmail`).
- `MockAuthRepository.updatePreferredLanguage` returns `null` without creating a user session when `_currentUser` is `null` (`mock_auth_repository.dart:MockAuthRepository.updatePreferredLanguage`).
- `_demoProfile` returns a non-Pro, non-Admin `ProfileModel` with `id: '00000000-0000-0000-0000-000000000010'`, `username: 'coleccionista_aura'`, and `extraBinderCredits: 0` (`mock_auth_repository.dart:MockAuthRepository._demoProfile`).

## Side Effects
- Mutates the in-memory `_currentUser` field on `signInWithGoogle`, `signInWithApple`, `signInWithEmail`, `updatePreferredLanguage`, and `signOut` (`mock_auth_repository.dart:MockAuthRepository`).

## Verification
- Run: `flutter test`
