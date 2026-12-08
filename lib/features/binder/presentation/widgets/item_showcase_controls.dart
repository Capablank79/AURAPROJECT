import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ItemShowcaseControls extends StatelessWidget {
  const ItemShowcaseControls({
    required this.item,
    required this.slabGrader,
    required this.priceController,
    required this.costController,
    required this.slabScoreController,
    required this.slabCertController,
    required this.notesController,
    required this.saving,
    required this.onSlabGraderChanged,
    required this.onSave,
    required this.onDelete,
    this.onPriceEdited,
    this.onPreGrade,
    super.key,
  });

  final ItemModel item;
  final String? slabGrader;
  final TextEditingController priceController;
  final TextEditingController costController;
  final TextEditingController slabScoreController;
  final TextEditingController slabCertController;
  final TextEditingController notesController;
  final bool saving;
  final ValueChanged<String?> onSlabGraderChanged;
  final VoidCallback onSave;
  final VoidCallback onDelete;
  final VoidCallback? onPriceEdited;
  final VoidCallback? onPreGrade;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: priceController,
                onChanged: (_) => onPriceEdited?.call(),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.estimatedPriceLabel} (USD)',
                  prefixText: '\$ ',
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
                  prefixText: '\$ ',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String?>(
          initialValue: slabGrader,
          decoration: InputDecoration(labelText: l10n.slabGraderLabel),
          items: [
            DropdownMenuItem(value: null, child: Text(l10n.slabNoneOption)),
            const DropdownMenuItem(value: 'PSA', child: Text('PSA')),
            const DropdownMenuItem(value: 'BGS', child: Text('BGS')),
            const DropdownMenuItem(value: 'CGC', child: Text('CGC')),
          ],
          onChanged: onSlabGraderChanged,
        ),
        if (slabGrader != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: slabScoreController,
                  decoration: InputDecoration(labelText: l10n.slabScoreLabel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: slabCertController,
                  decoration: InputDecoration(labelText: l10n.slabCertLabel),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: notesController,
          minLines: 3,
          maxLines: 6,
          decoration: InputDecoration(
            labelText: l10n.notesLabel,
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: saving ? null : onSave,
          icon: const Icon(Icons.save_outlined),
          label: Text(l10n.saveChangesButton),
        ),
        if (onPreGrade != null) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: onPreGrade,
            icon: const Icon(Icons.straighten, color: AuraColors.solarGold),
            label: Text(l10n.preGraderOpenButton),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: saving ? null : onDelete,
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.moveToTrashButton),
          style: OutlinedButton.styleFrom(
            foregroundColor: AuraColors.psychicMagenta,
          ),
        ),
      ],
    );
  }
}
