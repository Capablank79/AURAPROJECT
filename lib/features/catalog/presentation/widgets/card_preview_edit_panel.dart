import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Editable card valuation, trade status, and notes inside [CardPreviewScreen].
class CardPreviewEditPanel extends StatelessWidget {
  const CardPreviewEditPanel({
    required this.tradeStatus,
    required this.fromApiSearch,
    required this.priceController,
    required this.costController,
    required this.notesController,
    required this.onTradeStatusChanged,
    required this.onPriceEdited,
    super.key,
  });

  final String tradeStatus;
  final bool fromApiSearch;
  final TextEditingController priceController;
  final TextEditingController costController;
  final TextEditingController notesController;
  final ValueChanged<String> onTradeStatusChanged;
  final VoidCallback onPriceEdited;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AuraColors.smokedCharcoal.withValues(alpha: 0.92),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AuraColors.champagneGold.withValues(alpha: 0.22),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: priceController,
                    onChanged: (_) => onPriceEdited(),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.estimatedPriceLabel,
                      prefixText: '\$',
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: costController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.purchaseCostLabel,
                      prefixText: '\$',
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: tradeStatus,
              isExpanded: true,
              isDense: true,
              decoration: InputDecoration(labelText: l10n.tradeStatusLabel),
              items: [
                DropdownMenuItem(
                  value: ItemTradeStatus.none,
                  child: Text(l10n.tradeStatusNone),
                ),
                if (!fromApiSearch) ...[
                  DropdownMenuItem(
                    value: ItemTradeStatus.forTrade,
                    child: Text(l10n.tradeStatusForTrade),
                  ),
                  DropdownMenuItem(
                    value: ItemTradeStatus.forSale,
                    child: Text(l10n.tradeStatusForSale),
                  ),
                ] else
                  DropdownMenuItem(
                    value: ItemTradeStatus.wishlistApi,
                    child: Text(l10n.tradeStatusWishlistApi),
                  ),
              ],
              onChanged: (v) => onTradeStatusChanged(v ?? tradeStatus),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: notesController,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: l10n.notesLabel,
                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
