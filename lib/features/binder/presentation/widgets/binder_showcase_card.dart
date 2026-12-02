import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/collections/collection_registry.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../providers/binder_providers.dart';

class BinderShowcaseCard extends ConsumerWidget {
  const BinderShowcaseCard({super.key, required this.binder});

  final BinderModel binder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(binderItemsProvider(binder.id));
    final formatUsd = ref.watch(formatUsdProvider);
    final spec = CollectionRegistry.byCode(binder.collectionCode);
    final collectionLabel = CollectionL10n.binderCollectionLabel(l10n, binder);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/binder/${binder.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1A1624),
                      AuraColors.smokedCharcoal,
                      AuraColors.obsidianVoid,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: spec.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AuraColors.champagneGold.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Icon(spec.icon, color: AuraColors.champagneGold),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            binder.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _SmallBadge(label: collectionLabel),
                              _SmallBadge(label: binder.gridFormat),
                              _SmallBadge(
                                label: binder.isPublic
                                    ? l10n.visibilityPublic
                                    : l10n.visibilityPrivate,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AuraColors.champagneGold,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                child: items.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => Text(l10n.genericError),
                  data: (binderItems) {
                    final verifiedItems = binderItems
                        .where((i) => i.isPhysicallyVerified)
                        .toList();
                    final unverifiedCount =
                        binderItems.length - verifiedItems.length;
                    final value = verifiedItems.fold<double>(
                      0,
                      (sum, item) => sum + (item.estimatedPrice ?? 0),
                    );
                    final progress = binder.maxSlots == 0
                        ? 0.0
                        : (binderItems.length / binder.maxSlots).clamp(
                            0.0,
                            1.0,
                          );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${l10n.occupiedCount(binderItems.length, binder.maxSlots)} (${(progress * 100).round()}%)',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AuraColors.mutedText,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.diamond,
                              size: 14,
                              color: AuraColors.champagneGold,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  l10n.estimatedValue(formatUsd(value)),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    color: AuraColors.champagneGold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (binderItems.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            unverifiedCount == 0
                                ? l10n.trustBadgeFullPhysical
                                : l10n.trustBadgeHasApi(unverifiedCount),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: unverifiedCount == 0
                                  ? AuraColors.emeraldAura
                                  : AuraColors.psychicMagenta,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            value: progress,
                            backgroundColor: AuraColors.surfaceRaised,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              unverifiedCount == 0
                                  ? AuraColors.champagneGold
                                  : AuraColors.psychicMagenta,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.32),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: AuraColors.champagneGold,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class PortfolioTickerCard extends StatelessWidget {
  const PortfolioTickerCard({
    super.key,
    required this.totalValue,
    required this.totalItems,
    required this.slabsCount,
    this.mvpName,
    this.mvpValue,
  });

  final String totalValue;
  final int totalItems;
  final int slabsCount;
  final String? mvpName;
  final String? mvpValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D172B), AuraColors.smokedCharcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.trending_up,
            color: AuraColors.emeraldAura,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      totalValue,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AuraColors.champagneGold,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '· $totalItems ${l10n.totalPiecesLabel}${slabsCount > 0 ? ' · $slabsCount ${l10n.slabsCountLabel}' : ''}',
                      style: const TextStyle(
                        color: AuraColors.silverMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (mvpName != null)
                  Text(
                    '${l10n.mvpPieceLabel(mvpName!)}${mvpValue != null ? ' ($mvpValue)' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuraColors.creamText,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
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

class AuraProTeaserCard extends StatelessWidget {
  const AuraProTeaserCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AuraColors.smokedCharcoal.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AuraColors.solarGold.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(
                Icons.workspace_premium,
                color: AuraColors.solarGold,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.auraProBannerTitle,
                      style: const TextStyle(
                        color: AuraColors.champagneGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.auraProBannerSubtitle,
                      style: const TextStyle(
                        color: AuraColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AuraColors.champagneGold),
            ],
          ),
        ),
      ),
    );
  }
}
