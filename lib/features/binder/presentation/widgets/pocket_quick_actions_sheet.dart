import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/providers/deck_providers.dart';
import '../../providers/binder_providers.dart';
import 'deck_picker_sheet.dart';

Future<void> showPocketQuickActionsSheet(
  BuildContext context,
  WidgetRef ref, {
  required BinderModel binder,
  required ItemModel item,
  required List<ItemModel> allItems,
  required VoidCallback onOpenDetail,
}) async {
  final l10n = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final title = TcgTextTranslator.displayCardName(
    name: item.name,
    metadata: item.metadata,
    langCode: lang,
  );

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AuraColors.smokedCharcoal,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AuraColors.champagneGold,
              ),
            ),
            subtitle: Text(l10n.quickActionsTitle),
          ),
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: Text(l10n.openDetailsAction),
            onTap: () {
              Navigator.pop(sheetCtx);
              onOpenDetail();
            },
          ),
          ListTile(
            leading: Icon(
              item.isFoil ? Icons.auto_awesome : Icons.auto_awesome_outlined,
              color: item.isFoil ? AuraColors.solarGold : null,
            ),
            title: Text(l10n.toggleFoilAction),
            trailing: Switch(
              value: item.isFoil,
              onChanged: (_) async {
                Navigator.pop(sheetCtx);
                await _toggleFoil(context, ref, binder: binder, item: item);
              },
            ),
            onTap: () async {
              Navigator.pop(sheetCtx);
              await _toggleFoil(context, ref, binder: binder, item: item);
            },
          ),
          ListTile(
            leading: const Icon(Icons.swap_horiz_outlined),
            title: Text(l10n.moveCardAction),
            onTap: () async {
              Navigator.pop(sheetCtx);
              await _showCrossPageMovePicker(
                context,
                ref,
                binder: binder,
                item: item,
                allItems: allItems,
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.style_outlined),
            title: Text(l10n.addToDeckButton),
            onTap: () {
              Navigator.pop(sheetCtx);
              showDeckPickerSheet(context, item: item);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.delete_outline,
              color: AuraColors.psychicMagenta,
            ),
            title: Text(
              l10n.moveToTrashButton,
              style: const TextStyle(color: AuraColors.psychicMagenta),
            ),
            onTap: () async {
              Navigator.pop(sheetCtx);
              await ref.read(binderRepositoryProvider).moveItemToTrash(item.id);
              ref.invalidate(binderItemsProvider(binder.id));
              ref.invalidate(bindersProvider);
              ref.invalidate(trashedItemsProvider);
              ref.invalidate(portfolioValuationProvider);
              ref.invalidate(deckInventoryMatchProvider);
            },
          ),
        ],
      ),
    ),
  );
}

Future<void> _toggleFoil(
  BuildContext context,
  WidgetRef ref, {
  required BinderModel binder,
  required ItemModel item,
}) async {
  final nextFoil = !item.isFoil;
  final nextPrice = nextFoil
      ? (item.metadata['priceFoil'] as num?)?.toDouble()
      : (item.metadata['priceNormal'] as num?)?.toDouble();
  final updated = item.copyWith(
    isFoil: nextFoil,
    estimatedPrice: nextPrice ?? item.estimatedPrice,
  );
  await ref.read(binderRepositoryProvider).updateItem(updated);
  ref.invalidate(binderItemsProvider(binder.id));
  ref.invalidate(itemProvider((binderId: binder.id, itemId: item.id)));
  ref.invalidate(portfolioValuationProvider);
  ref.invalidate(deckInventoryMatchProvider);
}

Future<void> _showCrossPageMovePicker(
  BuildContext context,
  WidgetRef ref, {
  required BinderModel binder,
  required ItemModel item,
  required List<ItemModel> allItems,
}) async {
  final l10n = AppLocalizations.of(context);
  final perSheet = slotsPerSheetForFormat(binder.gridFormat);
  final cols = gridCrossAxisCountForFormat(binder.gridFormat);
  final pageCount = (binder.maxSlots / perSheet).ceil().clamp(1, 999);
  final occupied = {for (final e in allItems) e.positionIndex: e};
  var selectedPage = (item.positionIndex / perSheet).floor();

  final targetPos = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: AuraColors.obsidianVoid,
    isScrollControlled: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final start = selectedPage * perSheet;
        final count = (binder.maxSlots - start).clamp(0, perSheet);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.moveCardAction,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: selectedPage > 0
                          ? () => setLocal(() => selectedPage--)
                          : null,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Text(l10n.pageNumber(selectedPage + 1)),
                    IconButton(
                      onPressed: selectedPage < pageCount - 1
                          ? () => setLocal(() => selectedPage++)
                          : null,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: count,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.35,
                  ),
                  itemBuilder: (_, idx) {
                    final pos = start + idx;
                    final occupant = occupied[pos];
                    final isCurrent = pos == item.positionIndex;
                    return OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(4),
                        side: BorderSide(
                          color: isCurrent
                              ? AuraColors.solarGold
                              : occupant == null
                              ? AuraColors.emeraldAura.withValues(alpha: 0.6)
                              : AuraColors.manaCyan.withValues(alpha: 0.5),
                        ),
                      ),
                      onPressed: isCurrent ? null : () => Navigator.pop(ctx, pos),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '#${pos + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            occupant == null
                                ? l10n.targetSlotFree
                                : l10n.targetSlotOccupied,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              color: occupant == null
                                  ? AuraColors.emeraldAura
                                  : AuraColors.silverMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  if (targetPos == null || !context.mounted) return;
  await ref.read(binderRepositoryProvider).swapItemPositions(
        binderId: binder.id,
        fromPosition: item.positionIndex,
        toPosition: targetPos,
      );
  ref.invalidate(binderItemsProvider(binder.id));
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.positionsSwappedMessage)));
  }
}
