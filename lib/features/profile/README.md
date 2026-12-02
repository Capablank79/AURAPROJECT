# Profile Feature

## Overview
Feature module encapsulating user profile management, portfolio valuation, slot/subscription store monetization, localization/currency preferences, and item moderation reporting.

## Subdirectories & Boundaries
- Profile Data: [./data/README.md](./data/README.md) - Repository interface (`ReportRepository`) and in-memory mock (`MockReportRepository`) for creating, listing, and updating moderation reports.
- Profile Presentation: [./presentation/README.md](./presentation/README.md) - `ProfileScreen`, `showModerationSheet`, and reusable profile cards for identity, valuation, space bank/store, badges, and country/currency selection.
