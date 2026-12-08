import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'fullscreen_card_viewer.dart';

typedef HoloFoilCardWidget = HolographicItemCard;

/// Shared sensor (EMA + deadzone) and pointer-tilt wrapper so both the detail
/// card and the fullscreen viewer tilt smoothly without GestureArena conflicts.
class HolographicTiltWrapper extends StatefulWidget {
  const HolographicTiltWrapper({
    required this.enabled,
    required this.builder,
    this.previewTilt = false,
    super.key,
  });

  final bool enabled;
  final bool previewTilt;
  final Widget Function(
    BuildContext context,
    double tiltX,
    double tiltY,
    bool sensorAvailable,
  ) builder;

  @override
  State<HolographicTiltWrapper> createState() => _HolographicTiltWrapperState();
}

class _HolographicTiltWrapperState extends State<HolographicTiltWrapper> {
  StreamSubscription<AccelerometerEvent>? _subscription;
  double? _baselineX;
  double? _baselineY;
  int _calibrationSamples = 0;
  double _smoothX = 0;
  double _smoothY = 0;
  double _x = 0;
  double _y = 0;
  bool _sensorAvailable = false;

  static const double _emaAlpha = 0.25;
  static const double _deadzone = 0.01;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reducedMotion = MediaQuery.disableAnimationsOf(context);
      if (widget.enabled && !reducedMotion) {
        _listenToSensor();
      }
    });
  }

  @override
  void didUpdateWidget(covariant HolographicTiltWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled != oldWidget.enabled) {
      if (widget.enabled && !MediaQuery.disableAnimationsOf(context)) {
        if (_subscription == null) _listenToSensor();
      } else {
        _subscription?.cancel();
        _subscription = null;
      }
    }
  }

  void _listenToSensor() {
    try {
      _subscription = accelerometerEventStream(
        samplingPeriod: SensorInterval.gameInterval,
      ).listen(
        (event) {
          if (!mounted) return;
          if (_calibrationSamples < 3) {
            _baselineX = _baselineX == null
                ? event.y
                : (_baselineX! + event.y) / 2;
            _baselineY = _baselineY == null
                ? event.x
                : (_baselineY! + event.x) / 2;
            _calibrationSamples++;
          }

          final rawTiltX = ((event.y - _baselineX!) / 6.5).clamp(-0.26, 0.26);
          final rawTiltY = (-(event.x - _baselineY!) / 6.5).clamp(-0.26, 0.26);

          _smoothX = _smoothX * (1 - _emaAlpha) + rawTiltX * _emaAlpha;
          _smoothY = _smoothY * (1 - _emaAlpha) + rawTiltY * _emaAlpha;

          final deltaX = (_smoothX - _x).abs();
          final deltaY = (_smoothY - _y).abs();
          if (!_sensorAvailable ||
              deltaX >= _deadzone ||
              deltaY >= _deadzone) {
            setState(() {
              _sensorAvailable = true;
              if (deltaX >= _deadzone) _x = _smoothX;
              if (deltaY >= _deadzone) _y = _smoothY;
            });
          }
        },
        onError: (_) {
          if (mounted) {
            setState(() => _sensorAvailable = false);
          }
        },
      );
    } on MissingPluginException {
      _sensorAvailable = false;
    } on PlatformException {
      _sensorAvailable = false;
    }
  }

  void _onPointerMove(PointerMoveEvent event) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) return;
    setState(() {
      _x = (_x - event.delta.dy * 0.005).clamp(-0.26, 0.26);
      _y = (_y + event.delta.dx * 0.005).clamp(-0.26, 0.26);
    });
  }

  void _resetTilt() {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) return;
    if (_x == 0 && _y == 0) return;
    setState(() {
      _x = 0;
      _y = 0;
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final animated = widget.enabled && !reducedMotion;
    final x = !animated ? 0.0 : (widget.previewTilt ? 0.14 : _x);
    final y = !animated ? 0.0 : (widget.previewTilt ? -0.12 : _y);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerMove: animated ? _onPointerMove : null,
      onPointerUp: animated ? (_) => _resetTilt() : null,
      onPointerCancel: animated ? (_) => _resetTilt() : null,
      child: widget.builder(context, x, y, _sensorAvailable),
    );
  }
}

class HolographicItemCard extends StatefulWidget {
  const HolographicItemCard({
    required this.item,
    required this.isFoil,
    super.key,
  });

  final ItemModel item;
  final bool isFoil;

  @override
  State<HolographicItemCard> createState() => _HolographicItemCardState();
}

class _HolographicItemCardState extends State<HolographicItemCard> {
  bool _previewGlow = false;
  bool _showProofPhoto = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final verified = widget.item.isPhysicallyVerified;
    final showFoil = widget.isFoil;
    final animated = showFoil && !reducedMotion;
    final proofUrl = widget.item.metadata['proof_image_url']?.toString();
    final activeUrl = (_showProofPhoto && proofUrl != null && proofUrl.isNotEmpty)
        ? proofUrl
        : widget.item.imageUrl;

    return HolographicTiltWrapper(
      enabled: showFoil,
      previewTilt: _previewGlow,
      builder: (context, x, y, sensorAvailable) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Column(
              children: [
                GestureDetector(
                  onTap: () => showFullscreenCardViewer(
                    context,
                    item: widget.item,
                    imageUrl: activeUrl,
                    showFoil: showFoil,
                  ),
                  child: RepaintBoundary(
                    child: Transform(
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0014)
                        ..rotateX(animated ? x : 0)
                        ..rotateY(animated ? y : 0),
                      alignment: Alignment.center,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (showFoil
                                ? AuraColors.solarGold
                                : AuraColors.obsidianVoid)
                            .withValues(alpha: showFoil ? 0.28 : 0.45),
                        blurRadius: showFoil ? 22 : 14,
                        offset: animated
                            ? Offset(-y * 45, x * 45)
                            : const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.item.hasSlab) _SlabCapsuleHeader(item: widget.item),
                      AspectRatio(
                        aspectRatio: 0.714,
                        child: Semantics(
                          image: true,
                          label: l10n.itemImageDescription(widget.item.name),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(
                                    widget.item.hasSlab ? 4 : 20,
                                  ),
                                  bottom: const Radius.circular(20),
                                ),
                                child: HoloFoilImageEffect(
                                  enabled: showFoil,
                                  tiltX: x,
                                  tiltY: y,
                                  child: activeUrl.startsWith('mock://')
                                      ? AuraCardCrestPlaceholder(
                                          name: widget.item.name,
                                        )
                                      : AuraCardImage(
                                          imageUrl: activeUrl,
                                          fallbackImageUrl: widget
                                              .item
                                              .metadata['fallbackImageUrl']
                                              ?.toString(),
                                          fit: BoxFit.cover,
                                          placeholder:
                                              AuraCardCrestPlaceholder(
                                            name: widget.item.name,
                                          ),
                                        ),
                                ),
                              ),
                              if (showFoil)
                                HoloFoilSpecularLayer(
                                  tiltX: x,
                                  tiltY: y,
                                  topRadius: widget.item.hasSlab ? 4 : 20,
                                ),
                            if (!verified)
                              Align(
                                alignment: Alignment.bottomCenter,
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 10,
                                  ),
                                  color: AuraColors.obsidianVoid.withValues(
                                    alpha: 0.85,
                                  ),
                                  child: Text(
                                    '☁️ ${l10n.apiReferenceWatermark}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: AuraColors.psychicMagenta,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 10,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                            Positioned(
                              top: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: AuraColors.obsidianVoid.withValues(
                                    alpha: 0.72,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.fullscreen,
                                  size: 18,
                                  color: AuraColors.champagneGold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                ),
              ),
              ),
            ),
            if (proofUrl != null && proofUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              SegmentedButton<bool>(
                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.auto_awesome_outlined, size: 15),
                    label: Text(l10n.viewOfficialArtToggle),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.camera_alt_outlined, size: 15),
                    label: Text(l10n.viewProofPhotoToggle),
                  ),
                ],
                selected: {_showProofPhoto},
                onSelectionChanged: (v) =>
                    setState(() => _showProofPhoto = v.first),
              ),
            ],
            if (showFoil) ...[
              const SizedBox(height: 12),
              Text(
                sensorAvailable
                    ? l10n.gyroscopeActive
                    : l10n.gyroscopeFallback,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AuraColors.mutedText),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _previewGlow = !_previewGlow),
                icon: Icon(
                  _previewGlow ? Icons.visibility_off : Icons.visibility,
                ),
                label: Text(
                  _previewGlow
                      ? l10n.staticViewButton
                      : l10n.previewShineButton,
                ),
              ),
            ],
          ],
        ),
      ),
    );
      },
    );
  }
}

/// Applies real `BlendMode.colorDodge` prismatic foil illumination directly onto
/// the card artwork so highlights glow metallically while dark ink stays crisp.
class HoloFoilImageEffect extends StatelessWidget {
  const HoloFoilImageEffect({
    required this.child,
    required this.enabled,
    required this.tiltX,
    required this.tiltY,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final double tiltX;
  final double tiltY;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    final angle = (tiltX == 0 && tiltY == 0)
        ? 125 * math.pi / 180
        : math.atan2(tiltX, tiltY) + math.pi / 2;
    final shiftX = (tiltY * 5.2).clamp(-1.6, 1.6);
    final shiftY = (tiltX * 5.2).clamp(-1.6, 1.6);

    return ShaderMask(
      blendMode: BlendMode.colorDodge,
      shaderCallback: (bounds) => LinearGradient(
        transform: GradientRotation(angle),
        begin: Alignment(-1.3 + shiftX, -1.3 + shiftY),
        end: Alignment(1.3 + shiftX, 1.3 + shiftY),
        colors: const [
          Color(0x00000000),
          Color(0x4800E5FF),
          Color(0x6200E5FF),
          Color(0x66FF007A),
          Color(0x6CFFD700),
          Color(0x5800FF87),
          Color(0x489D4EDD),
          Color(0x00000000),
        ],
        stops: const [0.06, 0.20, 0.34, 0.49, 0.63, 0.76, 0.88, 0.98],
      ).createShader(bounds),
      child: child,
    );
  }
}

class HoloFoilSpecularLayer extends StatelessWidget {
  const HoloFoilSpecularLayer({
    required this.tiltX,
    required this.tiltY,
    this.topRadius = 20,
    this.bottomRadius = 20,
    this.showBorder = true,
    super.key,
  });

  final double tiltX;
  final double tiltY;
  final double topRadius;
  final double bottomRadius;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: Radius.circular(topRadius),
      bottom: Radius.circular(bottomRadius),
    );
    final angle = (tiltX == 0 && tiltY == 0)
        ? 125 * math.pi / 180
        : math.atan2(tiltX, tiltY) + math.pi / 2;
    final shiftX = (tiltY * 5.5).clamp(-1.8, 1.8);
    final shiftY = (tiltX * 5.5).clamp(-1.8, 1.8);

    return IgnorePointer(
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Micro-textura diagonal de lámina foil sin shaders externos
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment(-0.88, -0.88),
                  tileMode: TileMode.repeated,
                  colors: [
                    Color(0x16FFFFFF),
                    Color(0x00FFFFFF),
                    Color(0x1000E5FF),
                    Color(0x00FFFFFF),
                  ],
                  stops: [0.0, 0.25, 0.5, 0.75],
                ),
              ),
            ),
            // Haz prismático especular que cruza la carta al inclinarla
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  transform: GradientRotation(angle),
                  begin: Alignment(-1.4 + shiftX, -1.4 + shiftY),
                  end: Alignment(1.4 + shiftX, 1.4 + shiftY),
                  colors: [
                    AuraColors.manaCyan.withValues(alpha: 0.0),
                    AuraColors.manaCyan.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.24),
                    AuraColors.solarGold.withValues(alpha: 0.20),
                    AuraColors.psychicMagenta.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.0),
                  ],
                  stops: const [0.15, 0.34, 0.48, 0.60, 0.74, 0.90],
                ),
              ),
            ),
            // Destello radial concentrado (Glare) que sigue el ángulo de luz
            DecoratedBox(
              decoration: BoxDecoration(
                border: showBorder
                    ? Border.all(color: AuraColors.champagneLight, width: 2.0)
                    : null,
                borderRadius: radius,
                gradient: RadialGradient(
                  center: Alignment(
                    (-tiltY * 4.2).clamp(-0.95, 0.95),
                    (-tiltX * 4.2).clamp(-0.95, 0.95),
                  ),
                  radius: 0.72,
                  colors: [
                    Colors.white.withValues(alpha: 0.44),
                    Colors.white.withValues(alpha: 0.10),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.38, 1.0],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlabCapsuleHeader extends StatelessWidget {
  const _SlabCapsuleHeader({required this.item});

  final ItemModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AuraColors.obsidianVoid,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        border: Border.all(color: AuraColors.solarGold, width: 1.6),
      ),
      child: Row(
        children: [
          Text(
            item.slabGrader ?? '',
            style: const TextStyle(
              color: AuraColors.solarGold,
              fontWeight: FontWeight.w900,
              fontSize: 12,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              item.slabCert != null ? '#${item.slabCert}' : 'CERTIFIED',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AuraColors.silverMuted,
                fontSize: 10,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: AuraColors.solarGold,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              item.slabScore ?? '10',
              style: const TextStyle(
                color: AuraColors.obsidianVoid,
                fontWeight: FontWeight.w900,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
