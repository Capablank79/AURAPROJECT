import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_registry.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../providers/provisional_deck_provider.dart';
import '../card_scanner_screen.dart';
import '../provisional_deck_screen.dart';

/// Explains continuous burst scanning into the Scan List and offers direct
/// actions to start burst capture or jump straight to the Scan List.
class BurstScanCard extends ConsumerWidget {
  const BurstScanCard({
    required this.binderTitle,
    required this.collectionLabel,
    required this.provider,
    super.key,
  });

  final String binderTitle;
  final String collectionLabel;
  final CatalogProvider? provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final burstCount = ref.watch(
      provisionalDeckProvider.select((state) => state.totalCards),
    );

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AuraColors.manaCyan.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.burst_mode_outlined,
                size: 18,
                color: AuraColors.manaCyan,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.burstScanCardTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AuraColors.creamText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.burstScanCardHint(burstCount, binderTitle),
            style: const TextStyle(
              fontSize: 12,
              height: 1.35,
              color: AuraColors.mutedText,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => CardScannerScreen(
                      collectionLabel: collectionLabel,
                      provider: provider,
                      initialAddedCount: burstCount,
                      onCardAdded: (card) async {
                        ref
                            .read(provisionalDeckProvider.notifier)
                            .addScannedCard(card);
                      },
                    ),
                  ),
                ),
                icon: const Icon(Icons.filter_none_outlined, size: 18),
                label: Text(l10n.burstScanStartButton),
              ),
              if (burstCount > 0)
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => const ProvisionalDeckScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.playlist_add_check, size: 18),
                  label: Text(l10n.viewScanListButton(burstCount)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
