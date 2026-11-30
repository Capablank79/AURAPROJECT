import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../domain/centering_calculator.dart';

enum GraderFrameTarget { outer, inner }

enum GraderEdge { left, top, right, bottom }

class CenteringOverlayPainter extends CustomPainter {
  const CenteringOverlayPainter({
    required this.outerRect,
    required this.innerRect,
    required this.result,
    required this.activeFrame,
    required this.activeEdge,
  });

  final CenteringRect outerRect;
  final CenteringRect innerRect;
  final CenteringResult result;
  final GraderFrameTarget activeFrame;
  final GraderEdge activeEdge;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = _toRect(outerRect, size);
    final inner = _toRect(innerRect, size);

    _drawFrame(canvas, outer, AuraColors.manaCyan, GraderFrameTarget.outer);
    _drawFrame(canvas, inner, AuraColors.solarGold, GraderFrameTarget.inner);
    _drawRulers(canvas, outer, inner);
    _drawFloatingLabels(canvas, outer, inner, size);
  }

  Rect _toRect(CenteringRect r, Size size) {
    return Rect.fromLTRB(
      r.left * size.width,
      r.top * size.height,
      r.right * size.width,
      r.bottom * size.height,
    );
  }

  void _drawFrame(
    Canvas canvas,
    Rect rect,
    Color color,
    GraderFrameTarget target,
  ) {
    final isFrameActive = activeFrame == target;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = isFrameActive ? 2.4 : 1.6;
    canvas.drawRect(rect, paint);

    final handles = <(GraderEdge, Offset)>[
      (GraderEdge.left, Offset(rect.left, rect.center.dy)),
      (GraderEdge.top, Offset(rect.center.dx, rect.top)),
      (GraderEdge.right, Offset(rect.right, rect.center.dy)),
      (GraderEdge.bottom, Offset(rect.center.dx, rect.bottom)),
    ];

    for (final (edge, pos) in handles) {
      final selected = isFrameActive && activeEdge == edge;
      final fill = Paint()..color = selected ? Colors.white : color;
      final border = Paint()
        ..color = AuraColors.obsidianVoid
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(pos, selected ? 8 : 6, fill);
      canvas.drawCircle(pos, selected ? 8 : 6, border);
    }
  }

  void _drawRulers(Canvas canvas, Rect outer, Rect inner) {
    final rulerPaint = Paint()
      ..color = AuraColors.pureWhite.withValues(alpha: 0.75)
      ..strokeWidth = 1.4;

    final midY = inner.center.dy;
    final midX = inner.center.dx;
    canvas.drawLine(Offset(outer.left, midY), Offset(inner.left, midY), rulerPaint);
    canvas.drawLine(Offset(inner.right, midY), Offset(outer.right, midY), rulerPaint);
    canvas.drawLine(Offset(midX, outer.top), Offset(midX, inner.top), rulerPaint);
    canvas.drawLine(Offset(midX, inner.bottom), Offset(midX, outer.bottom), rulerPaint);
  }

  void _drawFloatingLabels(Canvas canvas, Rect outer, Rect inner, Size size) {
    _paintTag(
      canvas,
      '${result.leftPercent}%',
      Offset((outer.left + inner.left) / 2, inner.center.dy - 14),
    );
    _paintTag(
      canvas,
      '${result.rightPercent}%',
      Offset((inner.right + outer.right) / 2, inner.center.dy - 14),
    );
    _paintTag(
      canvas,
      '${result.topPercent}%',
      Offset(inner.center.dx + 22, (outer.top + inner.top) / 2),
    );
    _paintTag(
      canvas,
      '${result.bottomPercent}%',
      Offset(inner.center.dx + 22, (inner.bottom + outer.bottom) / 2),
    );
  }

  void _paintTag(Canvas canvas, String text, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AuraColors.pureWhite,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    final bg = Rect.fromCenter(
      center: center,
      width: tp.width + 10,
      height: tp.height + 4,
    );
    final rrect = RRect.fromRectAndRadius(bg, const Radius.circular(6));
    canvas.drawRRect(
      rrect,
      Paint()..color = AuraColors.obsidianVoid.withValues(alpha: 0.85),
    );
    tp.paint(canvas, Offset(bg.left + 5, bg.top + 2));
  }

  @override
  bool shouldRepaint(covariant CenteringOverlayPainter oldDelegate) {
    return outerRect != oldDelegate.outerRect ||
        innerRect != oldDelegate.innerRect ||
        activeFrame != oldDelegate.activeFrame ||
        activeEdge != oldDelegate.activeEdge;
  }
}
