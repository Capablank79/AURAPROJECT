import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/models/deck_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/cr_vault_widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/providers/binder_providers.dart';
import '../../providers/deck_providers.dart';
import '../deck_playtester_screen.dart';

class DecksTabView extends ConsumerWidget {
  const DecksTabView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final decksAsync = ref.watch(decksProvider);
    final selectedId = ref.watch(selectedDeckIdProvider);

    return decksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: FilledButton.tonal(
          onPressed: () => ref.invalidate(decksProvider),
          child: Text(l10n.retryButton),
        ),
      ),
      data: (decks) {
        if (decks.isEmpty) {
          return _EmptyDecksVault(
            onCreateDeck: () => _showCreateDeckDialog(context, ref, l10n),
          );
        }
        final activeDeck = decks.firstWhere(
          (d) => d.id == selectedId,
          orElse: () => decks.first,
        );
        return _ActiveDeckArena(
          decks: decks,
          activeDeck: activeDeck,
          onCreateDeck: () => _showCreateDeckDialog(context, ref, l10n),
        );
      },
    );
  }
}

class _EmptyDecksVault extends StatelessWidget {
  const _EmptyDecksVault({required this.onCreateDeck});

  final VoidCallback onCreateDeck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AuraColors.smokedCharcoal,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AuraColors.manaCyan.withValues(alpha: 0.45),
                width: 1.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.style_outlined, size: 46, color: AuraColors.manaCyan),
                const SizedBox(height: 12),
                CrOutlinedText(l10n.tabDecks, fontSize: 18),
                const SizedBox(height: 8),
                Text(
                  l10n.noDecksEmptyHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AuraColors.silverMuted, fontSize: 12),
                ),
                const SizedBox(height: 18),
                CrBeveledButton(
                  label: l10n.createNewDeckButton,
                  icon: Icons.add,
                  onPressed: onCreateDeck,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveDeckArena extends ConsumerWidget {
  const _ActiveDeckArena({
    required this.decks,
    required this.activeDeck,
    required this.onCreateDeck,
  });

  final List<DeckModel> decks;
  final DeckModel activeDeck;
  final VoidCallback onCreateDeck;

  double _averageCost(DeckModel deck) {
    if (deck.totalCards == 0) return 0;
    final total = deck.entries.fold<int>(
      0,
      (sum, e) => sum + (e.cost * e.quantity),
    );
    return total / deck.totalCards;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final binders = ref.watch(bindersProvider).valueOrNull ?? const [];
    final poolItems = <ItemModel>[];
    for (final b in binders) {
      if (b.collectionCode == activeDeck.gameType ||
          b.collectionCode == 'other_card') {
        poolItems.addAll(
          ref.watch(binderItemsProvider(b.id)).valueOrNull ?? const [],
        );
      }
    }

    final avg = _averageCost(activeDeck).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (var i = 0; i < decks.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(decks[i].title),
                          selected: decks[i].id == activeDeck.id,
                          selectedColor: AuraColors.solarGold,
                          labelStyle: TextStyle(
                            color: decks[i].id == activeDeck.id
                                ? AuraColors.obsidianVoid
                                : Colors.white,
                            fontSize: 11,
                          ),
                          onSelected: (_) => ref
                              .read(selectedDeckIdProvider.notifier)
                              .select(decks[i].id),
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(Icons.add, size: 16),
                      label: Text(l10n.createNewDeckButton),
                      onPressed: onCreateDeck,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AuraColors.smokedCharcoal,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AuraColors.psychicMagenta),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CrManaBadge(cost: 0),
                  const SizedBox(width: 6),
                  Text(
                    l10n.avgCostLabel(avg),
                    style: const TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0D142C),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF3B4D80), width: 1.6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (activeDeck.entries.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    l10n.goldfishEmptyDeck,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AuraColors.silverMuted,
                      fontSize: 12,
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: activeDeck.entries.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, idx) {
                    final entry = activeDeck.entries[idx];
                    return _DeckCardTile(
                      entry: entry,
                      onTap: () => _showEntryActions(context, ref, activeDeck.id, idx, entry),
                    );
                  },
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: CrBeveledButton(
                      label: l10n.testDeckButton,
                      icon: Icons.play_arrow_rounded,
                      onPressed: activeDeck.entries.isEmpty
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DeckPlaytesterScreen(deck: activeDeck),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: CrBeveledButton(
                      label: l10n.pullListButton,
                      variant: CrButtonVariant.cyan,
                      onPressed: () => _showPullListSheet(context, ref, activeDeck),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: CrOutlinedText(
                l10n.tapToEquipHint,
                fontSize: 12,
                color: const Color(0xFF93C5FD),
              ),
            ),
            Text(
              '${CollectionL10n.collectionName(l10n, activeDeck.gameType)} · ${poolItems.length}',
              style: const TextStyle(color: AuraColors.solarGold, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (poolItems.isEmpty)
          Text(
            l10n.noStoredItemsFound,
            style: const TextStyle(color: AuraColors.silverMuted, fontSize: 12),
          )
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: poolItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final item = poolItems[index];
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  await ref.read(decksProvider.notifier).addCard(
                    deckId: activeDeck.id,
                    cardName: item.name,
                    estimatedUnitUsd: item.estimatedPrice ?? 4.5,
                    imageUrl: item.imageUrl,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AuraColors.smokedCharcoal,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF3B4D80).withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_circle_outline, size: 18, color: AuraColors.manaCyan),
                      const SizedBox(height: 4),
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _DeckCardTile extends StatelessWidget {
  const _DeckCardTile({required this.entry, required this.onTap});

  final DeckCardEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1E294A), Color(0xFF10162B)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: entry.isFoil ? AuraColors.solarGold : const Color(0xFF3B4D80),
                width: 1.6,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'x${entry.quantity}',
                  style: const TextStyle(color: AuraColors.solarGold, fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ],
            ),
          ),
          Positioned(top: -4, left: -4, child: CrManaBadge(cost: entry.cost)),
        ],
      ),
    );
  }
}

Future<void> _showEntryActions(
  BuildContext context,
  WidgetRef ref,
  String deckId,
  int index,
  DeckCardEntry entry,
) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AuraColors.smokedCharcoal,
    builder: (sheetCtx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Text(
                entry.name,
                style: const TextStyle(color: Colors.white, fontSize: 15),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () {
                ref.read(decksProvider.notifier).updateQuantity(
                  deckId: deckId,
                  entryIndex: index,
                  delta: -1,
                );
                Navigator.pop(sheetCtx);
              },
            ),
            Text('${entry.quantity}', style: const TextStyle(color: Colors.white)),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () {
                ref.read(decksProvider.notifier).updateQuantity(
                  deckId: deckId,
                  entryIndex: index,
                  delta: 1,
                );
                Navigator.pop(sheetCtx);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> _showPullListSheet(
  BuildContext context,
  WidgetRef ref,
  DeckModel deck,
) async {
  final l10n = AppLocalizations.of(context);
  final match = await ref.read(deckInventoryMatchProvider.future);
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AuraColors.smokedCharcoal,
    builder: (sheetCtx) => SafeArea(
      top: false,
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          CrOutlinedText(l10n.pullListButton, fontSize: 16),
          const SizedBox(height: 6),
          Text(
            l10n.pullListSubtitle,
            style: const TextStyle(color: AuraColors.silverMuted, fontSize: 12),
          ),
          const SizedBox(height: 12),
          for (final entry in deck.entries)
            Builder(
              builder: (_) {
                final locs = match.lookup(entry.name);
                return ListTile(
                  dense: true,
                  title: Text('${entry.quantity}x ${entry.name}'),
                  subtitle: Text(
                    locs.isEmpty
                        ? l10n.deckFilterMissing
                        : locs.map((l) => l.formatted).join(' · '),
                    style: TextStyle(
                      color: locs.isEmpty
                          ? AuraColors.psychicMagenta
                          : AuraColors.emeraldAura,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> _showCreateDeckDialog(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final controller = TextEditingController();
  var gameType = 'magic';
  await showDialog<void>(
    context: context,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: AuraColors.smokedCharcoal,
        title: Text(l10n.createNewDeckButton),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'magic', label: Text(l10n.gameMagic)),
                ButtonSegment(value: 'pokemon', label: Text(l10n.gamePokemon)),
              ],
              selected: {gameType},
              onSelectionChanged: (v) => setLocal(() => gameType = v.first),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(labelText: l10n.deckNameLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () async {
              final title = controller.text.trim().isEmpty
                  ? l10n.tabDecks
                  : controller.text.trim();
              final created = await ref
                  .read(decksProvider.notifier)
                  .createDeck(title: title, gameType: gameType);
              ref.read(selectedDeckIdProvider.notifier).select(created.id);
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
            },
            child: Text(l10n.createButton),
          ),
        ],
      ),
    ),
  );
}
