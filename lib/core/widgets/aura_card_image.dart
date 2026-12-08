import 'package:flutter/material.dart';

import '../theme/aura_colors.dart';

/// Displays a card image from [imageUrl] and automatically falls back to
/// [fallbackImageUrl] (e.g. Wizards Gatherer) if the primary CDN returns 403/error.
class AuraCardImage extends StatelessWidget {
  const AuraCardImage({
    required this.imageUrl,
    this.fallbackImageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    super.key,
  });

  final String imageUrl;
  final String? fallbackImageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final primary = imageUrl.trim();
    final fallback = fallbackImageUrl?.trim() ?? '';
    final effectivePrimary = primary.isNotEmpty ? primary : fallback;
    final effectiveFallback =
        (primary.isNotEmpty && fallback.isNotEmpty && fallback != primary)
        ? fallback
        : '';

    if (effectivePrimary.isEmpty) {
      return _buildPlaceholder();
    }

    return Image.network(
      effectivePrimary,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return Center(
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (_, _, _) {
        if (effectiveFallback.isEmpty) {
          return _buildPlaceholder();
        }
        return Image.network(
          effectiveFallback,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, _, _) => _buildPlaceholder(),
        );
      },
    );
  }

  Widget _buildPlaceholder() {
    return placeholder ??
        Container(
          width: width,
          height: height,
          color: AuraColors.obsidianVoid,
          alignment: Alignment.center,
          child: const Icon(
            Icons.style,
            size: 36,
            color: AuraColors.champagneGold,
          ),
        );
  }
}
