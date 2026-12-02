import 'package:flutter/material.dart';

import '../theme/aura_colors.dart';

class CrOutlinedText extends StatelessWidget {
  const CrOutlinedText(
    this.text, {
    super.key,
    this.fontSize = 15,
    this.color = Colors.white,
    this.strokeColor = const Color(0xFF000000),
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final double fontSize;
  final Color color;
  final Color strokeColor;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontFamily: 'CCBackbeat',
        fontSize: fontSize,
        color: color,
        shadows: [
          Shadow(offset: const Offset(-1.2, -1.2), color: strokeColor),
          Shadow(offset: const Offset(1.2, -1.2), color: strokeColor),
          Shadow(offset: const Offset(-1.2, 1.2), color: strokeColor),
          Shadow(offset: const Offset(1.2, 1.2), color: strokeColor),
          Shadow(offset: const Offset(0, 2.5), color: strokeColor),
        ],
      ),
    );
  }
}

enum CrButtonVariant { gold, cyan }

class CrBeveledButton extends StatefulWidget {
  const CrBeveledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = CrButtonVariant.gold,
    this.height = 46,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final CrButtonVariant variant;
  final double height;

  @override
  State<CrBeveledButton> createState() => _CrBeveledButtonState();
}

class _CrBeveledButtonState extends State<CrBeveledButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final (topColor, bottomColor, lipColor, borderColor, strokeColor) =
        switch (widget.variant) {
          CrButtonVariant.gold => (
            const Color(0xFFFFE44D),
            const Color(0xFFFFB800),
            const Color(0xFF9E6800),
            const Color(0xFFFFF29C),
            const Color(0xFF4A2E00),
          ),
          CrButtonVariant.cyan => (
            const Color(0xFF38F0FF),
            const Color(0xFF00A8CC),
            const Color(0xFF005B73),
            const Color(0xFFA6F8FF),
            const Color(0xFF003545),
          ),
        };

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      onTap: widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: enabled
                ? [topColor, bottomColor]
                : [AuraColors.smokedCharcoal, AuraColors.obsidianVoid],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: enabled ? borderColor : AuraColors.silverMuted,
            width: 1.6,
          ),
          boxShadow: enabled && !_pressed
              ? [
                  BoxShadow(
                    color: lipColor,
                    offset: const Offset(0, 4),
                    blurRadius: 0,
                  ),
                ]
              : const [],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 17, color: Colors.white),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: CrOutlinedText(
                  widget.label,
                  fontSize: 13,
                  strokeColor: enabled ? strokeColor : Colors.black,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CrManaBadge extends StatelessWidget {
  const CrManaBadge({super.key, required this.cost});

  final int cost;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [Color(0xFFFF66C4), Color(0xFFB8007A)],
        ),
        border: Border.all(color: const Color(0xFFFFD1EE), width: 1.4),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 3, offset: Offset(0, 2)),
        ],
      ),
      child: Text(
        '$cost',
        style: const TextStyle(
          fontFamily: 'CCBackbeat',
          fontSize: 10,
          color: Colors.white,
        ),
      ),
    );
  }
}
