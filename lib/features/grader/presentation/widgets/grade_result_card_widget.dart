import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/centering_calculator.dart';

class GradeResultCardWidget extends StatefulWidget {
  const GradeResultCardWidget({
    required this.result,
    this.cardTitle,
    super.key,
  });

  final CenteringResult result;
  final String? cardTitle;

  @override
  State<GradeResultCardWidget> createState() => _GradeResultCardWidgetState();
}

class _GradeResultCardWidgetState extends State<GradeResultCardWidget> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _sharing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final psaLabel = _psaLabel(l10n, widget.result.psaTier);
    final bgsLabel = _bgsLabel(l10n, widget.result.bgsTier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          key: _boundaryKey,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AuraColors.smokedCharcoal,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AuraColors.solarGold, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: AuraColors.solarGold.withValues(alpha: 0.14),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const AuraSigilLogo(size: 26, showAura: false),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.cardTitle ?? l10n.preGraderTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AuraColors.champagneGold,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _GradePill(label: psaLabel, color: AuraColors.solarGold),
                    _GradePill(label: bgsLabel, color: AuraColors.manaCyan),
                  ],
                ),
                const SizedBox(height: 14),
                _AxisBar(
                  title: l10n.graderHorizontalAxis,
                  firstPercent: widget.result.leftPercent,
                  secondPercent: widget.result.rightPercent,
                ),
                const SizedBox(height: 10),
                _AxisBar(
                  title: l10n.graderVerticalAxis,
                  firstPercent: widget.result.topPercent,
                  secondPercent: widget.result.bottomPercent,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.graderDisclaimer,
                  style: const TextStyle(
                    color: AuraColors.silverMuted,
                    fontSize: 11,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _sharing ? null : () => _share(l10n, psaLabel, bgsLabel),
          icon: const Icon(Icons.ios_share),
          label: Text(l10n.graderShareResultButton),
        ),
      ],
    );
  }

  Future<void> _share(
    AppLocalizations l10n,
    String psaLabel,
    String bgsLabel,
  ) async {
    setState(() => _sharing = true);
    try {
      final boundary =
          _boundaryKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) {
        return;
      }
      final image = await boundary.toImage(pixelRatio: 2.5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) {
        return;
      }
      final pngFile = XFile.fromData(
        bytes.buffer.asUint8List(),
        mimeType: 'image/png',
        name: 'auradeck_pregrade.png',
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [pngFile],
          text: l10n.graderShareMessage(
            psaLabel,
            bgsLabel,
            '${widget.result.leftPercent}/${widget.result.rightPercent}',
            '${widget.result.topPercent}/${widget.result.bottomPercent}',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  String _psaLabel(AppLocalizations l10n, PsaGradeTier tier) => switch (tier) {
    PsaGradeTier.psa10 => l10n.graderPsa10,
    PsaGradeTier.psa9 => l10n.graderPsa9,
    PsaGradeTier.psa8 => l10n.graderPsa8,
    PsaGradeTier.psa7OrLower => l10n.graderPsa7,
  };

  String _bgsLabel(AppLocalizations l10n, BgsGradeTier tier) => switch (tier) {
    BgsGradeTier.bgs10Black => l10n.graderBgs10Black,
    BgsGradeTier.bgs10Pristine => l10n.graderBgs10Pristine,
    BgsGradeTier.bgs95GemMint => l10n.graderBgs95,
    BgsGradeTier.bgs9 => l10n.graderBgs9,
    BgsGradeTier.bgs85OrLower => l10n.graderBgs85,
  };
}

class _GradePill extends StatelessWidget {
  const _GradePill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _AxisBar extends StatelessWidget {
  const _AxisBar({
    required this.title,
    required this.firstPercent,
    required this.secondPercent,
  });

  final String title;
  final int firstPercent;
  final int secondPercent;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: AuraColors.silverMuted,
                  fontSize: 12,
                ),
              ),
            ),
            Text(
              '$firstPercent% / $secondPercent%',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                Expanded(
                  flex: firstPercent,
                  child: const ColoredBox(color: AuraColors.manaCyan),
                ),
                Expanded(
                  flex: secondPercent,
                  child: const ColoredBox(color: AuraColors.solarGold),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
