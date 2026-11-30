import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/billing_service.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../binder/providers/binder_providers.dart';
import '../../catalog/providers/catalog_providers.dart';
import '../data/grader_quota_service.dart';
import '../domain/centering_calculator.dart';
import 'widgets/centering_overlay_painter.dart';
import 'widgets/grade_result_card_widget.dart';
import 'widgets/grader_precision_controls.dart';
import 'widgets/sample_card_canvas.dart';

class PreGraderScreen extends ConsumerStatefulWidget {
  const PreGraderScreen({this.initialImageUrl, this.cardTitle, super.key});

  final String? initialImageUrl;
  final String? cardTitle;

  @override
  ConsumerState<PreGraderScreen> createState() => _PreGraderScreenState();
}

class _PreGraderScreenState extends ConsumerState<PreGraderScreen> {
  CenteringRect _outer = const CenteringRect(left: 0.08, top: 0.06, right: 0.92, bottom: 0.94);
  CenteringRect _inner = const CenteringRect(left: 0.16, top: 0.14, right: 0.84, bottom: 0.86);
  GraderFrameTarget _activeFrame = GraderFrameTarget.outer;
  GraderEdge _activeEdge = GraderEdge.left;
  bool _zoomMode = false;
  bool _useSample = true;
  String? _localImagePath;
  CenteringResult? _savedResult;

  @override
  void initState() {
    super.initState();
    if (widget.initialImageUrl != null && widget.initialImageUrl!.isNotEmpty) {
      _useSample = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider).valueOrNull;
    final quota = ref.watch(graderQuotaServiceProvider).readState(profile);
    final liveResult = CenteringCalculator.calculate(outerRect: _outer, innerRect: _inner);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.preGraderTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                quota.isUnlimited
                    ? l10n.graderQuotaUnlimited
                    : l10n.graderQuotaRemaining(quota.remaining, quota.dailyLimit),
                style: const TextStyle(color: AuraColors.solarGold, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: AuraBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Row(
                children: [
                  Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.camera), icon: const Icon(Icons.camera_alt_outlined, size: 18), label: Text(l10n.cameraButton))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined, size: 18), label: Text(l10n.galleryButton))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => setState(() { _useSample = true; _localImagePath = null; _savedResult = null; }), child: Text(l10n.graderSampleButton, overflow: TextOverflow.ellipsis))),
                ],
              ),
              const SizedBox(height: 10),
              Text(l10n.graderCalibrateHint, textAlign: TextAlign.center, style: const TextStyle(color: AuraColors.silverMuted, fontSize: 12)),
              const SizedBox(height: 10),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: AspectRatio(
                    aspectRatio: 0.714,
                    child: LayoutBuilder(
                      builder: (context, constraints) => InteractiveViewer(
                        panEnabled: _zoomMode,
                        scaleEnabled: _zoomMode,
                        minScale: 1.0,
                        maxScale: 4.0,
                        child: GestureDetector(
                          onPanUpdate: _zoomMode ? null : (d) => _onDrag(d.delta, constraints.biggest),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _buildCardLayer(),
                              CustomPaint(
                                painter: CenteringOverlayPainter(
                                  outerRect: _outer,
                                  innerRect: _inner,
                                  result: liveResult,
                                  activeFrame: _activeFrame,
                                  activeEdge: _activeEdge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GraderPrecisionControls(
                activeFrame: _activeFrame,
                activeEdge: _activeEdge,
                zoomMode: _zoomMode,
                onFrameChanged: (f) => setState(() => _activeFrame = f),
                onEdgeChanged: (e) => setState(() => _activeEdge = e),
                onZoomModeChanged: (z) => setState(() => _zoomMode = z),
                onNudge: (px) => _applyDelta(px / 320.0),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => _evaluate(liveResult),
                icon: const Icon(Icons.verified_outlined),
                label: Text(l10n.graderEvaluateButton),
              ),
              if (_savedResult != null) ...[
                const SizedBox(height: 16),
                GradeResultCardWidget(result: _savedResult!, cardTitle: widget.cardTitle),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardLayer() {
    if (_useSample) {
      return const SampleCardCanvas();
    }
    if (_localImagePath != null) {
      return ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(_localImagePath!), fit: BoxFit.cover));
    }
    final url = widget.initialImageUrl;
    if (url != null && url.startsWith('http')) {
      return ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SampleCardCanvas()));
    }
    if (url != null && File(url).existsSync()) {
      return ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.file(File(url), fit: BoxFit.cover));
    }
    return const SampleCardCanvas();
  }

  Future<void> _pick(ImageSource source) async {
    final picked = await ref.read(imagePickerProvider).pickImage(source: source, imageQuality: 95);
    if (picked != null && mounted) {
      setState(() { _localImagePath = picked.path; _useSample = false; _savedResult = null; });
    }
  }

  void _onDrag(Offset delta, Size size) {
    final dx = delta.dx / size.width;
    final dy = delta.dy / size.height;
    final amount = (_activeEdge == GraderEdge.left || _activeEdge == GraderEdge.right) ? dx : dy;
    _applyDelta(amount);
  }

  void _applyDelta(double delta) {
    setState(() {
      if (_activeFrame == GraderFrameTarget.outer) {
        _outer = _nudgeRect(_outer, delta, minLeft: 0.0, maxRight: 1.0, minTop: 0.0, maxBottom: 1.0);
      } else {
        _inner = _nudgeRect(_inner, delta, minLeft: _outer.left + 0.01, maxRight: _outer.right - 0.01, minTop: _outer.top + 0.01, maxBottom: _outer.bottom - 0.01);
      }
    });
  }

  CenteringRect _nudgeRect(CenteringRect r, double delta, {required double minLeft, required double maxRight, required double minTop, required double maxBottom}) {
    return switch (_activeEdge) {
      GraderEdge.left => r.copyWith(left: (r.left + delta).clamp(minLeft, r.right - 0.05)),
      GraderEdge.right => r.copyWith(right: (r.right + delta).clamp(r.left + 0.05, maxRight)),
      GraderEdge.top => r.copyWith(top: (r.top + delta).clamp(minTop, r.bottom - 0.05)),
      GraderEdge.bottom => r.copyWith(bottom: (r.bottom + delta).clamp(r.top + 0.05, maxBottom)),
    };
  }

  Future<void> _evaluate(CenteringResult result) async {
    final profile = ref.read(activeProfileProvider).valueOrNull;
    final ok = await ref.read(graderQuotaServiceProvider).consumeAttempt(profile);
    if (!mounted) {
      return;
    }
    if (!ok) {
      await _showUpgradeDialog();
      return;
    }
    setState(() => _savedResult = result);
  }

  Future<void> _showUpgradeDialog() async {
    final l10n = AppLocalizations.of(context);
    final upgrade = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.workspace_premium, color: AuraColors.solarGold),
        title: Text(l10n.graderQuotaExhaustedTitle),
        content: Text(l10n.graderQuotaExhaustedMessage),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.notNowButton)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.upgradeToProAnnualButton)),
        ],
      ),
    );
    if (upgrade == true && mounted) {
      final res = await ref.read(billingServiceProvider).purchaseProduct(BillingProductId.auraProAnnual);
      if (res.success) {
        final ent = await ref.read(billingServiceProvider).getEntitlements();
        await ref.read(binderRepositoryProvider).updateProfileEntitlements(isPro: ent.isPro, extraBinderCredits: ent.extraBinderCredits);
        ref.invalidate(activeProfileProvider);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.purchaseCompletedMessage)));
        }
      }
    }
  }
}
