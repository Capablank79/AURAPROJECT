import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ItemDetailActionsBar extends StatelessWidget {
  const ItemDetailActionsBar({
    required this.item,
    required this.isFoil,
    required this.tradeStatus,
    required this.saving,
    required this.onToggleFoil,
    required this.onTradeStatusChanged,
    required this.onAddToDeck,
    super.key,
  });

  final ItemModel item;
  final bool isFoil;
  final String tradeStatus;
  final bool saving;
  final VoidCallback onToggleFoil;
  final ValueChanged<String> onTradeStatusChanged;
  final VoidCallback onAddToDeck;

  String _tradeLabel(AppLocalizations l10n) {
    return switch (tradeStatus) {
      ItemTradeStatus.forTrade => l10n.tradeBadgeShort,
      ItemTradeStatus.forSale => l10n.saleBadgeShort,
      _ => l10n.tradeStatusNone,
    };
  }

  Future<void> _pickTradeStatus(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AuraColors.smokedCharcoal,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.tradeStatusLabel)),
            for (final option in [
              (ItemTradeStatus.none, l10n.tradeStatusNone, Icons.inventory_2_outlined),
              (ItemTradeStatus.forTrade, l10n.tradeStatusForTrade, Icons.swap_horiz),
              (ItemTradeStatus.forSale, l10n.tradeStatusForSale, Icons.sell_outlined),
            ])
              ListTile(
                leading: Icon(option.$3),
                title: Text(option.$2),
                trailing: tradeStatus == option.$1
                    ? const Icon(Icons.check, color: AuraColors.solarGold)
                    : null,
                onTap: () => Navigator.pop(ctx, option.$1),
              ),
          ],
        ),
      ),
    );
    if (selected != null && selected != tradeStatus) {
      onTradeStatusChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verified = item.isPhysicallyVerified;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AuraColors.silverMuted.withValues(alpha: 0.2),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.spaceEvenly,
        children: [
          FilterChip(
            avatar: Icon(
              isFoil ? Icons.auto_awesome : Icons.auto_awesome_outlined,
              size: 16,
              color: isFoil ? AuraColors.solarGold : AuraColors.silverMuted,
            ),
            label: Text(l10n.foilLabel),
            selected: isFoil,
            selectedColor: AuraColors.solarGold.withValues(alpha: 0.2),
            checkmarkColor: AuraColors.solarGold,
            onSelected: saving ? null : (_) => onToggleFoil(),
          ),
          ActionChip(
            avatar: Icon(
              tradeStatus == ItemTradeStatus.forSale
                  ? Icons.sell_outlined
                  : Icons.swap_horiz,
              size: 16,
              color: verified ? AuraColors.manaCyan : AuraColors.silverMuted,
            ),
            label: Text(_tradeLabel(l10n)),
            onPressed:
                (saving || !verified) ? null : () => _pickTradeStatus(context),
          ),
          ActionChip(
            avatar: const Icon(
              Icons.layers_outlined,
              size: 16,
              color: AuraColors.emeraldAura,
            ),
            label: Text(l10n.addToDeckButton),
            onPressed: saving ? null : onAddToDeck,
          ),
        ],
      ),
    );
  }
}
