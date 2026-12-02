# Grader Data

## Overview
Provides daily usage quota tracking and persistence for the card pre-grader feature, enforcing free-tier daily limits while allowing unlimited evaluations for Pro and Admin profiles.

## Interface
- `GraderQuotaState` (`grader_quota_service.dart`): Immutable state object exposing `usedToday`, `dailyLimit`, `isUnlimited`, `remaining`, and `canGrade`.
- `GraderQuotaService` (`grader_quota_service.dart`): Service with `freeDailyLimit` (`2`), `readState(ProfileModel? profile)`, and `consumeAttempt(ProfileModel? profile)`.
- `graderQuotaServiceProvider` (`grader_quota_service.dart`): Riverpod `Provider<GraderQuotaService>` backed by `sharedPreferencesProvider`.

## Invariants
- Free users are limited to `GraderQuotaService.freeDailyLimit` (`2`) attempts per local calendar day (`YYYY-MM-DD`).
- Profiles with `isPro == true` or `isAdmin == true` have `isUnlimited == true` and bypass quota consumption.
- `GraderQuotaState.remaining` is clamped to `[0, dailyLimit]` for non-unlimited users.
- Stored usage resets to `0` when the persisted `grader_quota_date` differs from the current date.

## Side Effects
- `GraderQuotaService.consumeAttempt` writes `grader_quota_date` (`String`) and `grader_quota_count` (`int`) to `SharedPreferences` for non-unlimited users.

## Verification
- Run: `flutter test`
