# Theme

## Overview
The `lib/core/theme` module defines static `Color` palette constants in `AuraColors` and builds the Material 3 dark `ThemeData` via `AuraTheme.dark`.

## Interface
- `aura_colors.dart:AuraColors`: Abstract final class defining static const `Color` palette constants:
  - `obsidianVoid` (`0xFF06070B`)
  - `obsidianGlow` (`0xFF151621`)
  - `smokedCharcoal` (`0xFF12141E`)
  - `surfaceRaised` (`0xFF1B1E2A`)
  - `solarGold` (`0xFFFFD700`)
  - `champagneLight` (`0xFFF3DFA6`)
  - `champagneGold` (`0xFFE2C27A`)
  - `champagneDark` (`0xFFB8934A`)
  - `manaCyan` (`0xFF00E5FF`)
  - `psychicMagenta` (`0xFFFF007A`)
  - `emeraldAura` (`0xFF00FF87`)
  - `arcaneViolet` (`0xFF7A5CFF`)
  - `pureWhite` (`0xFFF8FAFC`)
  - `silverMuted` (`0xFF94A3B8`)
  - `mutedText` (`0xFFB4B7C3`)
  - `creamText` (`0xFFEDE6D6`)
- `aura_theme.dart:AuraTheme`: Abstract final class exposing `static ThemeData get dark`, returning a Material 3 dark `ThemeData` configured with `AuraColors`.

## Invariants
- None.

## Side Effects
- None.

## Verification
- Run: `flutter test`
