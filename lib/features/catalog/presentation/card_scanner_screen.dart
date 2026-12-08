import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/collections/collection_registry.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/utils/tcg_text_translator.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/catalog_repository.dart';
import '../domain/scan_card_parser.dart';
import '../providers/catalog_providers.dart';
import '../providers/scan_history_provider.dart';
import 'widgets/scan_history_sheet.dart';
import 'widgets/scanner_ar_hud.dart';

class CardScannerScreen extends ConsumerStatefulWidget {
  static const String manualPhotoSentinel = '__manual_photo__';

  const CardScannerScreen({
    required this.collectionLabel,
    this.provider,
    this.onCardAdded,
    this.initialAddedCount = 0,
    super.key,
  });

  final String collectionLabel;
  final CatalogProvider? provider;
  final Future<void> Function(CatalogResult card)? onCardAdded;
  final int initialAddedCount;

  @override
  ConsumerState<CardScannerScreen> createState() => _CardScannerScreenState();
}

class _CardScannerScreenState extends ConsumerState<CardScannerScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  bool _initializing = true;
  bool _processing = false;
  bool _streaming = false;
  bool _cameraUnavailable = false;
  bool _disposingCamera = false;
  bool _isDisposed = false;
  bool _initializingCamera = false;

  DateTime _lastStreamCheck = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _lastCatalogQueryAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _postAddPauseUntil = DateTime.fromMillisecondsSinceEpoch(0);
  String? _lastAttemptedQueryKey;
  List<CatalogResult> _detectedCandidates = const [];
  CardScanMatch? _detectedMatch;
  String _liveOcrHint = '';
  int _sessionAddedCount = 0;
  bool _flashCapture = false;
  CatalogResult? _lastAddedToast;

  @override
  void initState() {
    super.initState();
    _sessionAddedCount = widget.initialAddedCount;
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _disposeCameraSafely();
    } else if (state == AppLifecycleState.resumed &&
        _controller == null &&
        !_disposingCamera) {
      _initCamera();
    }
  }

  Future<void> _disposeCameraSafely() async {
    final controller = _controller;
    if (controller == null || _disposingCamera) return;
    _disposingCamera = true;
    _isDisposed = true;
    _controller = null;
    if (mounted) setState(() {});
    try {
      await _stopStreamSafelyFor(controller);
      await controller.dispose();
    } catch (_) {
    } finally {
      _disposingCamera = false;
    }
  }

  Future<void> _stopStreamSafelyFor(CameraController controller) async {
    if (_streaming) {
      try {
        await controller.stopImageStream();
      } catch (_) {}
      _streaming = false;
    }
  }

  Future<void> _initCamera() async {
    if (_initializingCamera || _disposingCamera || _controller != null) {
      return;
    }
    _initializingCamera = true;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _markCameraUnavailable();
        return;
      }
      final formatGroup = defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.nv21;
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: formatGroup,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _isDisposed = false;
        _initializing = false;
        _cameraUnavailable = false;
      });
      await _startOpticalStream();
    } on CameraException {
      _markCameraUnavailable();
    } on MissingPluginException {
      _markCameraUnavailable();
    } on PlatformException {
      _markCameraUnavailable();
    } finally {
      _initializingCamera = false;
    }
  }

  void _markCameraUnavailable() {
    if (mounted) {
      setState(() {
        _initializing = false;
        _cameraUnavailable = true;
      });
    }
  }

  Future<void> _startOpticalStream() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        _streaming ||
        widget.provider == null) {
      return;
    }
    try {
      await controller.startImageStream(_onCameraFrame);
      if (mounted) setState(() => _streaming = true);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('CardScannerScreen startImageStream fallback: $error');
      }
    }
  }

  Future<void> _stopStreamSafely() async {
    final controller = _controller;
    if (controller != null && _streaming) {
      try {
        await controller.stopImageStream();
      } catch (_) {}
    }
    _streaming = false;
  }

  Future<void> _onCameraFrame(CameraImage image) async {
    final notifier = ref.read(scanSessionProvider.notifier);
    notifier.clearCooldownIfExpired();
    final session = ref.read(scanSessionProvider);
    final now = DateTime.now();
    if (!mounted ||
        _processing ||
        _detectedCandidates.isNotEmpty ||
        session.isCoolingDown ||
        now.isBefore(_postAddPauseUntil) ||
        now.difference(_lastStreamCheck).inMilliseconds < 180) {
      return;
    }
    _lastStreamCheck = now;

    final inputImage = _buildInputImage(image);
    if (inputImage == null) return;

    _processing = true;
    try {
      final sensorOrientation =
          _controller?.description.sensorOrientation ?? 0;
      final isRotated = sensorOrientation == 90 || sensorOrientation == 270;
      final logicalFrameSize = isRotated
          ? Size(image.height.toDouble(), image.width.toDouble())
          : Size(image.width.toDouble(), image.height.toDouble());

      final mlKit = ref.read(mlKitServiceProvider);
      final lines = await mlKit.extractTextLinesFromInputImage(
            inputImage,
            logicalFrameSize: logicalFrameSize,
            languageCode: session.cardLanguage,
          );
      if (!mounted || widget.provider == null) return;

      final rawMatch = ScanCardParser.parse(lines, provider: widget.provider!);
      final hintParts = <String>[
        if (rawMatch.title.isNotEmpty) rawMatch.title,
        if (rawMatch.setCode != null) rawMatch.setCode!,
        if (rawMatch.collectorNumber != null) '#${rawMatch.collectorNumber}',
      ];
      final summary = hintParts.isNotEmpty
          ? hintParts.join(' · ')
          : (lines.isNotEmpty ? lines.first.text : '—');
      final nextHint = mlKit.lastError != null
          ? 'OCR ERR: ${mlKit.lastError}'
          : 'OCR (${lines.length}): $summary';
      if (nextHint != _liveOcrHint && mounted) {
        setState(() => _liveOcrHint = nextHint);
      }
      final resolvedMatch = rawMatch.hasExactIdentifiers
          ? rawMatch
          : notifier.ingestFrame(rawMatch);
      if (resolvedMatch == null) return;
      if (resolvedMatch.title.trim().length < 4 &&
          !resolvedMatch.hasExactIdentifiers) {
        return;
      }

      final queryKey =
          '${resolvedMatch.setCode ?? ''}:${resolvedMatch.collectorNumber ?? ''}:${resolvedMatch.title.toLowerCase()}';
      if (queryKey == _lastAttemptedQueryKey &&
          DateTime.now().difference(_lastCatalogQueryAt).inSeconds < 8) {
        return;
      }
      final minIntervalMs = resolvedMatch.hasExactIdentifiers ? 500 : 1500;
      if (DateTime.now().difference(_lastCatalogQueryAt).inMilliseconds <
          minIntervalMs) {
        return;
      }
      _lastCatalogQueryAt = DateTime.now();
      _lastAttemptedQueryKey = queryKey;

      await _resolveCatalogCandidates(resolvedMatch, silent: true);
    } finally {
      _processing = false;
    }
  }

  Future<void> _openManualSearchSheet() async {
    final provider = widget.provider;
    if (provider == null) return;
    await _stopStreamSafely();
    if (!mounted) return;
    final cardLang = ref.read(scanSessionProvider).cardLanguage;
    final selected = await showModalBottomSheet<CatalogResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.smokedCharcoal,
      builder: (_) => _ManualSearchSheet(
        provider: provider,
        languageCode: cardLang,
      ),
    );
    if (!mounted) return;
    if (selected != null) {
      ref.read(scanSessionProvider.notifier).recordMatchSuccess();
      setState(() {
        _detectedCandidates = [selected];
        _detectedMatch = CardScanMatch(title: selected.name);
      });
      return;
    }
    if (_detectedCandidates.isEmpty && !_isDisposed) {
      await _startOpticalStream();
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    final controller = _controller;
    if (controller == null || image.planes.isEmpty) return null;
    final rotation =
        InputImageRotationValue.fromRawValue(
          controller.description.sensorOrientation,
        ) ??
        InputImageRotation.rotation0deg;
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      if (kDebugMode) {
        debugPrint('CardScannerScreen dropped frame: format is null');
      }
      return null;
    }

    if (defaultTargetPlatform == TargetPlatform.android &&
        (format == InputImageFormat.yuv_420_888 || image.planes.length >= 3)) {
      final nv21 = _yuv420ToNv21(image);
      return InputImage.fromBytes(
        bytes: nv21,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.width,
        ),
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android &&
        format == InputImageFormat.nv21 &&
        image.planes.length == 2) {
      final nv21 = _compactNv21TwoPlanes(image);
      return InputImage.fromBytes(
        bytes: nv21,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.width,
        ),
      );
    }

    if (defaultTargetPlatform == TargetPlatform.android &&
        format == InputImageFormat.nv21 &&
        image.planes.length == 1) {
      final nv21 = _compactNv21OnePlane(image);
      return InputImage.fromBytes(
        bytes: nv21,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.nv21,
          bytesPerRow: image.width,
        ),
      );
    }

    final buffer = WriteBuffer();
    for (final plane in image.planes) {
      buffer.putUint8List(plane.bytes);
    }
    return InputImage.fromBytes(
      bytes: buffer.done().buffer.asUint8List(),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _yuv420ToNv21(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final uPlane = image.planes[1];
    final vPlane = image.planes[2];
    final nv21 = Uint8List(width * height + (width * height ~/ 2));

    var dst = 0;
    for (var row = 0; row < height; row++) {
      final rowStart = row * yPlane.bytesPerRow;
      nv21.setRange(dst, dst + width, yPlane.bytes, rowStart);
      dst += width;
    }

    final uvHeight = height ~/ 2;
    final uvWidth = width ~/ 2;
    final uPixelStride = uPlane.bytesPerPixel ?? 1;
    final vPixelStride = vPlane.bytesPerPixel ?? 1;

    for (var row = 0; row < uvHeight; row++) {
      final uRowStart = row * uPlane.bytesPerRow;
      final vRowStart = row * vPlane.bytesPerRow;
      for (var col = 0; col < uvWidth; col++) {
        final vIdx = vRowStart + col * vPixelStride;
        final uIdx = uRowStart + col * uPixelStride;
        nv21[dst++] = vIdx < vPlane.bytes.length ? vPlane.bytes[vIdx] : 128;
        nv21[dst++] = uIdx < uPlane.bytes.length ? uPlane.bytes[uIdx] : 128;
      }
    }
    return nv21;
  }

  Uint8List _compactNv21TwoPlanes(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final yPlane = image.planes[0];
    final vuPlane = image.planes[1];
    final nv21 = Uint8List(width * height + (width * height ~/ 2));

    var dst = 0;
    for (var row = 0; row < height; row++) {
      final start = row * yPlane.bytesPerRow;
      nv21.setRange(dst, dst + width, yPlane.bytes, start);
      dst += width;
    }

    final uvHeight = height ~/ 2;
    for (var row = 0; row < uvHeight; row++) {
      final start = row * vuPlane.bytesPerRow;
      final end = (start + width).clamp(0, vuPlane.bytes.length);
      final count = end - start;
      if (count > 0) {
        nv21.setRange(dst, dst + count, vuPlane.bytes, start);
        dst += count;
      }
    }
    return nv21;
  }

  Uint8List _compactNv21OnePlane(CameraImage image) {
    final width = image.width;
    final height = image.height;
    final plane = image.planes[0];
    final stride = plane.bytesPerRow;
    final totalRows = height + (height ~/ 2);
    final nv21 = Uint8List(width * totalRows);
    nv21.fillRange(width * height, nv21.length, 128);
    var dst = 0;
    for (var row = 0; row < totalRows; row++) {
      final start = row * stride;
      if (start < plane.bytes.length) {
        final end = (start + width).clamp(0, plane.bytes.length);
        final count = end - start;
        if (count > 0) {
          nv21.setRange(dst, dst + count, plane.bytes, start);
        }
      }
      dst += width;
    }
    return nv21;
  }

  Future<void> _resolveCatalogCandidates(
    CardScanMatch match, {
    required bool silent,
  }) async {
    final provider = widget.provider;
    if (provider == null) return;
    final notifier = ref.read(scanSessionProvider.notifier);
    final cardLang = ref.read(scanSessionProvider).cardLanguage;
    final gen = notifier.nextGeneration();

    try {
      final results = await ref
          .read(catalogRepositoryProvider)
          .resolveScanCandidate(
            provider: provider,
            title: match.title,
            setCode: match.setCode,
            collectorNumber: match.collectorNumber,
            isToken: match.isToken,
            artistName: match.artistName,
            powerToughness: match.powerToughness,
            rulesSnippet: match.rulesSnippet,
            copyrightYear: match.copyrightYear,
            cardLanguage: cardLang,
          );
      if (!mounted || !notifier.isCurrentGeneration(gen)) return;

      if (results.isEmpty) {
        notifier.recordNoMatch();
        if (!silent && match.title.isNotEmpty) {
          Navigator.of(context).pop(match.title);
        }
        return;
      }

      await _stopStreamSafely();
      HapticFeedback.mediumImpact();
      notifier.recordMatchSuccess();
      final ranked = ScanCardParser.rankCandidates(results, match);
      setState(() {
        _detectedCandidates = ranked;
        _detectedMatch = match;
      });
    } on CatalogRepositoryException catch (error) {
      if (!mounted || !notifier.isCurrentGeneration(gen)) return;
      if (error.type == CatalogErrorType.rateLimited) {
        notifier.recordRateLimited();
      } else {
        notifier.recordOffline();
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('CardScannerScreen resolve error: $error');
      }
      if (!silent && mounted && match.title.isNotEmpty) {
        Navigator.of(context).pop(match.title);
      }
    }
  }

  Future<void> _confirmSelection(CatalogResult selected, bool isFoil) async {
    final priceNormal = selected.metadata['priceNormal'] as double?;
    final priceFoil = selected.metadata['priceFoil'] as double?;
    final effectivePrice = isFoil
        ? priceFoil
        : (priceNormal ?? selected.estimatedPrice);

    final enriched = CatalogResult(
      collectionCode: selected.collectionCode,
      sourceType: selected.sourceType,
      externalId: selected.externalId,
      name: selected.name,
      imageUrl: selected.imageUrl,
      estimatedPrice: effectivePrice,
      metadata: {
        ...selected.metadata,
        'foil_hint': isFoil,
      },
    );
    ref.read(scanHistoryProvider.notifier).recordScan(enriched);

    if (widget.onCardAdded != null) {
      await widget.onCardAdded!(enriched);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() {
        _sessionAddedCount++;
        _flashCapture = true;
        _lastAddedToast = enriched;
        _detectedCandidates = const [];
        _detectedMatch = null;
        _liveOcrHint = '';
        _postAddPauseUntil = DateTime.now().add(const Duration(milliseconds: 350));
      });
      ref.read(scanSessionProvider.notifier).recordMatchSuccess();
      Future.delayed(const Duration(milliseconds: 280), () {
        if (mounted) setState(() => _flashCapture = false);
      });
      Future.delayed(const Duration(milliseconds: 1600), () {
        if (mounted && _lastAddedToast == enriched) {
          setState(() => _lastAddedToast = null);
        }
      });
      await _startOpticalStream();
      return;
    }
    Navigator.of(context).pop(enriched);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCameraSafely();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(scanSessionProvider);
    final controller = _controller;
    final hasPreview =
        controller != null &&
        controller.value.isInitialized &&
        !_isDisposed &&
        !_disposingCamera;
    final locked = _detectedCandidates.isNotEmpty && _detectedMatch != null;

    return Scaffold(
      backgroundColor: AuraColors.obsidianVoid,
      appBar: AppBar(
        title: Text(l10n.scannerHeadline(widget.collectionLabel)),
        actions: [
          IconButton(
            tooltip: l10n.scanHistoryTitle,
            icon: const Icon(Icons.history),
            onPressed: () async {
              await _stopStreamSafely();
              if (!context.mounted) return;
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => ScanHistorySheet(
                  onPromoteCard: widget.onCardAdded,
                ),
              );
              if (mounted && _detectedCandidates.isEmpty && !_isDisposed) {
                await _startOpticalStream();
              }
            },
          ),
          if (widget.onCardAdded != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  l10n.scannerDoneButton(_sessionAddedCount),
                  style: const TextStyle(
                    color: AuraColors.emeraldAura,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            )
          else if (_sessionAddedCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Chip(
                  label: Text(
                    '+$_sessionAddedCount',
                    style: const TextStyle(
                      color: AuraColors.emeraldAura,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _ScannerLanguageBar(
              selectedLanguage: session.cardLanguage,
              onSelect: (code) =>
                  ref.read(scanSessionProvider.notifier).setCardLanguage(code),
            ),
            if (locked)
              Expanded(
                child: ScannerDetectedArHud(
                  expandedMode: true,
                  candidates: _detectedCandidates,
                  scanMatch: _detectedMatch!,
                  onConfirm: _confirmSelection,
                  onRescan: () async {
                    setState(() {
                      _detectedCandidates = const [];
                      _detectedMatch = null;
                    });
                    ref.read(scanSessionProvider.notifier).recordMatchSuccess();
                    await _startOpticalStream();
                  },
                ),
              )
            else ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (hasPreview)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: CameraPreview(controller),
                        )
                      else
                        _CameraPlaceholder(
                          initializing: _initializing,
                          unavailable: _cameraUnavailable,
                        ),
                      ScannerZonalReticle(locked: locked, streaming: _streaming),
                      IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: _flashCapture ? 0.55 : 0.0,
                          duration: const Duration(milliseconds: 180),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AuraColors.solarGold,
                                width: 3,
                              ),
                              color: AuraColors.solarGold.withValues(
                                alpha: 0.25,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_lastAddedToast != null)
                        Positioned(
                          left: 12,
                          right: 12,
                          bottom: 14,
                          child: _CapturedCardToast(
                            card: _lastAddedToast!,
                            addedCount: _sessionAddedCount,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              _ScannerStatusFooter(
                streaming: _streaming,
                canSearchManually: widget.provider != null,
                status: session.effectiveStatus,
                liveOcrHint: _liveOcrHint,
                onManualSearch: _openManualSearchSheet,
                onManualPhoto: widget.onCardAdded == null
                    ? () => Navigator.of(context)
                        .pop(CardScannerScreen.manualPhotoSentinel)
                    : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CapturedCardToast extends ConsumerWidget {
  const _CapturedCardToast({required this.card, required this.addedCount});

  final CatalogResult card;
  final int addedCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formatUsd = ref.watch(formatUsdProvider);
    return Material(
      color: AuraColors.smokedCharcoal.withValues(alpha: 0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AuraColors.solarGold, width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: card.imageUrl.isNotEmpty
                  ? Image.network(
                      card.imageUrl,
                      width: 34,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox(
                        width: 34,
                        height: 48,
                        child: Icon(Icons.style_outlined, size: 20),
                      ),
                    )
                  : const SizedBox(
                      width: 34,
                      height: 48,
                      child: Icon(Icons.style_outlined, size: 20),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    TcgTextTranslator.displayCardName(
                      name: card.name,
                      metadata: card.metadata,
                      langCode: Localizations.localeOf(context).languageCode,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuraColors.pureWhite,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  if (card.estimatedPrice != null)
                    Text(
                      formatUsd(card.estimatedPrice!),
                      style: const TextStyle(
                        color: AuraColors.emeraldAura,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AuraColors.solarGold,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '+$addedCount',
                style: const TextStyle(
                  color: AuraColors.obsidianVoid,
                  fontWeight: FontWeight.w900,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScannerLanguageBar extends StatelessWidget {
  const _ScannerLanguageBar({
    required this.selectedLanguage,
    required this.onSelect,
  });

  final String selectedLanguage;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.scannerCardLangLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AuraColors.silverMuted,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          for (final code in const ['en', 'es', 'ja']) ...[
            ChoiceChip(
              visualDensity: VisualDensity.compact,
              label: Text(
                code.toUpperCase(),
                style: const TextStyle(fontSize: 11),
              ),
              selected: selectedLanguage == code,
              onSelected: (_) => onSelect(code),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _CameraPlaceholder extends StatelessWidget {
  const _CameraPlaceholder({
    required this.initializing,
    required this.unavailable,
  });

  final bool initializing;
  final bool unavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(22),
      ),
      alignment: Alignment.center,
      child: initializing
          ? const CircularProgressIndicator()
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                unavailable ? l10n.scannerCameraFallback : l10n.scannerSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AuraColors.mutedText),
              ),
            ),
    );
  }
}

class _ScannerStatusFooter extends StatelessWidget {
  const _ScannerStatusFooter({
    required this.streaming,
    required this.canSearchManually,
    required this.status,
    required this.liveOcrHint,
    required this.onManualSearch,
    this.onManualPhoto,
  });

  final bool streaming;
  final bool canSearchManually;
  final ScanStatusKind status;
  final String liveOcrHint;
  final VoidCallback onManualSearch;
  final VoidCallback? onManualPhoto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (message, color, icon) = switch (status) {
      ScanStatusKind.rateLimited => (
        l10n.scannerRateLimitCooldown,
        AuraColors.solarGold,
        Icons.hourglass_bottom,
      ),
      ScanStatusKind.offline => (
        l10n.scannerOfflineError,
        AuraColors.psychicMagenta,
        Icons.wifi_off,
      ),
      ScanStatusKind.noMatch => (
        l10n.scannerNoMatchHint,
        AuraColors.solarGold,
        Icons.search_off,
      ),
      ScanStatusKind.idle => (
        streaming ? l10n.liveAutoScanActive : l10n.scannerGuideHint,
        AuraColors.emeraldAura,
        Icons.sensors,
      ),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (liveOcrHint.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                liveOcrHint,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AuraColors.manaCyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withValues(alpha: 0.45)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (canSearchManually) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onManualSearch,
                    icon: const Icon(Icons.search, size: 18),
                    label: Text(l10n.scannerManualSearch),
                  ),
                ),
                if (status == ScanStatusKind.noMatch &&
                    onManualPhoto != null) ...[
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: onManualPhoto,
                    icon: const Icon(Icons.camera_alt_outlined, size: 18),
                    label: Text(l10n.modePhotoLabel),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ManualSearchSheet extends ConsumerStatefulWidget {
  const _ManualSearchSheet({
    required this.provider,
    required this.languageCode,
  });

  final CatalogProvider provider;
  final String languageCode;

  @override
  ConsumerState<_ManualSearchSheet> createState() => _ManualSearchSheetState();
}

class _ManualSearchSheetState extends ConsumerState<_ManualSearchSheet> {
  final _controller = TextEditingController();
  List<CatalogResult> _results = const [];
  bool _loading = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final query = _controller.text.trim();
    if (query.isEmpty || _loading) return;
    setState(() {
      _loading = true;
      _errorText = null;
    });
    try {
      final results = await ref
          .read(catalogRepositoryProvider)
          .search(
            provider: widget.provider,
            query: query,
            languageCode: widget.languageCode,
          );
      if (mounted) {
        setState(() => _results = results);
      }
    } on CatalogRepositoryException catch (error) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        setState(() {
          _errorText = error.type == CatalogErrorType.rateLimited
              ? l10n.scannerRateLimitCooldown
              : l10n.scannerOfflineError;
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.62,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _runSearch(),
                    decoration: InputDecoration(
                      labelText: l10n.scannerManualSearch,
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: _runSearch,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_loading)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else if (_errorText != null)
              Expanded(
                child: Center(
                  child: Text(
                    _errorText!,
                    style: const TextStyle(color: AuraColors.solarGold),
                  ),
                ),
              )
            else if (_results.isEmpty)
              Expanded(
                child: Center(
                  child: Text(
                    l10n.scannerNoMatchHint,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AuraColors.silverMuted),
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.separated(
                  itemCount: _results.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = _results[index];
                    final exp = item.metadata['expansion']?.toString() ?? '';
                    final num = item.metadata['number']?.toString();
                    final sub = num != null ? '$exp · #$num' : exp;
                    return ListTile(
                      leading: SizedBox(
                        width: 36,
                        height: 50,
                        child: Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) =>
                              const Icon(Icons.style, size: 22),
                        ),
                      ),
                      title: Text(
                        TcgTextTranslator.displayCardName(
                          name: item.name,
                          metadata: item.metadata,
                          langCode: Localizations.localeOf(context).languageCode,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        sub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => Navigator.of(context).pop(item),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
