import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../../core/collections/collection_registry.dart';
import '../../../core/services/ml_kit_service.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/utils/card_art_hasher.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/catalog_repository.dart';
import '../providers/catalog_providers.dart';
import '../providers/scan_history_provider.dart';
import 'widgets/scan_history_sheet.dart';
import 'widgets/scanner_ar_hud.dart';

class CardScannerScreen extends ConsumerStatefulWidget {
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

  DateTime _lastStreamCheck = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _rateLimitUntil = DateTime.fromMillisecondsSinceEpoch(0);
  String? _pendingStableTitle;
  int _stabilityHits = 0;

  List<CatalogResult> _detectedCandidates = const [];
  CardScanMatch? _detectedMatch;
  String? _proofImageUrl;
  int _sessionAddedCount = 0;
  int? _capturedArtHash;
  bool _detectedFoil = false;
  bool _disposingCamera = false;
  bool _isDisposed = false;
  bool _initializingCamera = false;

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
    if (mounted) {
      setState(() {});
    }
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
        if (mounted) {
          setState(() {
            _initializing = false;
            _cameraUnavailable = true;
          });
        }
        return;
      }
      final formatGroup = defaultTargetPlatform == TargetPlatform.iOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.nv21;
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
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
      if (mounted) {
        setState(() => _streaming = true);
      }
    } catch (_) {
      // Si el emulador no soporta startImageStream, queda activo el disparo manual.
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
    if (!mounted || _processing || _detectedCandidates.isNotEmpty) {
      return;
    }
    final now = DateTime.now();
    if (now.isBefore(_rateLimitUntil) ||
        now.difference(_lastStreamCheck).inMilliseconds < 450) {
      return;
    }
    _lastStreamCheck = now;

    final inputImage = _buildInputImage(image);
    if (inputImage == null) {
      return;
    }
    _processing = true;
    try {
      final hasY = image.planes.isNotEmpty;
      final dHash = hasY
          ? CardArtHasher.computeLuminanceDHash(
              yPlane: image.planes.first.bytes,
              width: image.width,
              height: image.height,
              bytesPerRow: image.planes.first.bytesPerRow,
            )
          : 0;
      final detectedFoil = hasY
          ? CardArtHasher.detectFoilFromYPlane(
              yPlane: image.planes.first.bytes,
              width: image.width,
              height: image.height,
              bytesPerRow: image.planes.first.bytesPerRow,
            )
          : false;
      final sensorOrientation =
          _controller?.description.sensorOrientation ?? 0;
      final isRotated = sensorOrientation == 90 || sensorOrientation == 270;
      final logicalFrameSize = isRotated
          ? Size(image.height.toDouble(), image.width.toDouble())
          : Size(image.width.toDouble(), image.height.toDouble());
      final lang = Localizations.localeOf(context).languageCode;
      final match = await ref
          .read(mlKitServiceProvider)
          .extractCardDataFromInputImage(
            inputImage,
            frameSize: logicalFrameSize,
            languageCode: lang,
          );
      if (!mounted || match.title.isEmpty) {
        return;
      }

      // Estabilidad tipo MagicFrame: confirma inmediato si leyó Set/Número,
      // o al repetir el mismo título en 2 frames consecutivos.
      final normalized = match.title.toLowerCase();
      final highConfidence =
          match.collectorNumber != null || match.setCode != null;
      if (highConfidence || _pendingStableTitle == normalized) {
        _stabilityHits++;
      } else {
        _pendingStableTitle = normalized;
        _stabilityHits = 1;
      }
      if (!highConfidence && _stabilityHits < 2) {
        return;
      }

      await _resolveCatalogCandidates(
        match,
        artHash: dHash,
        detectedFoil: detectedFoil,
        silent: true,
      );
    } finally {
      _processing = false;
    }
  }

  InputImage? _buildInputImage(CameraImage image) {
    final controller = _controller;
    if (controller == null || image.planes.isEmpty) {
      return null;
    }
    final rotation =
        InputImageRotationValue.fromRawValue(
          controller.description.sensorOrientation,
        ) ??
        InputImageRotation.rotation0deg;
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) {
      return null;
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeCameraSafely();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final controller = _controller;
    final hasPreview =
        controller != null &&
        controller.value.isInitialized &&
        !_isDisposed &&
        !_disposingCamera &&
        mounted;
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
          if (_sessionAddedCount > 0)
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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (hasPreview)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(22),
                        child: CameraPreview(controller),
                      )
                    else
                      Container(
                        decoration: BoxDecoration(
                          color: AuraColors.smokedCharcoal,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        alignment: Alignment.center,
                        child: _initializing
                            ? const CircularProgressIndicator()
                            : Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(
                                  _cameraUnavailable
                                      ? l10n.scannerCameraFallback
                                      : l10n.scannerSubtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AuraColors.mutedText,
                                  ),
                                ),
                              ),
                      ),
                    ScannerZonalReticle(locked: locked, streaming: _streaming),
                  ],
                ),
              ),
            ),
            if (locked)
              ScannerDetectedArHud(
                candidates: _detectedCandidates,
                scanMatch: _detectedMatch!,
                hasProofPhoto: _proofImageUrl != null,
                detectedFoil: _detectedFoil,
                onConfirm: _confirmSelection,
                onRescan: () async {
                  setState(() {
                    _detectedCandidates = const [];
                    _detectedMatch = null;
                    _proofImageUrl = null;
                    _pendingStableTitle = null;
                    _stabilityHits = 0;
                  });
                  await _startOpticalStream();
                },
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AuraColors.emeraldAura.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AuraColors.emeraldAura.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.sensors,
                            size: 18,
                            color: AuraColors.emeraldAura,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _streaming
                                  ? l10n.liveAutoScanActive
                                  : l10n.scannerGuideHint,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AuraColors.emeraldAura,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _resolveCatalogCandidates(
    CardScanMatch match, {
    int? artHash,
    bool detectedFoil = false,
    String? proofUrl,
    required bool silent,
  }) async {
    final provider = widget.provider;
    if (provider != null) {
      try {
        final locale = Localizations.localeOf(context).languageCode;
        final results = await ref
            .read(catalogRepositoryProvider)
            .search(provider: provider, query: match.title, languageCode: locale);
        if (mounted && results.isNotEmpty) {
          await _stopStreamSafely();
          HapticFeedback.mediumImpact();
          final ranked = CardArtHasher.rankCandidates(
            results,
            match,
            capturedArtHash: artHash,
          );
          if (ranked.isNotEmpty) {
            ref.read(scanHistoryProvider.notifier).recordScan(ranked.first);
          }
          setState(() {
            _detectedCandidates = ranked;
            _detectedMatch = match;
            _capturedArtHash = artHash;
            _detectedFoil = detectedFoil;
            _proofImageUrl = proofUrl;
          });
          return;
        }
      } on CatalogRepositoryException catch (error) {
        if (error.type == CatalogErrorType.rateLimited) {
          _rateLimitUntil = DateTime.now().add(const Duration(seconds: 8));
        }
        if (silent) return;
      } catch (_) {
        if (silent) {
          return;
        }
      }
    }
    if (!silent && mounted) {
      Navigator.of(context).pop(match.title);
    }
  }

  Future<void> _confirmSelection(CatalogResult selected, bool isFoil) async {
    final match = _detectedMatch;
    final enrichedMeta = <String, dynamic>{
      ...selected.metadata,
      'foil_hint': isFoil,
      if (match != null) 'centering_ratio': match.centeringRatio,
      if (match != null) 'estimated_grade': match.estimatedGrade,
      if (_capturedArtHash != null && _capturedArtHash != 0)
        'art_dhash': _capturedArtHash,
      if (_proofImageUrl != null) 'proof_image_url': _proofImageUrl,
    };
    final enriched = CatalogResult(
      collectionCode: selected.collectionCode,
      sourceType: selected.sourceType,
      externalId: selected.externalId,
      name: selected.name,
      imageUrl: selected.imageUrl,
      estimatedPrice: isFoil && selected.estimatedPrice != null
          ? double.parse((selected.estimatedPrice! * 1.35).toStringAsFixed(2))
          : selected.estimatedPrice,
      metadata: enrichedMeta,
    );
    if (widget.onCardAdded != null) {
      await widget.onCardAdded!(enriched);
      if (!mounted) {
        return;
      }
      HapticFeedback.lightImpact();
      setState(() {
        _sessionAddedCount++;
        _detectedCandidates = const [];
        _detectedMatch = null;
        _proofImageUrl = null;
        _pendingStableTitle = null;
        _stabilityHits = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 1200),
          content: Text('${enriched.name} (+$_sessionAddedCount)'),
        ),
      );
      await _startOpticalStream();
      return;
    }
    Navigator.of(context).pop(enriched);
  }
}
