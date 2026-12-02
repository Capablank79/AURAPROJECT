import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class DecksComingSoonTab extends StatelessWidget {
  const DecksComingSoonTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            color: AuraColors.smokedCharcoal,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: AuraColors.manaCyan.withValues(alpha: 0.35),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AuraColors.manaCyan.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.style_outlined,
                      size: 36,
                      color: AuraColors.manaCyan,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AuraColors.solarGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AuraColors.solarGold.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      l10n.comingSoonBadge,
                      style: const TextStyle(
                        color: AuraColors.solarGold,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.decksComingSoonTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AuraColors.pureWhite,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l10n.decksComingSoonBody,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AuraColors.silverMuted,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _RoadmapChip(label: l10n.decksTitle),
                      _RoadmapChip(label: l10n.goldfishTitle),
                      _RoadmapChip(label: l10n.deckFilterOwned),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoadmapChip extends StatelessWidget {
  const _RoadmapChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: AuraColors.obsidianVoid,
      side: BorderSide(color: AuraColors.silverMuted.withValues(alpha: 0.3)),
      label: Text(
        label,
        style: const TextStyle(fontSize: 11, color: AuraColors.pureWhite),
      ),
    );
  }
}
