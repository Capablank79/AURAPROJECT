# `lib/core/services/`

Platform & media services.

- `audio_bgm_service.dart`: `BgmController` (`bgmProvider`) manages optional looping background music (`assets/audio/vault_bgm.wav`) persisted in `SharedPreferences` (`auradeck_bgm_enabled_v1`), automatically pausing on `AppLifecycleState.paused`/`inactive`.
- `billing_service.dart`: Entitlements & Aura Pro billing abstraction.
- `ml_kit_service.dart`: On-device OCR and translation services.
