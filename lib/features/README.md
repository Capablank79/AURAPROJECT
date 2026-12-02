# features

## Overview
Feature-first application modules for AuraDeck, isolating data repositories, domain logic, Riverpod providers, and presentation screens/widgets per product vertical.

## Subdirectories & Boundaries
- `auth`: [./auth/README.md](./auth/README.md) - Authentication repository contracts, mock session store, Riverpod auth state, and `AuthScreen`.
- `binder`: [./binder/README.md](./binder/README.md) - Binder and item showcase management, interactive pocket grids, gyroscope foil shaders, and portfolio valuation.
- `catalog`: [./catalog/README.md](./catalog/README.md) - Online TCG catalog search, live camera/AR card scanner, WebP physical uploads, deck builder, and solo Goldfish playtester.
- `grader`: [./grader/README.md](./grader/README.md) - Card centering pre-grader with normalized border geometry, daily free-tier quota tracking, and shareable result cards.
- `onboarding`: [./onboarding/README.md](./onboarding/README.md) - First-run locale selection, auth handoff, collection spec selection, and initial binder creation (`OnboardingScreen`).
- `profile`: [./profile/README.md](./profile/README.md) - Collector profile settings, currency/country preferences, slot/Pro store purchases, and admin moderation reports.
