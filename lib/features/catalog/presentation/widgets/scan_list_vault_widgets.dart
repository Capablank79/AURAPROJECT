import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

export 'scan_list_hero_empty_card.dart';

class ScanListVaultTicker extends StatelessWidget {
  const ScanListVaultTicker({
    super.key,
    required this.totalCards,
    required this.totalUsd,
    required this.formatUsd,
    this.mvpName,
  });

  final int totalCards;
  final double totalUsd;
  final String Function(double) formatUsd;
  final String? mvpName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A162B), AuraColors.smokedCharcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AuraColors.solarGold.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AuraColors.emeraldAura.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.trending_up,
              size: 20,
              color: AuraColors.emeraldAura,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: totalUsd),
                      duration: const Duration(milliseconds: 450),
                      builder: (context, value, _) => Text(
                        formatUsd(value),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AuraColors.emeraldAura,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Text(
                      '· ${l10n.cardsCountLabel(totalCards)}',
                      style: const TextStyle(
                        color: AuraColors.manaCyan,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (mvpName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.scanMvpLabel(mvpName!),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuraColors.champagneGold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScanLootGuestBanner extends StatelessWidget {
  const ScanLootGuestBanner({
    super.key,
    required this.totalCards,
    required this.formattedValue,
  });

  final int totalCards;
  final String formattedValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AuraColors.solarGold.withValues(alpha: 0.16),
            AuraColors.smokedCharcoal,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuraColors.solarGold.withValues(alpha: 0.6)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, color: AuraColors.solarGold, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.scanLootBannerTitle,
                  style: const TextStyle(
                    color: AuraColors.champagneGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.scanLootBannerSubtitle(totalCards, formattedValue),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AuraColors.pureWhite,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
