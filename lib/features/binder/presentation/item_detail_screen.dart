import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/item_model.dart';
import '../../../core/utils/tcg_text_translator.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/providers/deck_providers.dart';
import '../../grader/presentation/pre_grader_teaser_sheet.dart';
import '../providers/binder_providers.dart';
import 'widgets/aura_ai_strategy_tab.dart';
import 'widgets/deck_picker_sheet.dart';
import 'widgets/item_detail_actions.dart';
import 'widgets/item_detail_actions_bar.dart';
import 'widgets/item_detail_hero.dart';
import 'widgets/item_metadata_card.dart';
import 'widgets/item_showcase_controls.dart';

class ItemDetailScreen extends ConsumerStatefulWidget {
  const ItemDetailScreen({
    required this.binderId,
    required this.itemId,
    this.publicView = false,
    super.key,
  });

  final String binderId;
  final String itemId;
  final bool publicView;

  @override
  ConsumerState<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends ConsumerState<ItemDetailScreen> {
  late String _currentItemId;

  @override
  void initState() {
    super.initState();
    _currentItemId = widget.itemId;
  }

  @override
  void didUpdateWidget(covariant ItemDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.itemId != oldWidget.itemId) {
      _currentItemId = widget.itemId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parameters = (binderId: widget.binderId, itemId: _currentItemId);
    final itemAsync = ref.watch(
      widget.publicView
          ? publicItemProvider(parameters)
          : itemProvider(parameters),
    );
    final binderAllowed = !widget.publicView ||
        ref.watch(publicBinderProvider(widget.binderId)).valueOrNull != null;
    final rawItems = binderAllowed
        ? (ref.watch(binderItemsProvider(widget.binderId)).valueOrNull ??
              const <ItemModel>[])
        : const <ItemModel>[];
    final sortedItems = List<ItemModel>.of(rawItems)
      ..sort((a, b) => a.positionIndex.compareTo(b.positionIndex));
    final currentIndex = sortedItems.indexWhere((e) => e.id == _currentItemId);

    return Scaffold(
      appBar: AppBar(
        title: itemAsync.when(
          data: (item) => Text(
            item == null
                ? l10n.itemUnavailable
                : TcgTextTranslator.displayCardName(
                    name: item.name,
                    metadata: item.metadata,
                    langCode: Localizations.localeOf(context).languageCode,
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          loading: () => Text(l10n.loading),
          error: (_, _) => Text(l10n.itemUnavailable),
        ),
        actions: [
          if (sortedItems.length > 1 && currentIndex >= 0) ...[
            IconButton(
              tooltip: l10n.previousCardTooltip,
              onPressed: currentIndex > 0
                  ? () => setState(
                      () => _currentItemId = sortedItems[currentIndex - 1].id,
                    )
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: l10n.nextCardTooltip,
              onPressed: currentIndex < sortedItems.length - 1
                  ? () => setState(
                      () => _currentItemId = sortedItems[currentIndex + 1].id,
                    )
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ],
      ),
      body: AuraBackdrop(
        child: SafeArea(
          child: itemAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: FilledButton.tonal(
                onPressed: () => ref.invalidate(
                  widget.publicView
                      ? publicItemProvider(parameters)
                      : itemProvider(parameters),
                ),
                child: Text(l10n.retryButton),
              ),
            ),
            data: (item) {
              if (item == null) {
                return Center(child: Text(l10n.itemUnavailable));
              }
              return _ItemDetailBody(
                key: ValueKey(item.id),
                binderId: widget.binderId,
                item: item,
                publicView: widget.publicView,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ItemDetailBody extends ConsumerStatefulWidget {
  const _ItemDetailBody({
    required this.binderId,
    required this.item,
    required this.publicView,
    super.key,
  });

  final String binderId;
  final ItemModel item;
  final bool publicView;

  @override
  ConsumerState<_ItemDetailBody> createState() => _ItemDetailBodyState();
}

class _ItemDetailBodyState extends ConsumerState<_ItemDetailBody> {
  late TextEditingController _notesController;
  late TextEditingController _priceController;
  late TextEditingController _costController;
  late TextEditingController _slabScoreController;
  late TextEditingController _slabCertController;
  late String? _slabGrader;
  bool _priceDirty = false;
  bool _saving = false;
  int _activeTab = 0;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.item.notes);
    _priceController = TextEditingController(
      text: widget.item.estimatedPrice?.toStringAsFixed(2) ?? '',
    );
    _costController = TextEditingController(
      text: widget.item.purchaseCost?.toStringAsFixed(2) ?? '',
    );
    _slabScoreController = TextEditingController(
      text: widget.item.slabScore ?? '10',
    );
    _slabCertController = TextEditingController(
      text: widget.item.slabCert ?? '',
    );
    _slabGrader = widget.item.slabGrader;
  }

  @override
  void didUpdateWidget(covariant _ItemDetailBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_priceDirty &&
        widget.item.estimatedPrice != oldWidget.item.estimatedPrice) {
      _priceController.text =
          widget.item.estimatedPrice?.toStringAsFixed(2) ?? '';
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _slabScoreController.dispose();
    _slabCertController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collectionLabel = CollectionL10n.collectionName(
      l10n,
      widget.item.collectionCode,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        ItemDetailHero(
          item: widget.item,
          isFoil: widget.item.isFoil,
          publicView: widget.publicView,
          onVerifyWithScanner: () => verifyDetailItemWithScanner(
            context,
            ref,
            binderId: widget.binderId,
            item: widget.item,
            collectionLabel: collectionLabel,
          ),
        ),
        const SizedBox(height: 12),
        if (!widget.publicView) ...[
          ItemDetailActionsBar(
            item: widget.item,
            isFoil: widget.item.isFoil,
            tradeStatus: widget.item.tradeStatus,
            saving: _saving,
            onToggleFoil: () => _runQuickSave(isFoil: !widget.item.isFoil),
            onTradeStatusChanged: (val) => _runQuickSave(tradeStatus: val),
            onAddToDeck: () => showDeckPickerSheet(context, item: widget.item),
          ),
          const SizedBox(height: 12),
        ],
        if (widget.publicView) ...[
          ItemMetadataCard(
            metadata: widget.item.metadata,
            estimatedPrice: widget.item.estimatedPrice,
          ),
          const SizedBox(height: 16),
          if (widget.item.notes?.isNotEmpty ?? false) ...[
            Text(
              l10n.notesLabel,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(widget.item.notes!),
            const SizedBox(height: 16),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                reportDetailItem(context, ref, item: widget.item),
            icon: const Icon(Icons.flag_outlined),
            label: Text(l10n.reportItemButton),
          ),
        ] else ...[
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 0, label: Text(l10n.tabSheetLabel)),
              ButtonSegment(value: 1, label: Text(l10n.tabAuraAiLabel)),
              ButtonSegment(value: 2, label: Text(l10n.itemEditTabLabel)),
            ],
            selected: {_activeTab},
            onSelectionChanged: (values) =>
                setState(() => _activeTab = values.first),
          ),
          const SizedBox(height: 12),
          if (_activeTab == 0)
            ItemMetadataCard(
              metadata: widget.item.metadata,
              estimatedPrice: widget.item.estimatedPrice,
            ),
          if (_activeTab == 1) AuraAiStrategyTab(item: widget.item),
          if (_activeTab == 2)
            ItemShowcaseControls(
              item: widget.item,
              slabGrader: _slabGrader,
              priceController: _priceController,
              costController: _costController,
              slabScoreController: _slabScoreController,
              slabCertController: _slabCertController,
              notesController: _notesController,
              saving: _saving,
              onPriceEdited: () => _priceDirty = true,
              onSlabGraderChanged: (val) => setState(() => _slabGrader = val),
              onSave: _save,
              onPreGrade: () {
                if (AppConstants.preGraderEnabled) {
                  context.push(
                    '/grader?imageUrl=${Uri.encodeComponent(widget.item.imageUrl)}&title=${Uri.encodeComponent(widget.item.name)}',
                  );
                } else {
                  showPreGraderProTeaserSheet(context);
                }
              },
              onDelete: () async {
                final deleted = await moveDetailItemToTrash(
                  context,
                  ref,
                  binderId: widget.binderId,
                  item: widget.item,
                );
                if (deleted && context.mounted) {
                  Navigator.of(context).pop();
                }
              },
            ),
        ],
      ],
    );
  }

  Future<void> _runQuickSave({bool? isFoil, String? tradeStatus}) async {
    setState(() => _saving = true);
    try {
      await quickSaveItemFields(
        ref,
        binderId: widget.binderId,
        item: widget.item,
        isFoil: isFoil,
        tradeStatus: tradeStatus,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final parsedPrice = double.tryParse(
        _priceController.text.trim().replaceAll(',', '.'),
      );
      final parsedCost = double.tryParse(
        _costController.text.trim().replaceAll(',', '.'),
      );
      final updated = widget.item
          .copyWith(
            estimatedPrice: parsedPrice,
            notes: _notesController.text.trim(),
          )
          .withVaultMetadata(
            clearSlab: _slabGrader == null,
            slabGrader: _slabGrader,
            slabScore: _slabGrader != null ? _slabScoreController.text : null,
            slabCert: _slabGrader != null ? _slabCertController.text : null,
            purchaseCost: parsedCost,
          );
      await ref.read(binderRepositoryProvider).updateItem(updated);
      _priceDirty = false;
      ref.invalidate(binderItemsProvider(widget.binderId));
      ref.invalidate(
        itemProvider((binderId: widget.binderId, itemId: widget.item.id)),
      );
      ref.invalidate(portfolioValuationProvider);
      ref.invalidate(deckInventoryMatchProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).saved)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
