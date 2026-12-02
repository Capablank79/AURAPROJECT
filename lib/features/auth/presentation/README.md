# Auth Presentation

## Overview
Authentication UI screen supporting language selection, Google/Apple/email sign-in, guest access to the provisional scanner deck, and post-login provisional deck commit.

## Interface
- `AuthScreen` (`auth_screen.dart`): `ConsumerStatefulWidget` entry screen with `const AuthScreen({super.key})` and `createState()`.

## Invariants
- All user-visible text is resolved via `AppLocalizations.of(context)` (`auth_screen.dart:_AuthScreenState.build`, `_EmailSignInDialogState.build`).
- Concurrent sign-in submissions are prevented by `_loading` in `_AuthScreenState` and `_submitting` in `_EmailSignInDialogState` (`auth_screen.dart:_AuthScreenState._runAuthAction`, `_EmailSignInDialogState._submit`).
- `_EmailSignInDialogState` disposes `_emailController` and `_passwordController` in `dispose()` (`auth_screen.dart:_EmailSignInDialogState.dispose`).

## Side Effects
- Calls `authStateProvider.notifier` (`signInWithGoogle`, `signInWithApple`, `signInWithEmail`) and `commitProvisionalDeckIfNeeded` after authentication (`auth_screen.dart:_AuthScreenState._runAuthAction`, `_openEmailDialog`).
- Navigates to `/provisional-deck` via `context.push('/provisional-deck')` for guest scanner exploration (`auth_screen.dart:_AuthScreenState.build`).
- Shows a `SnackBar` via `ScaffoldMessenger` when an auth action throws an unexpected error (`auth_screen.dart:_AuthScreenState._runAuthAction`).

## Verification
- Run: `flutter test`
