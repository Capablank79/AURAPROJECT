import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/deck_health_analyzer.dart';
import '../../providers/deck_providers.dart';

class DeckHealthView extends ConsumerWidget {
  const DeckHealthView({super.key, required this.deck});

  final DeckModel deck;

  Future<void> _showPullList(
    BuildContext context,
    DeckInventoryMatch inv,
  ) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AuraColors.smokedCharcoal,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              l10n.pullListTitle,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 10),
            for (final entry in deck.entries)
              ListTile(
                dense: true,
                title: Text(
                  '${entry.quantity}x ${TcgTextTranslator.displayCardName(name: entry.name, metadata: entry.printedName != null ? {'printedName': entry.printedName} : null, langCode: Localizations.localeOf(context).languageCode)}',
                ),
                subtitle: Text(
                  inv.lookup(entry.name).isEmpty
                      ? l10n.deckMissingCount(entry.quantity)
                      : inv.lookup(entry.name).map((l) => l.formatted).join(' · '),
                  style: TextStyle(
                    fontSize: 11,
                    color: inv.lookup(entry.name).isEmpty
                        ? AuraColors.psychicMagenta
                        : AuraColors.emeraldAura,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final inventory = ref.watch(deckInventoryMatchProvider).valueOrNull ??
        const DeckInventoryMatch(locationsByCardName: {});
    final report = DeckHealthAnalyzer.analyze(deck, inventory);
    final coverageRatio = report.ownershipRatio;
    final maxBucket = report.manaCurve.values.fold<int>(1, math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HealthCard(
          title: l10n.deckVaultCoverageTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.deckOwnedVsTotal(report.ownedCount, report.totalRequiredCount),
                    style: const TextStyle(
                      color: AuraColors.emeraldAura,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    l10n.deckMissingCostLabel(
                      '\$${report.missingValueUsd.toStringAsFixed(2)}',
                    ),
                    style: const TextStyle(
                      color: AuraColors.solarGold,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: coverageRatio.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: AuraColors.obsidianVoid,
                  color: AuraColors.emeraldAura,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _HealthCard(
          title: l10n.deckManaCurveTitle,
          child: SizedBox(
            height: 108,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var cost = 0; cost <= 6; cost++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${report.manaCurve[cost] ?? 0}',
                          style: const TextStyle(
                            color: AuraColors.silverMuted,
                            fontSize: 10,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Container(
                          width: 18,
                          height: 46 *
                              ((report.manaCurve[cost] ?? 0) / maxBucket),
                          decoration: BoxDecoration(
                            color: AuraColors.manaCyan,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          cost == 6 ? '6+' : '$cost',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _HealthCard(
          title: l10n.deckBalanceTitle,
          child: Wrap(
            spacing: 12,
            runSpacing: 4,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                '${report.resourceCount} / ${report.spellCount}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                l10n.avgCostLabel(report.averageCost.toStringAsFixed(1)),
                style: const TextStyle(color: AuraColors.manaCyan, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _showPullList(context, inventory),
              icon: const Icon(Icons.checklist, size: 16),
              label: Text(l10n.pullListButton),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final text = deck.entries
                    .map((e) => '${e.quantity} ${e.name}')
                    .join('\n');
                await Clipboard.setData(ClipboardData(text: text));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.copyDecklistButton)),
                  );
                }
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l10n.copyDecklistButton),
            ),
          ],
        ),
      ],
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuraColors.solarGold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AuraColors.silverMuted,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
