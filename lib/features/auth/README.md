# Auth Feature

## Overview
Authentication feature module containing the repository contract and mock data source, Riverpod state providers, and sign-in presentation screen.

## Subdirectories & Boundaries
- `data`: [data](./data/README.md) - `MockAuthRepository` and `./data/repositories/README.md` (`AuthRepository`, `AuthRepositoryException`) for authentication contracts and in-memory session simulation.
- `presentation`: [presentation](./presentation/README.md) - `AuthScreen` UI for Google, Apple, and email sign-in, language selection, and guest provisional deck navigation.
- `providers`: [providers](./providers/README.md) - `authRepositoryProvider`, `authStateProvider`, and `AuthController` managing `ProfileModel?` session state.
