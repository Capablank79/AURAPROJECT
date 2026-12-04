import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/widgets/cr_vault_widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/deck_blueprint.dart';
import '../../providers/deck_providers.dart';
import '../deck_playtester_screen.dart';
import 'deck_create_dialog.dart';
import 'deck_guided_builder_view.dart';
import 'deck_guides_view.dart';
import 'deck_health_view.dart';
import 'deck_role_l10n.dart';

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
            onCreateDeck: () => showCreateDeckDialog(context, ref),
          );
        }
        final activeDeck = decks.firstWhere(
          (d) => d.id == selectedId,
          orElse: () => decks.first,
        );
        return _ActiveDeckArena(
          decks: decks,
          activeDeck: activeDeck,
          onCreateDeck: () => showCreateDeckDialog(context, ref),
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

class _ActiveDeckArena extends ConsumerStatefulWidget {
  const _ActiveDeckArena({
    required this.decks,
    required this.activeDeck,
    required this.onCreateDeck,
  });

  final List<DeckModel> decks;
  final DeckModel activeDeck;
  final VoidCallback onCreateDeck;

  @override
  ConsumerState<_ActiveDeckArena> createState() => _ActiveDeckArenaState();
}

class _ActiveDeckArenaState extends ConsumerState<_ActiveDeckArena> {
  int _subMode = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = DeckBlueprintRegistry.resolveFormat(
      widget.activeDeck.gameType,
      widget.activeDeck.format,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final deck in widget.decks)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(deck.title),
                    selected: deck.id == widget.activeDeck.id,
                    selectedColor: AuraColors.solarGold,
                    labelStyle: TextStyle(
                      color: deck.id == widget.activeDeck.id
                          ? AuraColors.obsidianVoid
                          : Colors.white,
                      fontSize: 11,
                    ),
                    onSelected: (_) => ref
                        .read(selectedDeckIdProvider.notifier)
                        .select(deck.id),
                  ),
                ),
              ActionChip(
                avatar: const Icon(Icons.add, size: 16),
                label: Text(l10n.createNewDeckButton),
                onPressed: widget.onCreateDeck,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 0, label: Text(l10n.deckSubBuilder, style: const TextStyle(fontSize: 11))),
            ButtonSegment(value: 1, label: Text(l10n.deckSubHealth, style: const TextStyle(fontSize: 11))),
            ButtonSegment(value: 2, label: Text(l10n.deckSubGuides, style: const TextStyle(fontSize: 11))),
            ButtonSegment(value: 3, label: Text(l10n.deckSubPlay, style: const TextStyle(fontSize: 11))),
          ],
          selected: {_subMode},
          onSelectionChanged: (v) => setState(() => _subMode = v.first),
        ),
        const SizedBox(height: 12),
        if (_subMode == 0) DeckGuidedBuilderView(deck: widget.activeDeck),
        if (_subMode == 1) DeckHealthView(deck: widget.activeDeck),
        if (_subMode == 2) DeckGuidesView(deck: widget.activeDeck),
        if (_subMode == 3)
          _PlayLaunchCard(
            deck: widget.activeDeck,
            formatLabel: localizedDeckFormat(l10n, kind),
          ),
      ],
    );
  }
}

class _PlayLaunchCard extends StatelessWidget {
  const _PlayLaunchCard({required this.deck, required this.formatLabel});

  final DeckModel deck;
  final String formatLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AuraColors.solarGold.withValues(alpha: 0.45)),
      ),
      child: Column(
        children: [
          const Icon(Icons.casino_outlined, size: 40, color: AuraColors.solarGold),
          const SizedBox(height: 10),
          Text(
            deck.title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(
            '$formatLabel · ${deck.mainboardCount} cards',
            style: const TextStyle(color: AuraColors.silverMuted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          CrBeveledButton(
            label: l10n.deckPlayOpenTable,
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DeckPlaytesterScreen(deck: deck),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
