import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/cr_vault_widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../data/repositories/card_strategy_repository.dart';
import '../../providers/catalog_providers.dart';

class DeckGuidesView extends ConsumerStatefulWidget {
  const DeckGuidesView({super.key, required this.deck});

  final DeckModel deck;

  @override
  ConsumerState<DeckGuidesView> createState() => _DeckGuidesViewState();
}

class _DeckGuidesViewState extends ConsumerState<DeckGuidesView> {
  DeckStrategyGuide? _guide;
  bool _loading = false;
  String? _loadedDeckId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadedDeckId != widget.deck.id && !_loading) {
      _loadGuide();
    }
  }

  @override
  void didUpdateWidget(covariant DeckGuidesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.deck.id != widget.deck.id) {
      _loadGuide();
    }
  }

  Future<void> _loadGuide({bool countAiQuota = false}) async {
    final l10n = AppLocalizations.of(context);
    if (countAiQuota) {
      final isPro = ref.read(authStateProvider)?.isPro ?? false;
      final used = ref.read(aiDailyUsageProvider);
      if (!isPro && used >= 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.auraAiLimitReached)),
        );
        return;
      }
      if (!isPro) {
        ref.read(aiDailyUsageProvider.notifier).state = used + 1;
      }
    }

    setState(() => _loading = true);
    final lang = Localizations.localeOf(context).languageCode;
    final guide = await ref.read(cardStrategyRepositoryProvider).analyzeDeck(
          deck: widget.deck,
          targetLanguage: lang,
        );
    if (mounted) {
      setState(() {
        _guide = guide;
        _loadedDeckId = widget.deck.id;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPro = ref.watch(authStateProvider)?.isPro ?? false;
    final used = ref.watch(aiDailyUsageProvider);

    if (_loading && _guide == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final guide = _guide;
    if (guide == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GuideCard(
          title: l10n.deckGuideWinconTitle,
          accent: AuraColors.solarGold,
          child: Text(guide.winCondition, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(height: 10),
        _GuideCard(
          title: l10n.deckGuideMulliganTitle,
          accent: AuraColors.manaCyan,
          child: Text(guide.mulliganKeep, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(height: 10),
        _GuideCard(
          title: l10n.deckGuideCombosTitle,
          accent: AuraColors.psychicMagenta,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final combo in guide.combos)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${combo.cardA} + ${combo.cardB}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: AuraColors.solarGold,
                            ),
                          ),
                          if (combo.inDeck)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AuraColors.emeraldAura.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                l10n.deckGuideInDeckBadge,
                                style: const TextStyle(
                                  color: AuraColors.emeraldAura,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        combo.effect,
                        style: const TextStyle(
                          color: AuraColors.silverMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _GuideCard(
          title: l10n.deckGuideUpgradesTitle,
          accent: AuraColors.emeraldAura,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final tip in guide.upgradeSuggestions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• $tip', style: const TextStyle(fontSize: 12)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        CrBeveledButton(
          label: isPro
              ? l10n.deckGuideAnalyzeProButton
              : '${l10n.deckGuideAnalyzeProButton} (${(3 - used).clamp(0, 3)}/3)',
          icon: Icons.auto_awesome,
          onPressed: _loading ? null : () => _loadGuide(countAiQuota: true),
        ),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({
    required this.title,
    required this.accent,
    required this.child,
  });

  final String title;
  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
