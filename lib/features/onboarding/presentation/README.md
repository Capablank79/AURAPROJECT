# Onboarding Presentation

## Overview
Presentation layer for the AuraDeck onboarding flow. Guides new users through initial locale selection, authentication handoff, collection family and specification selection, and creation of their first showcase binder.

## Interface
- `[onboarding_screen.dart:OnboardingScreen]`: Public `ConsumerStatefulWidget` (`const OnboardingScreen({super.key})`) with `createState()` returning `ConsumerState<OnboardingScreen>`.

## Invariants
- `[onboarding_screen.dart:_OnboardingScreenState.initState]`: Initializes `_step = 1` instead of `0` when `ref.read(authStateProvider) != null`.
- `[onboarding_screen.dart:_OnboardingScreenState.build]`: Selecting a different `CollectionFamily` resets `_selectedCode = null` and clears `_customCollectionController`.
- `[onboarding_screen.dart:_OnboardingScreenState._canPassCollectionStep]`: Requires `_selectedSpec != null`, and when `spec.requiresCustomName` is true requires `_customCollectionController.text.trim().isNotEmpty`.
- `[onboarding_screen.dart:_OnboardingScreenState._buildFinalStep]`: Enforces `maxLength: 60` on the binder title `TextField` and requires `spec != null && _titleController.text.trim().isNotEmpty && !_submitting` to submit.
- `[onboarding_screen.dart:_OnboardingScreenState._createFirstBinder]`: Guards against `_selectedSpec == null`, passes trimmed `_titleController.text`, passes `customCollectionName` only when `spec.requiresCustomName` is true, checks `mounted` before `setState` or navigation, and resets `_submitting = false` in `finally`.
- `[onboarding_screen.dart:_ProgressDots.build]`: Renders a fixed 4-step indicator (`List.generate(4, ...)`).
- `[onboarding_screen.dart:_LanguageStep.build]`: Restricts selectable onboarding locales to `'es'`, `'en'`, `'pt'`, and `'ja'`.

## Side Effects
- `[onboarding_screen.dart:_OnboardingScreenState.build]`: Navigates to `'/auth'` via `context.go('/auth')` from step 0 when `ref.read(authStateProvider) == null`.
- `[onboarding_screen.dart:_LanguageStep.build]`: Updates app locale state via `ref.read(appLocaleProvider.notifier).setLocale(Locale(code))` on language tile tap.
- `[onboarding_screen.dart:_OnboardingScreenState._createFirstBinder]`: Calls `ref.read(binderRepositoryProvider).createBinder(...)`, writes `onboardingCompleteKey: true` to `sharedPreferencesProvider`, invalidates `bindersProvider`, and navigates to `'/home'` via `context.go('/home')`.
- `[onboarding_screen.dart:_OnboardingScreenState.dispose]`: Disposes `_titleController` and `_customCollectionController`.

## Verification
- Run: `flutter test`
