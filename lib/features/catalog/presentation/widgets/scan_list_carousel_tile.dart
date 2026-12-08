import 'package:flutter/material.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../binder/presentation/widgets/holo_foil_card_widget.dart';

class ScanListCarouselTile extends StatelessWidget {
  const ScanListCarouselTile({
    super.key,
    required this.entry,
    required this.priceLabel,
    required this.foilLabel,
    required this.onTap,
  });

  final DeckCardEntry entry;
  final String priceLabel;
  final String foilLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final displayTitle = TcgTextTranslator.displayCardName(
      name: entry.name,
      metadata: entry.printedName != null
          ? {'printedName': entry.printedName}
          : null,
      langCode: Localizations.localeOf(context).languageCode,
    );

    return Semantics(
      button: true,
      label: displayTitle,
      child: AspectRatio(
        aspectRatio: 63 / 88,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: entry.isFoil
                  ? AuraColors.solarGold
                  : AuraColors.champagneGold.withValues(alpha: 0.45),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: AuraColors.obsidianVoid.withValues(alpha: 0.55),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              children: [
                Positioned.fill(
                  child: (entry.imageUrl != null && entry.imageUrl!.isNotEmpty) ||
                          (entry.fallbackImageUrl != null &&
                              entry.fallbackImageUrl!.isNotEmpty)
                      ? HoloFoilImageEffect(
                          enabled: entry.isFoil,
                          tiltX: 0.16,
                          tiltY: -0.14,
                          child: AuraCardImage(
                            imageUrl: entry.imageUrl ?? '',
                            fallbackImageUrl: entry.fallbackImageUrl,
                            fit: BoxFit.cover,
                            placeholder: _PlaceholderTile(name: displayTitle),
                          ),
                        )
                      : _PlaceholderTile(name: displayTitle),
                ),
                if (entry.isFoil)
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AuraColors.solarGold,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        foilLabel,
                        style: const TextStyle(
                          color: AuraColors.obsidianVoid,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AuraColors.obsidianVoid.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AuraColors.solarGold),
                    ),
                    child: Text(
                      'x${entry.quantity}',
                      style: const TextStyle(
                        color: AuraColors.solarGold,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    color: AuraColors.obsidianVoid.withValues(alpha: 0.84),
                    child: Text(
                      '$displayTitle · $priceLabel',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AuraColors.emeraldAura,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: onTap),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceholderTile extends StatelessWidget {
  const _PlaceholderTile({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AuraColors.smokedCharcoal,
      padding: const EdgeInsets.all(10),
      alignment: Alignment.center,
      child: Text(
        name,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AuraColors.pureWhite,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
