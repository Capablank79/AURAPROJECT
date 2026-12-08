import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../providers/provisional_deck_provider.dart';
import 'scan_list_actions.dart';
import 'scan_list_entry_tile.dart';
import 'scan_list_showcase_carousel.dart';
import 'scan_list_vault_widgets.dart';

/// Body of [ProvisionalDeckScreen] keeping [ScanListVaultTicker] and
/// [ScanListShowcaseCarousel] pinned at the top while the entry list scrolls
/// vertically on its own.
class ScanListBody extends ConsumerWidget {
  const ScanListBody({
    super.key,
    required this.state,
    required this.isLoggedIn,
    required this.formatUsd,
    required this.onStartScan,
  });

  final ProvisionalDeckState state;
  final bool isLoggedIn;
  final String Function(double) formatUsd;
  final VoidCallback onStartScan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (state.entries.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!isLoggedIn) ...[
            _GuestWarningBanner(text: l10n.provisionalDeckWarning),
            const SizedBox(height: 14),
          ],
          ScanListHeroEmptyCard(onStartScan: onStartScan),
        ],
      );
    }

    final mvpName = state.entries
        .reduce((a, b) => a.estimatedUnitUsd >= b.estimatedUnitUsd ? a : b)
        .name;

    return LayoutBuilder(
      builder: (context, constraints) {
        final carouselRatio = isLoggedIn ? 0.34 : 0.28;
        final carouselHeight =
            (constraints.maxHeight * carouselRatio).clamp(124.0, 184.0);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ScanListVaultTicker(
                    totalCards: state.totalCards,
                    totalUsd: state.totalEstimatedUsd,
                    formatUsd: formatUsd,
                    mvpName: mvpName,
                  ),
                  if (!isLoggedIn) ...[
                    const SizedBox(height: 8),
                    ScanLootGuestBanner(
                      totalCards: state.totalCards,
                      formattedValue: formatUsd(state.totalEstimatedUsd),
                    ),
                  ],
                  const SizedBox(height: 8),
                  ScanListShowcaseCarousel(
                    height: carouselHeight,
                    entries: state.entries,
                    formatUsd: formatUsd,
                    onScanTap: onStartScan,
                    onTapEntry: (idx, _) => openProvisionalEntryPreview(
                      context,
                      ref,
                      index: idx,
                      entries: state.entries,
                      gameType: state.gameType,
                    ),
                  ),
                ],
              ),
            ),
            Divider(
              height: 1,
              color: AuraColors.silverMuted.withValues(alpha: 0.18),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                itemCount: state.entries.length,
                itemBuilder: (context, idx) {
                  final entry = state.entries[idx];
                  return ScanListEntryTile(
                    entry: entry,
                    fallbackGameType: state.gameType,
                    formatUsd: formatUsd,
                    onTap: () => openProvisionalEntryPreview(
                      context,
                      ref,
                      index: idx,
                      entries: state.entries,
                      gameType: state.gameType,
                    ),
                    onToggleFoil: () => ref
                        .read(provisionalDeckProvider.notifier)
                        .toggleFoil(idx),
                    onDeltaQuantity: (delta) => ref
                        .read(provisionalDeckProvider.notifier)
                        .updateQuantity(idx, delta),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GuestWarningBanner extends StatelessWidget {
  const _GuestWarningBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuraColors.solarGold.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AuraColors.solarGold.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AuraColors.solarGold),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AuraColors.pureWhite,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
