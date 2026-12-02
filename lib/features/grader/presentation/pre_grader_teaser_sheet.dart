import 'package:flutter/material.dart';

import '../../../core/theme/aura_colors.dart';
import '../../../l10n/generated/app_localizations.dart';

Future<void> showPreGraderProTeaserSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AuraColors.smokedCharcoal,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide(
        color: AuraColors.solarGold.withValues(alpha: 0.4),
      ),
    ),
    builder: (sheetContext) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AuraColors.solarGold.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AuraColors.solarGold.withValues(alpha: 0.45),
                    ),
                  ),
                  child: const Icon(
                    Icons.straighten,
                    color: AuraColors.solarGold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.preGraderProTeaserTitle,
                    style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                      color: AuraColors.champagneGold,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AuraColors.solarGold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.comingSoonBadge,
                    style: const TextStyle(
                      color: AuraColors.obsidianVoid,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              l10n.preGraderProTeaserBody,
              style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                color: AuraColors.pureWhite,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _FeaturePill(label: l10n.graderPsa10),
                _FeaturePill(label: l10n.graderBgs10Black),
                _FeaturePill(label: l10n.graderModeZoom),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              style: FilledButton.styleFrom(
                backgroundColor: AuraColors.solarGold,
                foregroundColor: AuraColors.obsidianVoid,
              ),
              child: Text(l10n.notNowButton),
            ),
          ],
        ),
      ),
    ),
  );
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AuraColors.obsidianVoid,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AuraColors.manaCyan.withValues(alpha: 0.35),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AuraColors.manaCyan,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
