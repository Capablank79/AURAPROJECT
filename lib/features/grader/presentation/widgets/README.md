# Grader Presentation Widgets

## Overview
Contains the reusable UI widgets and custom painter for rendering centering calibration overlays, precision edge controls, sample card placeholders, and shareable pre-grade result cards.

## Interface
- `GraderFrameTarget` (`centering_overlay_painter.dart`): Enum (`outer`, `inner`) identifying the active calibration frame.
- `GraderEdge` (`centering_overlay_painter.dart`): Enum (`left`, `top`, `right`, `bottom`) identifying the active edge handle.
- `CenteringOverlayPainter` (`centering_overlay_painter.dart`): `CustomPainter` drawing outer/inner frames, edge handles, ruler lines, and percentage tags.
- `GraderPrecisionControls` (`grader_precision_controls.dart`): `StatelessWidget` providing frame/edge `ChoiceChip`s, zoom/calibrate `FilterChip`, and `-1`/`+1 px` nudge buttons.
- `GradeResultCardWidget` (`grade_result_card_widget.dart`): `StatefulWidget` displaying PSA/BGS tier pills, horizontal/vertical axis bars, disclaimer text, and a PNG share button.
- `SampleCardCanvas` (`sample_card_canvas.dart`): `StatelessWidget` rendering the built-in sample card graphic for calibration.

## Invariants
- `CenteringOverlayPainter.shouldRepaint` triggers a repaint whenever `outerRect`, `innerRect`, `activeFrame`, or `activeEdge` changes.
- `GradeResultCardWidget` disables the share button (`_sharing == true`) while capturing and sharing the result image.

## Side Effects
- `GradeResultCardWidget` captures its `RepaintBoundary` at `pixelRatio: 2.5`, encodes it as `auradeck_pregrade.png`, and invokes `SharePlus.instance.share`.

## Verification
- Run: `flutter test`
