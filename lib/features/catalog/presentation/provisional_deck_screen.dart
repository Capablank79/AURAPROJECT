import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_registry.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../../binder/presentation/widgets/holo_foil_card_widget.dart';
import '../providers/provisional_deck_provider.dart';
import 'card_scanner_screen.dart';

class ProvisionalDeckScreen extends ConsumerStatefulWidget {
  const ProvisionalDeckScreen({super.key});

  @override
  ConsumerState<ProvisionalDeckScreen> createState() =>
      _ProvisionalDeckScreenState();
}

class _ProvisionalDeckScreenState extends ConsumerState<ProvisionalDeckScreen> {
  late final TextEditingController _titleController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: ref.read(provisionalDeckProvider).title,
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  CatalogProvider _providerForGame(String gameType) => switch (gameType) {
    'pokemon' => CatalogProvider.tcgdex,
    'yugioh' => CatalogProvider.ygoprodeck,
    _ => CatalogProvider.scryfall,
  };

  String _labelForGame(AppLocalizations l10n, String gameType) =>
      switch (gameType) {
        'pokemon' => l10n.gamePokemon,
        'yugioh' => l10n.gameYugioh,
        _ => l10n.gameMagic,
      };

  Future<void> _openScanner(
    AppLocalizations l10n,
    String gameType,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CardScannerScreen(
          collectionLabel: _labelForGame(l10n, gameType),
          provider: _providerForGame(gameType),
          initialAddedCount: ref.read(provisionalDeckProvider).totalCards,
          onCardAdded: (card) async {
            ref.read(provisionalDeckProvider.notifier).addScannedCard(card);
          },
        ),
      ),
    );
  }

  Future<void> _saveToAccount(AppLocalizations l10n) async {
    final user = ref.read(authStateProvider);
    if (user == null) {
      await context.push('/auth');
      return;
    }
    setState(() => _saving = true);
    try {
      await commitProvisionalDeckIfNeeded(
        ref,
        fallbackTitle: l10n.provisionalDeckTitle,
      );
      if (mounted) {
        context.go('/home');
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _discardAndExit() async {
    final total = ref.read(provisionalDeckProvider).totalCards;
    if (total > 0) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AuraColors.smokedCharcoal,
          content: Text(l10n.discardDeckConfirm(total)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.discardProvisionalDeckButton),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    ref.read(provisionalDeckProvider.notifier).clear();
    final user = ref.read(authStateProvider);
    if (user == null && context.canPop()) {
      context.pop();
    } else {
      context.go(user == null ? '/auth' : '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(provisionalDeckProvider);
    final formatUsd = ref.watch(formatUsdProvider);
    final isLoggedIn = ref.watch(authStateProvider) != null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.provisionalDeckTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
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
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AuraColors.solarGold,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.provisionalDeckWarning,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AuraColors.pureWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'magic', label: Text(l10n.gameMagic)),
              ButtonSegment(value: 'pokemon', label: Text(l10n.gamePokemon)),
              ButtonSegment(value: 'yugioh', label: Text(l10n.gameYugioh)),
            ],
            selected: {state.gameType},
            onSelectionChanged: (values) {
              ref.read(provisionalDeckProvider.notifier).setGameType(values.first);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: l10n.deckNameLabel,
              hintText: l10n.provisionalDeckTitle,
            ),
            onChanged: (value) =>
                ref.read(provisionalDeckProvider.notifier).setTitle(value),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _openScanner(l10n, state.gameType),
            icon: const Icon(Icons.document_scanner_outlined),
            label: Text(l10n.scanMoreCardsButton),
          ),
          const SizedBox(height: 16),
          if (state.entries.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.cardsCountLabel(state.totalCards),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AuraColors.manaCyan,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  formatUsd(state.totalEstimatedUsd),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AuraColors.emeraldAura,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...state.entries.asMap().entries.map((item) {
              final idx = item.key;
              final entry = item.value;
              return Card(
                color: AuraColors.smokedCharcoal,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: entry.imageUrl != null && entry.imageUrl!.isNotEmpty
                        ? HoloFoilImageEffect(
                            enabled: entry.isFoil,
                            tiltX: 0.14,
                            tiltY: -0.12,
                            child: Image.network(
                              entry.imageUrl!,
                              width: 40,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 40,
                                height: 56,
                                child: Icon(Icons.style_outlined),
                              ),
                            ),
                          )
                        : const SizedBox(
                            width: 40,
                            height: 56,
                            child: Icon(Icons.style_outlined),
                          ),
                  ),
                  title: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Row(
                    children: [
                      Text(formatUsd(entry.estimatedUnitUsd)),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text(
                          l10n.foilBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: entry.isFoil
                                ? AuraColors.obsidianVoid
                                : AuraColors.silverMuted,
                          ),
                        ),
                        selected: entry.isFoil,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                        selectedColor: AuraColors.solarGold,
                        backgroundColor: AuraColors.obsidianVoid,
                        side: BorderSide(
                          color: entry.isFoil
                              ? AuraColors.solarGold
                              : AuraColors.silverMuted.withValues(alpha: 0.35),
                        ),
                        onSelected: (_) => ref
                            .read(provisionalDeckProvider.notifier)
                            .toggleFoil(idx),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => ref
                            .read(provisionalDeckProvider.notifier)
                            .updateQuantity(idx, -1),
                      ),
                      Text('${entry.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => ref
                            .read(provisionalDeckProvider.notifier)
                            .updateQuantity(idx, 1),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _discardAndExit,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AuraColors.silverMuted,
                    side: BorderSide(
                      color: AuraColors.silverMuted.withValues(alpha: 0.4),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.close),
                  label: Text(l10n.discardProvisionalDeckButton),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: state.entries.isEmpty || _saving
                      ? null
                      : () => _saveToAccount(l10n),
                  style: FilledButton.styleFrom(
                    backgroundColor: AuraColors.solarGold,
                    foregroundColor: AuraColors.obsidianVoid,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  icon: const Icon(Icons.bookmark_added_outlined),
                  label: Text(
                    isLoggedIn
                        ? l10n.saveDeckLoggedInButton
                        : l10n.saveDeckToAccountButton,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
