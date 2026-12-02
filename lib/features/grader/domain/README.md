# Grader Domain

## Overview
Implements pure centering geometry calculations and grading tier evaluations (PSA and BGS) from normalized outer and inner card border rectangles.

## Interface
- `CenteringRect` (`centering_calculator.dart`): Normalized rectangle (`left`, `top`, `right`, `bottom`) with `copyWith`.
- `PsaGradeTier` (`centering_calculator.dart`): Enum (`psa10`, `psa9`, `psa8`, `psa7OrLower`).
- `BgsGradeTier` (`centering_calculator.dart`): Enum (`bgs10Black`, `bgs10Pristine`, `bgs95GemMint`, `bgs9`, `bgs85OrLower`).
- `CenteringResult` (`centering_calculator.dart`): Computed `leftPercent`, `rightPercent`, `topPercent`, `bottomPercent`, `psaTier`, `bgsTier`, plus `worstAxisPercent` and `bestAxisMinorPercent`.
- `CenteringCalculator` (`centering_calculator.dart`): Static `calculate({required CenteringRect outerRect, required CenteringRect innerRect})` returning `CenteringResult`.

## Invariants
- Border thicknesses are clamped to `[0.0001, 1.0]` before computing ratios to prevent division by zero.
- Computed axis percentages (`leftPercent`/`rightPercent` and `topPercent`/`bottomPercent`) are clamped to `[1, 99]` and sum to `100` per axis.
- `psaTier` maps `worstMax`: `<= 55` -> `psa10`, `<= 60` -> `psa9`, `<= 65` -> `psa8`, otherwise `psa7OrLower`.
- `bgsTier` maps `worstMax`: `== 50` -> `bgs10Black`, `<= 52` -> `bgs10Pristine`, `<= 55` -> `bgs95GemMint`, `<= 60` -> `bgs9`, otherwise `bgs85OrLower`.

## Side Effects
- None.

## Verification
- Run: `flutter test`
