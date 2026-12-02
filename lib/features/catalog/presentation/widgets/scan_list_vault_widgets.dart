import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/presentation/widgets/holo_foil_card_widget.dart';

class ScanListHeroEmptyCard extends StatefulWidget {
  const ScanListHeroEmptyCard({super.key, required this.onStartScan});

  final VoidCallback onStartScan;

  @override
  State<ScanListHeroEmptyCard> createState() => _ScanListHeroEmptyCardState();
}

class _ScanListHeroEmptyCardState extends State<ScanListHeroEmptyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        final glow = 0.28 + (_pulse.value * 0.42);
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF141829), AuraColors.smokedCharcoal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Color.lerp(
                AuraColors.manaCyan,
                AuraColors.solarGold,
                _pulse.value,
              )!.withValues(alpha: glow),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AuraColors.manaCyan.withValues(alpha: glow * 0.25),
                blurRadius: 20,
                spreadRadius: 1,
              ),
            ],
          ),
          child: child,
        );
      },
      child: Column(
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AuraColors.obsidianVoid,
              border: Border.all(
                color: AuraColors.solarGold.withValues(alpha: 0.65),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.qr_code_scanner,
              size: 38,
              color: AuraColors.solarGold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.scanHeroTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AuraColors.pureWhite,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.scanHeroSubtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AuraColors.silverMuted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: widget.onStartScan,
            style: FilledButton.styleFrom(
              backgroundColor: AuraColors.solarGold,
              foregroundColor: AuraColors.obsidianVoid,
              minimumSize: const Size.fromHeight(50),
            ),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(l10n.scanMoreCardsButton),
          ),
        ],
      ),
    );
  }
}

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
      padding: const EdgeInsets.all(14),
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AuraColors.emeraldAura.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.trending_up,
              color: AuraColors.emeraldAura,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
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
                    const SizedBox(width: 8),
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

class ScanListShowcaseCarousel extends StatelessWidget {
  const ScanListShowcaseCarousel({
    super.key,
    required this.entries,
    required this.formatUsd,
  });

  final List<DeckCardEntry> entries;
  final String Function(double) formatUsd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 152,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return SizedBox(
            width: 96,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: entry.imageUrl != null && entry.imageUrl!.isNotEmpty
                        ? HoloFoilImageEffect(
                            enabled: entry.isFoil,
                            tiltX: 0.16,
                            tiltY: -0.14,
                            child: Image.network(
                              entry.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => _PlaceholderTile(
                                name: entry.name,
                              ),
                            ),
                          )
                        : _PlaceholderTile(name: entry.name),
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
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AuraColors.obsidianVoid.withValues(alpha: 0.82),
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(10),
                      ),
                    ),
                    child: Text(
                      formatUsd(entry.estimatedUnitUsd),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AuraColors.emeraldAura,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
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
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: Text(
        name,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: AuraColors.pureWhite,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AuraColors.solarGold.withValues(alpha: 0.16),
            AuraColors.smokedCharcoal,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuraColors.solarGold.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AuraColors.solarGold),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.scanLootBannerTitle,
                  style: const TextStyle(
                    color: AuraColors.champagneGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.scanLootBannerSubtitle(totalCards, formattedValue),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AuraColors.pureWhite,
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () => context.push('/auth'),
            style: FilledButton.styleFrom(
              backgroundColor: AuraColors.solarGold,
              foregroundColor: AuraColors.obsidianVoid,
            ),
            icon: const Icon(Icons.login, size: 18),
            label: Text(l10n.saveDeckToAccountButton),
          ),
        ],
      ),
    );
  }
}
