import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Compact 1-tap bar below the pinned card Hero for toggling Foil in real time,
/// picking card condition, and viewing the estimated price.
class CardPreviewQuickBar extends ConsumerWidget {
  const CardPreviewQuickBar({
    required this.isFoil,
    required this.condition,
    required this.estimatedPrice,
    required this.onFoilChanged,
    required this.onConditionChanged,
    super.key,
  });

  final bool isFoil;
  final String condition;
  final double? estimatedPrice;
  final ValueChanged<bool> onFoilChanged;
  final ValueChanged<String> onConditionChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        children: [
          FilterChip(
            selected: isFoil,
            showCheckmark: false,
            visualDensity: VisualDensity.compact,
            selectedColor: AuraColors.solarGold,
            backgroundColor: AuraColors.obsidianVoid,
            side: BorderSide(
              color: isFoil
                  ? AuraColors.solarGold
                  : AuraColors.silverMuted.withValues(alpha: 0.35),
            ),
            avatar: Icon(
              Icons.auto_awesome,
              size: 14,
              color: isFoil ? AuraColors.obsidianVoid : AuraColors.silverMuted,
            ),
            label: Text(
              l10n.foilBadge,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isFoil
                    ? AuraColors.obsidianVoid
                    : AuraColors.silverMuted,
              ),
            ),
            onSelected: onFoilChanged,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: condition,
                isDense: true,
                isExpanded: true,
                dropdownColor: AuraColors.smokedCharcoal,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AuraColors.pureWhite,
                ),
                items: [
                  DropdownMenuItem(value: 'NM', child: Text(l10n.conditionNm, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'LP', child: Text(l10n.conditionLp, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'MP', child: Text(l10n.conditionMp, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'HP', child: Text(l10n.conditionHp, overflow: TextOverflow.ellipsis)),
                  DropdownMenuItem(value: 'SEALED', child: Text(l10n.conditionSealed, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (v) => onConditionChanged(v ?? condition),
              ),
            ),
          ),
          if (estimatedPrice != null) ...[
            const SizedBox(width: 8),
            Text(
              formatUsd(estimatedPrice!),
              style: const TextStyle(
                color: AuraColors.solarGold,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
