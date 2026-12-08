import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/models/deck_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../binder/data/repositories/binder_repository.dart';
import '../../../binder/presentation/widgets/create_binder_sheet.dart';
import '../../../binder/providers/binder_providers.dart';
import '../../data/catalog_repository.dart';
import '../../providers/deck_providers.dart';
import '../../providers/provisional_deck_provider.dart';
import '../card_preview_screen.dart';
import 'confirm_card_dialog.dart';

Future<void> openProvisionalEntryPreview(
  BuildContext context,
  WidgetRef ref, {
  required int index,
  required List<DeckCardEntry> entries,
  required String gameType,
}) async {
  final gallery = entries
      .map(
        (e) => e.toCatalogResult(
          fallbackCollectionCode: gameType,
          sourceType: 'scan_provisional',
        ),
      )
      .toList(growable: false);

  await Navigator.of(context).push<ConfirmCardSelection?>(
    MaterialPageRoute(
      builder: (_) => CardPreviewScreen(
        gallery: gallery,
        initialIndex: index,
        pickBinderOnSave: true,
        onSavedAtIndex: (savedIdx, _) {
          ref.read(provisionalDeckProvider.notifier).updateQuantity(savedIdx, -1);
        },
        onDraftSavedAtIndex: (editedIdx, selection) {
          ref.read(provisionalDeckProvider.notifier).updateEntry(
            editedIdx,
            isFoil: selection.isFoil,
            estimatedUnitUsd: selection.estimatedPrice,
          );
        },
      ),
    ),
  );
}

Future<T?> _showTargetPickerSheet<T>({
  required BuildContext context,
  required String title,
  required Color accentColor,
  required List<T> items,
  required Widget Function(BuildContext sheetCtx, T item) itemBuilder,
  required String emptyHint,
  required String createLabel,
  required Future<void> Function(BuildContext sheetCtx) onCreatePressed,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AuraColors.smokedCharcoal,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetCtx) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  emptyHint,
                  style: const TextStyle(color: AuraColors.silverMuted),
                ),
              )
            else
              ...items.map((item) => itemBuilder(sheetCtx, item)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => onCreatePressed(sheetCtx),
              icon: const Icon(Icons.add),
              label: Text(createLabel),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> sendProvisionalToBinder({
  required BuildContext context,
  required WidgetRef ref,
  required AppLocalizations l10n,
  required ValueChanged<bool> onSavingChanged,
}) async {
  final state = ref.read(provisionalDeckProvider);
  if (state.entries.isEmpty) return;
  final binders = await ref.read(bindersProvider.future);
  if (!context.mounted) return;
  final codes = state.entries
      .map((e) => e.collectionCode ?? state.gameType)
      .toSet();
  final compatible = binders
      .where((b) => b.collectionCode == 'other_card' || codes.contains(b.collectionCode))
      .toList(growable: false);

  final selected = await _showTargetPickerSheet<BinderModel>(
    context: context,
    title: l10n.selectTargetBinderTitle,
    accentColor: AuraColors.champagneGold,
    items: compatible,
    emptyHint: l10n.noCompatibleBinderHint,
    createLabel: l10n.addBinderButton,
    itemBuilder: (sheetCtx, b) => ListTile(
      leading: const Icon(Icons.collections_bookmark_outlined, color: AuraColors.solarGold),
      title: Text(b.title),
      subtitle: Text(CollectionL10n.binderCollectionLabel(l10n, b)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(sheetCtx).pop(b),
    ),
    onCreatePressed: (sheetCtx) async {
      Navigator.of(sheetCtx).pop();
      await showCreateBinderFlow(context, ref);
    },
  );
  if (selected == null || !context.mounted) return;

  onSavingChanged(true);
  try {
    final count = await commitProvisionalScansToBinder(ref, binder: selected);
    if (!context.mounted) return;
    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.saved)));
      if (ref.read(provisionalDeckProvider).entries.isEmpty) {
        context.go('/home');
      }
    }
  } on BinderCapacityException {
    if (!context.mounted) return;
    final existing = await ref.read(binderRepositoryProvider).getItems(selected.id);
    final remaining = (selected.maxSlots - existing.length).clamp(0, selected.maxSlots);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.binderCapacityError(selected.title, remaining))),
      );
    }
  } finally {
    if (context.mounted) onSavingChanged(false);
  }
}

Future<void> sendProvisionalToDeck({
  required BuildContext context,
  required WidgetRef ref,
  required AppLocalizations l10n,
  required ValueChanged<bool> onSavingChanged,
}) async {
  final state = ref.read(provisionalDeckProvider);
  if (state.entries.isEmpty) return;
  final decks = await ref.read(decksProvider.future);
  if (!context.mounted) return;

  final selected = await _showTargetPickerSheet<DeckModel>(
    context: context,
    title: l10n.selectTargetDeckTitle,
    accentColor: AuraColors.manaCyan,
    items: decks,
    emptyHint: l10n.noDecksEmptyHint,
    createLabel: l10n.createNewDeckButton,
    itemBuilder: (sheetCtx, d) => ListTile(
      leading: const Icon(Icons.style_outlined, color: AuraColors.manaCyan),
      title: Text(d.title),
      subtitle: Text(CollectionL10n.collectionName(l10n, d.gameType)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(sheetCtx).pop(d),
    ),
    onCreatePressed: (sheetCtx) async {
      final created = await ref.read(decksProvider.notifier).createDeck(
        title: '${l10n.tabDecks} ${decks.length + 1}',
        gameType: state.gameType,
      );
      if (sheetCtx.mounted) Navigator.of(sheetCtx).pop(created);
    },
  );
  if (selected == null || !context.mounted) return;

  onSavingChanged(true);
  try {
    final matching = state.entries.where((e) => (e.collectionCode ?? state.gameType) == selected.gameType);
    final committedKeys = <String>{};
    for (final entry in matching) {
      committedKeys.add(provisionalEntryKey(entry));
      for (var i = 0; i < entry.quantity; i++) {
        await ref.read(decksProvider.notifier).addCard(
          deckId: selected.id,
          cardName: entry.name,
          cost: entry.cost,
          estimatedUnitUsd: entry.estimatedUnitUsd,
          imageUrl: entry.imageUrl,
        );
      }
    }
    ref.read(provisionalDeckProvider.notifier).removeEntries(committedKeys);
    ref.read(selectedDeckIdProvider.notifier).select(selected.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.saved)));
      if (ref.read(provisionalDeckProvider).entries.isEmpty) context.go('/home');
    }
  } finally {
    if (context.mounted) onSavingChanged(false);
  }
}

Future<void> discardProvisionalAndExit({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final total = ref.read(provisionalDeckProvider).totalCards;
  if (total > 0) {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AuraColors.smokedCharcoal,
        content: Text(l10n.discardDeckConfirm(total)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogCtx, false), child: Text(l10n.cancelButton)),
          FilledButton(onPressed: () => Navigator.pop(dialogCtx, true), child: Text(l10n.discardProvisionalDeckButton)),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
  }
  ref.read(provisionalDeckProvider.notifier).clear();
  final user = ref.read(authStateProvider);
  if (user == null && context.canPop()) {
    context.pop();
  } else {
    context.go(user == null ? '/auth' : '/home');
  }
}
