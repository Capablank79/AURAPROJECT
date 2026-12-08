import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/item_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/utils/tcg_text_translator.dart';
import '../../../core/widgets/aura_card_image.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../../binder/presentation/widgets/fullscreen_card_viewer.dart';
import '../../binder/presentation/widgets/holo_foil_card_widget.dart';
import '../../binder/presentation/widgets/item_metadata_card.dart';
import '../data/catalog_repository.dart';
import 'widgets/card_preview_edit_panel.dart';
import 'widgets/card_preview_quick_bar.dart';
import 'widgets/card_preview_save_helper.dart';
import 'widgets/confirm_card_dialog.dart';

class _Draft {
  _Draft({required this.condition, required this.isFoil, required this.tradeStatus, required this.priceText, required this.costText, required this.notesText});
  final String condition, tradeStatus, priceText, costText, notesText;
  final bool isFoil;
}

class CardPreviewScreen extends ConsumerStatefulWidget {
  const CardPreviewScreen({
    this.result,
    this.gallery,
    this.initialIndex = 0,
    this.fromApiSearch = false,
    this.pickBinderOnSave = false,
    this.onSavedAtIndex,
    this.onDraftSavedAtIndex,
    super.key,
  }) : assert(result != null || (gallery != null && gallery.length > 0));

  final CatalogResult? result;
  final List<CatalogResult>? gallery;
  final int initialIndex;
  final bool fromApiSearch;
  final bool pickBinderOnSave;
  final void Function(int index, ConfirmCardSelection selection)? onSavedAtIndex;
  final void Function(int index, ConfirmCardSelection selection)? onDraftSavedAtIndex;

  @override
  ConsumerState<CardPreviewScreen> createState() => _CardPreviewScreenState();
}

class _CardPreviewScreenState extends ConsumerState<CardPreviewScreen> {
  final Map<int, _Draft> _drafts = {};
  late int _currentIndex;
  int _activeTab = 0;
  bool _saving = false;
  late String _condition;
  late bool _isFoil;
  late String _tradeStatus;
  final _priceController = TextEditingController();
  final _costController = TextEditingController();
  final _notesController = TextEditingController();

  List<CatalogResult> get _items => widget.gallery ?? [widget.result!];
  CatalogResult get _currentResult => _items[_currentIndex];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _items.length - 1);
    _hydrateFor(_currentIndex);
  }

  void _hydrateFor(int index) {
    final draft = _drafts[index];
    final item = _items[index];
    _condition = draft?.condition ?? 'NM';
    _isFoil = draft?.isFoil ?? (item.metadata['foil_hint'] == true);
    _tradeStatus = draft?.tradeStatus ?? (widget.fromApiSearch ? ItemTradeStatus.wishlistApi : ItemTradeStatus.none);
    _priceController.text = draft?.priceText ?? (item.estimatedPrice?.toStringAsFixed(2) ?? '');
    _costController.text = draft?.costText ?? '';
    _notesController.text = draft?.notesText ?? '';
  }

  void _switchIndex(int next) {
    if (next < 0 || next >= _items.length || next == _currentIndex) return;
    _drafts[_currentIndex] = _Draft(
      condition: _condition,
      isFoil: _isFoil,
      tradeStatus: _tradeStatus,
      priceText: _priceController.text,
      costText: _costController.text,
      notesText: _notesController.text,
    );
    setState(() {
      _currentIndex = next;
      _hydrateFor(next);
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _parsedDouble(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  ConfirmCardSelection _buildSelection() => ConfirmCardSelection(
    condition: _condition,
    isFoil: _isFoil,
    estimatedPrice: _parsedDouble(_priceController),
    purchaseCost: _parsedDouble(_costController),
    tradeStatus: _tradeStatus,
    notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
  );

  ItemModel _buildDraftItem() {
    final s = _buildSelection();
    return _currentResult
        .toItem(binderId: 'preview', userId: 'preview', positionIndex: 0, condition: s.condition, isFoil: s.isFoil)
        .copyWith(estimatedPrice: s.estimatedPrice, notes: s.notes)
        .withVaultMetadata(
          verificationOrigin: widget.fromApiSearch ? ItemVerificationOrigin.apiUnverified : ItemVerificationOrigin.scanned,
          tradeStatus: s.tradeStatus,
          purchaseCost: s.purchaseCost,
        );
  }

  Future<void> _onPrimarySave() async {
    final selection = _buildSelection();
    if (!widget.pickBinderOnSave) {
      Navigator.of(context).pop(selection);
      return;
    }
    setState(() => _saving = true);
    try {
      final ok = await saveCardPreviewToBinder(
        context: context,
        ref: ref,
        result: _currentResult,
        selection: selection,
        fromApiSearch: widget.fromApiSearch,
      );
      if (!ok || !mounted) return;
      widget.onSavedAtIndex?.call(_currentIndex, selection);
      Navigator.of(context).pop(selection);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isGuestPick = widget.pickBinderOnSave && ref.watch(authStateProvider) == null;
    final draftItem = _buildDraftItem();
    final nameParts = TcgTextTranslator.splitDisplayCardName(
      name: _currentResult.name,
      metadata: _currentResult.metadata,
      langCode: Localizations.localeOf(context).languageCode,
    );
    final halo = _isFoil ? AuraColors.solarGold : AuraColors.manaCyan;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              nameParts.primary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            if (nameParts.secondary != null)
              Text(
                nameParts.secondary!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AuraColors.silverMuted,
                ),
              ),
          ],
        ),
        actions: [
          if (widget.fromApiSearch)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Chip(
                label: Text(l10n.sourceApiPill, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AuraColors.psychicMagenta)),
              ),
            ),
          if (_items.length > 1) ...[
            IconButton(tooltip: l10n.previousCardTooltip, icon: const Icon(Icons.chevron_left), onPressed: _currentIndex > 0 ? () => _switchIndex(_currentIndex - 1) : null),
            IconButton(tooltip: l10n.nextCardTooltip, icon: const Icon(Icons.chevron_right), onPressed: _currentIndex < _items.length - 1 ? () => _switchIndex(_currentIndex + 1) : null),
          ],
        ],
      ),
      body: AuraBackdrop(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cardHeight = (constraints.maxHeight * 0.32).clamp(96.0, 220.0);
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: RadialGradient(colors: [halo.withValues(alpha: _isFoil ? 0.22 : 0.12), AuraColors.smokedCharcoal.withValues(alpha: 0.45)]),
                          border: Border.all(color: halo.withValues(alpha: 0.3)),
                        ),
                        child: SizedBox(
                          height: cardHeight,
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 0.714,
                              child: HolographicTiltWrapper(
                                enabled: _isFoil,
                                builder: (context, x, y, _) => GestureDetector(
                                  onTap: () => showFullscreenCardViewer(
                                    context,
                                    item: draftItem,
                                    imageUrl: draftItem.imageUrl,
                                    showFoil: _isFoil,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: HoloFoilImageEffect(
                                      enabled: _isFoil,
                                      tiltX: x,
                                      tiltY: y,
                                      child: draftItem.imageUrl.startsWith('mock://')
                                          ? AuraCardCrestPlaceholder(name: draftItem.name)
                                          : AuraCardImage(
                                              imageUrl: draftItem.imageUrl,
                                              fallbackImageUrl: draftItem.metadata['fallbackImageUrl']?.toString(),
                                              fit: BoxFit.cover,
                                              placeholder: AuraCardCrestPlaceholder(name: draftItem.name),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      CardPreviewQuickBar(
                        isFoil: _isFoil,
                        condition: _condition,
                        estimatedPrice: draftItem.estimatedPrice,
                        onFoilChanged: (v) => setState(() => _isFoil = v),
                        onConditionChanged: (v) => setState(() => _condition = v),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: [
                          ButtonSegment(value: 0, label: Text(l10n.tabSheetLabel)),
                          ButtonSegment(value: 1, label: Text(l10n.itemEditTabLabel)),
                        ],
                        selected: {_activeTab},
                        onSelectionChanged: (s) => setState(() => _activeTab = s.first),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, color: AuraColors.silverMuted.withValues(alpha: 0.18)),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                    child: _activeTab == 0
                        ? ItemMetadataCard(metadata: draftItem.metadata, estimatedPrice: draftItem.estimatedPrice)
                        : CardPreviewEditPanel(
                            tradeStatus: _tradeStatus,
                            fromApiSearch: widget.fromApiSearch,
                            priceController: _priceController,
                            costController: _costController,
                            notesController: _notesController,
                            onTradeStatusChanged: (v) => setState(() => _tradeStatus = v),
                            onPriceEdited: () => setState(() {}),
                          ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              if (widget.onDraftSavedAtIndex != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                    ),
                    onPressed: _saving ? null : () {
                      widget.onDraftSavedAtIndex!(_currentIndex, _buildSelection());
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: Text(
                      l10n.saveChangesButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  ),
                  onPressed: _saving ? null : _onPrimarySave,
                  icon: _saving ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Icon(isGuestPick ? Icons.login : Icons.bookmark_add_outlined, size: 18),
                  label: Text(
                    isGuestPick ? l10n.saveDeckToAccountButton : l10n.addToShowcaseButton,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
