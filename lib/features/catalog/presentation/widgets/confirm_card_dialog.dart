import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';

class ConfirmCardSelection {
  const ConfirmCardSelection({
    required this.condition,
    required this.isFoil,
    this.estimatedPrice,
    this.purchaseCost,
    this.tradeStatus = ItemTradeStatus.none,
    this.slabGrader,
    this.slabScore,
    this.slabCert,
  });

  final String condition;
  final bool isFoil;
  final double? estimatedPrice;
  final double? purchaseCost;
  final String tradeStatus;
  final String? slabGrader;
  final String? slabScore;
  final String? slabCert;
}

Future<ConfirmCardSelection?> showConfirmCardDialog(
  BuildContext context, {
  required CatalogResult result,
  bool fromApiSearch = false,
}) {
  return showDialog<ConfirmCardSelection>(
    context: context,
    builder: (context) => _ConfirmCardDialog(
      result: result,
      fromApiSearch: fromApiSearch,
    ),
  );
}

class _ConfirmCardDialog extends ConsumerStatefulWidget {
  const _ConfirmCardDialog({
    required this.result,
    required this.fromApiSearch,
  });

  final CatalogResult result;
  final bool fromApiSearch;

  @override
  ConsumerState<_ConfirmCardDialog> createState() => _ConfirmCardDialogState();
}

class _ConfirmCardDialogState extends ConsumerState<_ConfirmCardDialog> {
  String _condition = 'NM';
  bool _isFoil = false;
  late String _tradeStatus;
  String? _slabGrader;
  late final TextEditingController _priceController;
  final _costController = TextEditingController();
  final _slabScoreController = TextEditingController(text: '10');
  final _slabCertController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _isFoil = widget.result.metadata['foil_hint'] == true;
    _tradeStatus = widget.fromApiSearch
        ? ItemTradeStatus.wishlistApi
        : ItemTradeStatus.none;
    _priceController = TextEditingController(
      text: widget.result.estimatedPrice?.toStringAsFixed(2) ?? '',
    );
  }

  @override
  void dispose() {
    _priceController.dispose();
    _costController.dispose();
    _slabScoreController.dispose();
    _slabCertController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);
    final parsedPrice = double.tryParse(
      _priceController.text.trim().replaceAll(',', '.'),
    );

    return AlertDialog(
      backgroundColor: AuraColors.smokedCharcoal,
      title: Text(l10n.confirmAddCardTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CardPreviewHeader(
              result: widget.result,
              formatUsd: formatUsd,
              fromApiSearch: widget.fromApiSearch,
            ),
            const SizedBox(height: 10),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(l10n.isFoilQuestion),
              value: _isFoil,
              onChanged: (value) => setState(() => _isFoil = value),
            ),
            ExpansionTile(
              initiallyExpanded: false,
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(top: 6),
              title: Text(
                l10n.optionalDetailsLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AuraColors.silverMuted,
                ),
              ),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _condition,
                  isExpanded: true,
                  isDense: true,
                  decoration: InputDecoration(labelText: l10n.conditionLabel),
                  items: [
                    DropdownMenuItem(
                      value: 'NM',
                      child: Text(l10n.conditionNm, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'LP',
                      child: Text(l10n.conditionLp, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'MP',
                      child: Text(l10n.conditionMp, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'HP',
                      child: Text(l10n.conditionHp, overflow: TextOverflow.ellipsis),
                    ),
                    DropdownMenuItem(
                      value: 'SEALED',
                      child: Text(
                        l10n.conditionSealed,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _condition = value ?? _condition),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: '${l10n.estimatedPriceLabel} (USD)',
                          prefixText: '\$ ',
                          helperText: parsedPrice != null && parsedPrice > 0
                              ? formatUsd(parsedPrice)
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _costController,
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
                const SizedBox(height: 10),
                if (!widget.fromApiSearch) ...[
                  DropdownButtonFormField<String>(
                    initialValue: _tradeStatus,
                    isExpanded: true,
                    isDense: true,
                    decoration: InputDecoration(labelText: l10n.tradeStatusLabel),
                    items: [
                      DropdownMenuItem(
                        value: ItemTradeStatus.none,
                        child: Text(
                          l10n.tradeStatusNone,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: ItemTradeStatus.forTrade,
                        child: Text(
                          l10n.tradeStatusForTrade,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      DropdownMenuItem(
                        value: ItemTradeStatus.forSale,
                        child: Text(
                          l10n.tradeStatusForSale,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _tradeStatus = value ?? _tradeStatus),
                  ),
                  const SizedBox(height: 10),
                ],
                DropdownButtonFormField<String?>(
                  initialValue: _slabGrader,
                  isExpanded: true,
                  isDense: true,
                  decoration: InputDecoration(labelText: l10n.slabGraderLabel),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        l10n.slabNoneOption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const DropdownMenuItem(
                      value: 'PSA',
                      child: Text('PSA', overflow: TextOverflow.ellipsis),
                    ),
                    const DropdownMenuItem(
                      value: 'BGS',
                      child: Text('BGS', overflow: TextOverflow.ellipsis),
                    ),
                    const DropdownMenuItem(
                      value: 'CGC',
                      child: Text('CGC', overflow: TextOverflow.ellipsis),
                    ),
                  ],
                  onChanged: (value) => setState(() => _slabGrader = value),
                ),
                if (_slabGrader != null) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _slabScoreController,
                          decoration: InputDecoration(
                            labelText: l10n.slabScoreLabel,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _slabCertController,
                          decoration: InputDecoration(
                            labelText: l10n.slabCertLabel,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AuraColors.solarGold,
            foregroundColor: AuraColors.obsidianVoid,
          ),
          onPressed: () => Navigator.pop(
            context,
            ConfirmCardSelection(
              condition: _condition,
              isFoil: _isFoil,
              estimatedPrice: parsedPrice,
              purchaseCost: double.tryParse(
                _costController.text.trim().replaceAll(',', '.'),
              ),
              tradeStatus: widget.fromApiSearch
                  ? ItemTradeStatus.wishlistApi
                  : _tradeStatus,
              slabGrader: _slabGrader,
              slabScore: _slabGrader != null ? _slabScoreController.text : null,
              slabCert: _slabGrader != null ? _slabCertController.text : null,
            ),
          ),
          child: Text(l10n.addToShowcaseButton),
        ),
      ],
    );
  }
}

class _CardPreviewHeader extends StatelessWidget {
  const _CardPreviewHeader({
    required this.result,
    required this.formatUsd,
    required this.fromApiSearch,
  });

  final CatalogResult result;
  final String Function(double) formatUsd;
  final bool fromApiSearch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 46,
            height: 64,
            child: Image.network(
              result.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.style, color: AuraColors.champagneGold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: (fromApiSearch
                              ? AuraColors.manaCyan
                              : AuraColors.emeraldAura)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: (fromApiSearch
                                ? AuraColors.manaCyan
                                : AuraColors.emeraldAura)
                            .withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      fromApiSearch ? l10n.sourceApiPill : l10n.sourcePhysicalPill,
                      style: TextStyle(
                        color: fromApiSearch
                            ? AuraColors.manaCyan
                            : AuraColors.emeraldAura,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              if (result.metadata['expansion'] != null)
                Text(
                  result.metadata['expansion'].toString(),
                  style: const TextStyle(
                    color: AuraColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              if (result.estimatedPrice != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    formatUsd(result.estimatedPrice!),
                    style: const TextStyle(
                      color: AuraColors.solarGold,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
