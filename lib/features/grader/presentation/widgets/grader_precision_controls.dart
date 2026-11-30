import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'centering_overlay_painter.dart';

class GraderPrecisionControls extends StatelessWidget {
  const GraderPrecisionControls({
    required this.activeFrame,
    required this.activeEdge,
    required this.zoomMode,
    required this.onFrameChanged,
    required this.onEdgeChanged,
    required this.onZoomModeChanged,
    required this.onNudge,
    super.key,
  });

  final GraderFrameTarget activeFrame;
  final GraderEdge activeEdge;
  final bool zoomMode;
  final ValueChanged<GraderFrameTarget> onFrameChanged;
  final ValueChanged<GraderEdge> onEdgeChanged;
  final ValueChanged<bool> onZoomModeChanged;
  final ValueChanged<int> onNudge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final edges = <(GraderEdge, String)>[
      (GraderEdge.left, l10n.graderEdgeLeft),
      (GraderEdge.top, l10n.graderEdgeTop),
      (GraderEdge.right, l10n.graderEdgeRight),
      (GraderEdge.bottom, l10n.graderEdgeBottom),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ChoiceChip(
                label: Text(l10n.graderOuterBorder),
                selected: activeFrame == GraderFrameTarget.outer,
                selectedColor: AuraColors.manaCyan.withValues(alpha: 0.22),
                onSelected: (_) => onFrameChanged(GraderFrameTarget.outer),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ChoiceChip(
                label: Text(l10n.graderInnerBorder),
                selected: activeFrame == GraderFrameTarget.inner,
                selectedColor: AuraColors.solarGold.withValues(alpha: 0.22),
                onSelected: (_) => onFrameChanged(GraderFrameTarget.inner),
              ),
            ),
            const SizedBox(width: 8),
            FilterChip(
              avatar: Icon(
                zoomMode ? Icons.zoom_in : Icons.tune,
                size: 16,
                color: AuraColors.champagneGold,
              ),
              label: Text(
                zoomMode ? l10n.graderModeZoom : l10n.graderModeCalibrate,
              ),
              selected: zoomMode,
              onSelected: onZoomModeChanged,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (edge, label) in edges) ...[
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 12)),
                    selected: activeEdge == edge,
                    onSelected: (_) => onEdgeChanged(edge),
                  ),
                ),
              ),
            ],
            IconButton.filledTonal(
              tooltip: '-1 px',
              onPressed: () => onNudge(-1),
              icon: const Icon(Icons.remove, size: 18),
            ),
            const SizedBox(width: 4),
            IconButton.filledTonal(
              tooltip: '+1 px',
              onPressed: () => onNudge(1),
              icon: const Icon(Icons.add, size: 18),
            ),
          ],
        ),
      ],
    );
  }
}
