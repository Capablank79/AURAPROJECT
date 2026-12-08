import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/providers/app_providers.dart';
import '../../../core/services/media_storage_service.dart';
import '../../../core/services/ml_kit_service.dart';
import '../../../core/utils/image_compressor.dart';
import '../../binder/providers/binder_providers.dart';
import '../data/catalog_repository.dart';
import '../data/http_catalog_repository.dart';
import '../data/mock_card_strategy_repository.dart';
import '../data/repositories/card_strategy_repository.dart';
import '../domain/scan_card_parser.dart';

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => HttpCatalogRepository(),
);

final imagePickerProvider = Provider<ImagePicker>((ref) => ImagePicker());

final imageCompressorProvider = Provider<ImageCompressor>(
  (ref) => const AuraImageCompressor(),
);

final mediaStorageServiceProvider = Provider<MediaStorageService>(
  (ref) => MockMediaStorageService(),
);

final mlKitServiceProvider = Provider<MlKitService>((ref) {
  final service = DeviceMlKitService();
  ref.onDispose(service.dispose);
  return service;
});

final cardStrategyRepositoryProvider = Provider<CardStrategyRepository>(
  (ref) => MockCardStrategyRepository(
    binderRepository: ref.watch(binderRepositoryProvider),
  ),
);

/// Contador diario simulado de análisis Aura AI (máx. 3/día en plan gratuito).
final aiDailyUsageProvider = StateProvider<int>((ref) => 0);

enum ScanStatusKind { idle, rateLimited, offline, noMatch }

class ScanSessionState {
  const ScanSessionState({
    this.cardLanguage = 'en',
    this.status = ScanStatusKind.idle,
    this.cooldownUntil,
    this.consecutiveNoMatch = 0,
  });

  final String cardLanguage;
  final ScanStatusKind status;
  final DateTime? cooldownUntil;
  final int consecutiveNoMatch;

  bool get isCoolingDown =>
      cooldownUntil != null && DateTime.now().isBefore(cooldownUntil!);

  ScanStatusKind get effectiveStatus =>
      (status == ScanStatusKind.rateLimited && !isCoolingDown)
      ? ScanStatusKind.idle
      : status;

  ScanSessionState copyWith({
    String? cardLanguage,
    ScanStatusKind? status,
    DateTime? cooldownUntil,
    bool clearCooldown = false,
    int? consecutiveNoMatch,
  }) {
    return ScanSessionState(
      cardLanguage: cardLanguage ?? this.cardLanguage,
      status: status ?? this.status,
      cooldownUntil: clearCooldown
          ? null
          : (cooldownUntil ?? this.cooldownUntil),
      consecutiveNoMatch: consecutiveNoMatch ?? this.consecutiveNoMatch,
    );
  }
}

class ScanSessionController extends Notifier<ScanSessionState> {
  static const Duration rateLimitCooldown = Duration(seconds: 10);

  final ScanFrameStabilizer _stabilizer = ScanFrameStabilizer();
  int _generation = 0;

  @override
  ScanSessionState build() {
    var appLang = 'en';
    try {
      appLang = ref.watch(appLocaleProvider).languageCode;
    } catch (_) {}
    final initialLang = switch (appLang) {
      'es' || 'ja' => appLang,
      _ => 'en',
    };
    return ScanSessionState(cardLanguage: initialLang);
  }

  int get currentGeneration => _generation;

  int nextGeneration() {
    _generation += 1;
    return _generation;
  }

  bool isCurrentGeneration(int gen) => gen == _generation;

  CardScanMatch? ingestFrame(CardScanMatch rawMatch) =>
      _stabilizer.ingest(rawMatch);

  void resetStabilizer() => _stabilizer.reset();

  void setCardLanguage(String code) {
    if (code == state.cardLanguage) return;
    _stabilizer.reset();
    nextGeneration();
    state = state.copyWith(
      cardLanguage: code,
      status: ScanStatusKind.idle,
      consecutiveNoMatch: 0,
      clearCooldown: true,
    );
  }

  void recordRateLimited() {
    state = state.copyWith(
      status: ScanStatusKind.rateLimited,
      cooldownUntil: DateTime.now().add(rateLimitCooldown),
    );
  }

  void recordOffline() {
    state = state.copyWith(status: ScanStatusKind.offline);
  }

  void recordNoMatch() {
    final nextCount = state.consecutiveNoMatch + 1;
    state = state.copyWith(
      consecutiveNoMatch: nextCount,
      status: nextCount >= 3 ? ScanStatusKind.noMatch : state.status,
    );
  }

  void recordMatchSuccess() {
    _stabilizer.reset();
    state = state.copyWith(
      status: ScanStatusKind.idle,
      consecutiveNoMatch: 0,
      clearCooldown: true,
    );
  }

  void clearCooldownIfExpired() {
    if (state.status == ScanStatusKind.rateLimited && !state.isCoolingDown) {
      state = state.copyWith(status: ScanStatusKind.idle, clearCooldown: true);
    }
  }

  void clearStatus() {
    state = state.copyWith(
      status: ScanStatusKind.idle,
      consecutiveNoMatch: 0,
      clearCooldown: true,
    );
  }
}

final scanSessionProvider =
    NotifierProvider<ScanSessionController, ScanSessionState>(
      ScanSessionController.new,
    );
