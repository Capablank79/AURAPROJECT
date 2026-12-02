import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/providers/provisional_deck_provider.dart';
import '../../providers/binder_providers.dart';
import 'binder_showcase_card.dart';
import 'vault_radar_carousel.dart';

class CollectionTabView extends ConsumerWidget {
  const CollectionTabView({
    super.key,
    required this.bindersAsync,
    required this.onCreateBinder,
    required this.onShowProInfo,
  });

  final AsyncValue<List<BinderModel>> bindersAsync;
  final VoidCallback onCreateBinder;
  final VoidCallback onShowProInfo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return bindersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.genericError),
              const SizedBox(height: 16),
              FilledButton.tonal(
                onPressed: () => ref.invalidate(bindersProvider),
                child: Text(l10n.retryButton),
              ),
            ],
          ),
        ),
      ),
      data: (items) => items.isEmpty
          ? _EmptyCollectionState(onCreate: onCreateBinder)
          : ShowcasesListView(
              binders: items,
              onCreateBinder: onCreateBinder,
              onShowProInfo: onShowProInfo,
            ),
    );
  }
}

class ShowcasesListView extends ConsumerWidget {
  const ShowcasesListView({
    super.key,
    required this.binders,
    required this.onCreateBinder,
    required this.onShowProInfo,
  });

  final List<BinderModel> binders;
  final VoidCallback onCreateBinder;
  final VoidCallback onShowProInfo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final valuation = ref.watch(portfolioValuationProvider).valueOrNull;
    final profile = ref.watch(activeProfileProvider).valueOrNull;
    final formatUsd = ref.watch(formatUsdProvider);
    final provisional = ref.watch(provisionalDeckProvider);
    final canAddFreeOrPaid =
        binders.isEmpty ||
        profile == null ||
        profile.isPro ||
        profile.isAdmin ||
        profile.extraBinderCredits > 0 ||
        profile.availableSlots >= AppConstants.standardBinderSlots;

    ItemModel? mvpItem;
    for (final b in binders) {
      final items = ref.watch(binderItemsProvider(b.id)).valueOrNull ?? const [];
      for (final it in items) {
        if (it.isPhysicallyVerified &&
            (it.estimatedPrice ?? 0) > (mvpItem?.estimatedPrice ?? 0)) {
          mvpItem = it;
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      children: [
        if (provisional.entries.isNotEmpty) ...[
          _PendingScanListBanner(totalCards: provisional.totalCards),
          const SizedBox(height: 10),
        ],
        if (valuation != null) ...[
          PortfolioTickerCard(
            totalValue: formatUsd(valuation.totalValue),
            totalItems: valuation.totalItems,
            slabsCount: valuation.slabsCount,
            mvpName: mvpItem?.name,
            mvpValue: mvpItem?.estimatedPrice != null
                ? formatUsd(mvpItem!.estimatedPrice!)
                : null,
          ),
          const SizedBox(height: 8),
        ],
        Text(
          l10n.yourCollection,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        for (final binder in binders) BinderShowcaseCard(binder: binder),
        const SizedBox(height: 4),
        FilledButton.icon(
          onPressed: onCreateBinder,
          style: FilledButton.styleFrom(
            backgroundColor: canAddFreeOrPaid
                ? AuraColors.solarGold
                : AuraColors.smokedCharcoal,
            foregroundColor: canAddFreeOrPaid
                ? AuraColors.obsidianVoid
                : AuraColors.solarGold,
            side: canAddFreeOrPaid
                ? null
                : BorderSide(
                    color: AuraColors.solarGold.withValues(alpha: 0.45),
                  ),
          ),
          icon: Icon(canAddFreeOrPaid ? Icons.add : Icons.lock_outline),
          label: Text(l10n.addBinderButton),
        ),
        const SizedBox(height: 10),
        const VaultRadarCarousel(),
      ],
    );
  }
}

class _PendingScanListBanner extends ConsumerWidget {
  const _PendingScanListBanner({required this.totalCards});

  final int totalCards;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      color: AuraColors.smokedCharcoal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AuraColors.manaCyan.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.playlist_add_check, color: AuraColors.manaCyan),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.scanListPendingBanner(totalCards),
                    style: const TextStyle(
                      color: AuraColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push('/provisional-deck'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AuraColors.solarGold,
                      foregroundColor: AuraColors.obsidianVoid,
                    ),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text(l10n.openScanListButton),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () =>
                      ref.read(provisionalDeckProvider.notifier).clear(),
                  child: Text(l10n.discardProvisionalDeckButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCollectionState extends StatelessWidget {
  const _EmptyCollectionState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AuraSigilLogo(size: 84),
            const SizedBox(height: 20),
            Text(
              l10n.emptyCollectionTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.emptyCollectionMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AuraColors.mutedText),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(l10n.chooseFirstCollectionButton),
            ),
          ],
        ),
      ),
    );
  }
}
