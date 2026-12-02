# Grader

## Overview
Feature module for card centering pre-grading, combining normalized border geometry calculation, daily free-tier quota enforcement, and an interactive calibration and result-sharing UI.

## Subdirectories & Boundaries
- `data`: [./data/README.md](./data/README.md) - Daily free-tier pre-grader quota tracking and `SharedPreferences` persistence (`GraderQuotaService`).
- `domain`: [./domain/README.md](./domain/README.md) - Pure centering ratio calculation and PSA/BGS grade tier evaluation (`CenteringCalculator`).
- `presentation`: [./presentation/README.md](./presentation/README.md) - Interactive pre-grader calibration screen (`PreGraderScreen`) and [./presentation/widgets/README.md](./presentation/widgets/README.md) UI components.
