import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/models/deck_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../providers/deck_providers.dart';
import 'widgets/deck_detail_card.dart';

class DecksScreen extends ConsumerStatefulWidget {
  const DecksScreen({super.key});

  @override
  ConsumerState<DecksScreen> createState() => _DecksScreenState();
}

class _DecksScreenState extends ConsumerState<DecksScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final decksAsync = ref.watch(decksProvider);
    final selectedDeckId = ref.watch(selectedDeckIdProvider);
    final matchAsync = ref.watch(deckInventoryMatchProvider);

    return decksAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(child: Text(l10n.genericError)),
      data: (decks) {
        final selected = decks.isEmpty
            ? null
            : decks.firstWhere(
                (d) => d.id == selectedDeckId,
                orElse: () => decks.first,
              );
        final match =
            matchAsync.valueOrNull ??
            const DeckInventoryMatch(locationsByCardName: {});

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.decksTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.decksSubtitle,
                        style: const TextStyle(
                          color: AuraColors.mutedText,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => _showCreateDeckDialog(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(l10n.newDeckButton),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (decks.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Text(
                  l10n.noDecksYetMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AuraColors.mutedText),
                ),
              )
            else ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final deck in decks)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${deck.title} (${deck.totalCards})'),
                          selected: selected?.id == deck.id,
                          onSelected: (_) => ref
                              .read(selectedDeckIdProvider.notifier)
                              .select(deck.id),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (selected != null) ...[
                DeckDetailCard(
                  key: ValueKey(selected.id),
                  deck: selected,
                  inventoryMatch: match,
                  onOpenImportExport: () =>
                      _showImportExportSheet(context, selected),
                  onDeleteDeck: () async {
                    await ref
                        .read(decksProvider.notifier)
                        .deleteDeck(selected.id);
                    if (mounted) {
                      ref.read(selectedDeckIdProvider.notifier).select(null);
                    }
                  },
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _showWishlistSheet(context, selected, match),
                  icon: const Icon(Icons.playlist_add_check, size: 18),
                  label: Text('${l10n.shareBinder} · Wishlist'),
                ),
              ],
            ],
          ],
        );
      },
    );
  }

  Future<void> _showCreateDeckDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final nameController = TextEditingController();
    final formatController = TextEditingController(text: 'Commander');
    var gameType = 'magic';

    final created = await showDialog<DeckModel>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          backgroundColor: AuraColors.smokedCharcoal,
          title: Text(l10n.createDeckTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(labelText: l10n.deckNameLabel),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: gameType,
                decoration: InputDecoration(labelText: l10n.deckGameTypeLabel),
                items: [
                  DropdownMenuItem(
                    value: 'magic',
                    child: Text(CollectionL10n.collectionName(l10n, 'magic')),
                  ),
                  DropdownMenuItem(
                    value: 'pokemon',
                    child: Text(CollectionL10n.collectionName(l10n, 'pokemon')),
                  ),
                  DropdownMenuItem(
                    value: 'yugioh',
                    child: Text(CollectionL10n.collectionName(l10n, 'yugioh')),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setDialogState(() => gameType = val);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: formatController,
                decoration: InputDecoration(labelText: l10n.deckFormatLabel),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancelButton),
            ),
            FilledButton(
              onPressed: () async {
                final title = nameController.text.trim();
                if (title.isEmpty) {
                  return;
                }
                final deck = await ref.read(decksProvider.notifier).createDeck(
                  title: title,
                  gameType: gameType,
                  format: formatController.text.trim(),
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, deck);
                }
              },
              child: Text(l10n.createButton),
            ),
          ],
        ),
      ),
    );
    if (created != null && mounted) {
      ref.read(selectedDeckIdProvider.notifier).select(created.id);
    }
  }

  Future<void> _showImportExportSheet(
    BuildContext context,
    DeckModel deck,
  ) async {
    final l10n = AppLocalizations.of(context);
    final text = deck.entries
        .map((e) => '${e.quantity} ${e.name}')
        .join('\n');
    final controller = TextEditingController(text: text);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.obsidianVoid,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AuraColors.champagneGold.withValues(alpha: 0.3)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.importExportDeckButton,
                style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                  color: AuraColors.champagneGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.deckIoHint,
                style: const TextStyle(
                  color: AuraColors.silverMuted,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                minLines: 5,
                maxLines: 9,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: controller.text),
                        );
                        if (sheetContext.mounted) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            SnackBar(content: Text(l10n.deckCopiedMessage)),
                          );
                        }
                      },
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      label: Text(l10n.copyDecklistButton),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await ref.read(decksProvider.notifier).importLines(
                          deckId: deck.id,
                          rawText: controller.text,
                        );
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext);
                        }
                      },
                      icon: const Icon(Icons.check, size: 18),
                      label: Text(l10n.applyDecklistButton),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showWishlistSheet(
    BuildContext context,
    DeckModel deck,
    DeckInventoryMatch match,
  ) async {
    final l10n = AppLocalizations.of(context);
    final missingLines = <String>[];
    for (final entry in deck.entries) {
      final owned = match.locationsByCardName[entry.name.toLowerCase()]
              ?.length ??
          0;
      final missing = entry.quantity - owned;
      if (missing > 0) {
        missingLines.add('${missing}x ${entry.name}');
      }
    }
    final wishlistText = missingLines.isEmpty
        ? '100% ${deck.title}'
        : 'Wishlist · ${deck.title}\n${missingLines.join('\n')}';

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AuraColors.obsidianVoid,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(
          color: AuraColors.champagneGold.withValues(alpha: 0.25),
        ),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Wishlist · ${deck.title}',
                style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                  color: AuraColors.champagneGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (missingLines.isEmpty)
                Text(
                  '100% ${deck.title}',
                  style: const TextStyle(color: AuraColors.emeraldAura),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 220),
                  child: SingleChildScrollView(
                    child: SelectableText(
                      missingLines.join('\n'),
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await Clipboard.setData(
                          ClipboardData(text: wishlistText),
                        );
                        if (sheetCtx.mounted) {
                          Navigator.pop(sheetCtx);
                        }
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(l10n.copyDecklistButton),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () =>
                          SharePlus.instance.share(ShareParams(text: wishlistText)),
                      icon: const Icon(Icons.ios_share, size: 18),
                      label: Text(l10n.shareBinder),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
