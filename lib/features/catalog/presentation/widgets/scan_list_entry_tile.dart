import 'package:flutter/material.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/presentation/widgets/holo_foil_card_widget.dart';

class ScanListEntryTile extends StatelessWidget {
  const ScanListEntryTile({
    super.key,
    required this.entry,
    required this.fallbackGameType,
    required this.formatUsd,
    required this.onTap,
    required this.onToggleFoil,
    required this.onDeltaQuantity,
  });

  final DeckCardEntry entry;
  final String fallbackGameType;
  final String Function(double) formatUsd;
  final VoidCallback onTap;
  final VoidCallback onToggleFoil;
  final ValueChanged<int> onDeltaQuantity;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = entry.collectionCode ?? fallbackGameType;

    return Card(
      color: AuraColors.smokedCharcoal,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: (entry.imageUrl != null && entry.imageUrl!.isNotEmpty) ||
                  (entry.fallbackImageUrl != null &&
                      entry.fallbackImageUrl!.isNotEmpty)
              ? HoloFoilImageEffect(
                  enabled: entry.isFoil,
                  tiltX: 0.14,
                  tiltY: -0.12,
                  child: AuraCardImage(
                    imageUrl: entry.imageUrl ?? '',
                    fallbackImageUrl: entry.fallbackImageUrl,
                    width: 40,
                    height: 56,
                    fit: BoxFit.cover,
                    placeholder: const SizedBox(
                      width: 40,
                      height: 56,
                      child: Icon(Icons.style_outlined),
                    ),
                  ),
                )
              : const SizedBox(
                  width: 40,
                  height: 56,
                  child: Icon(Icons.style_outlined),
                ),
        ),
        title: Text(
          TcgTextTranslator.displayCardName(
            name: entry.name,
            metadata: entry.printedName != null
                ? {'printedName': entry.printedName}
                : null,
            langCode: Localizations.localeOf(context).languageCode,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(formatUsd(entry.estimatedUnitUsd)),
            Text(
              CollectionL10n.collectionName(l10n, code),
              style: const TextStyle(fontSize: 11, color: AuraColors.manaCyan),
            ),
            FilterChip(
              label: Text(
                l10n.foilBadge,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: entry.isFoil
                      ? AuraColors.obsidianVoid
                      : AuraColors.silverMuted,
                ),
              ),
              selected: entry.isFoil,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              labelPadding: const EdgeInsets.symmetric(horizontal: 6),
              selectedColor: AuraColors.solarGold,
              backgroundColor: AuraColors.obsidianVoid,
              side: BorderSide(
                color: entry.isFoil
                    ? AuraColors.solarGold
                    : AuraColors.silverMuted.withValues(alpha: 0.35),
              ),
              onSelected: (_) => onToggleFoil(),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => onDeltaQuantity(-1),
            ),
            Text('${entry.quantity}'),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => onDeltaQuantity(1),
            ),
          ],
        ),
      ),
    );
  }
}
