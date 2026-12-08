import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';
import '../../domain/scan_card_parser.dart';

class ScannerZonalReticle extends StatelessWidget {
  const ScannerZonalReticle({
    required this.locked,
    required this.streaming,
    super.key,
  });

  final bool locked;
  final bool streaming;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final frameColor = locked ? AuraColors.emeraldAura : AuraColors.solarGold;

    return IgnorePointer(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: frameColor.withValues(alpha: locked ? 0.85 : 0.45),
            width: locked ? 2.4 : 1.5,
          ),
        ),
        child: Stack(
          children: [
            if (streaming && !locked)
              Positioned(
                top: 12,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AuraColors.obsidianVoid.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AuraColors.manaCyan.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      l10n.scannerStreamActiveBadge,
                      style: const TextStyle(
                        color: AuraColors.manaCyan,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ScannerDetectedArHud extends ConsumerStatefulWidget {
  const ScannerDetectedArHud({
    required this.candidates,
    required this.scanMatch,
    required this.onConfirm,
    required this.onRescan,
    this.expandedMode = false,
    super.key,
  });

  final List<CatalogResult> candidates;
  final CardScanMatch scanMatch;
  final void Function(CatalogResult selected, bool isFoil) onConfirm;
  final VoidCallback onRescan;
  final bool expandedMode;

  @override
  ConsumerState<ScannerDetectedArHud> createState() =>
      _ScannerDetectedArHudState();
}

class _ScannerDetectedArHudState extends ConsumerState<ScannerDetectedArHud> {
  late PageController _pageController;
  int _selectedIndex = 0;
  bool? _foilOverride;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.86);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ScannerDetectedArHud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.candidates, oldWidget.candidates)) {
      _selectedIndex = 0;
      _foilOverride = null;
      if (_pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    }
  }

  bool _isFoilDefault(CatalogResult card) => card.metadata['foilOnly'] == true;

  double? _resolvePrice(CatalogResult card, bool isFoil) {
    final priceNormal = card.metadata['priceNormal'] as double?;
    final priceFoil = card.metadata['priceFoil'] as double?;
    if (isFoil) {
      return priceFoil;
    }
    return priceNormal ?? card.estimatedPrice;
  }

  String _localizedCardTitle(BuildContext context, CatalogResult card) {
    return TcgTextTranslator.displayCardName(
      name: card.name,
      metadata: card.metadata,
      langCode: Localizations.localeOf(context).languageCode,
    );
  }

  void _goToPage(int index) {
    if (index < 0 || index >= widget.candidates.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);
    final safeIndex = _selectedIndex.clamp(0, widget.candidates.length - 1);
    final card = widget.candidates[safeIndex];
    final isFoil = _foilOverride ?? _isFoilDefault(card);
    final effectivePrice = _resolvePrice(card, isFoil);

    final pageView = PageView.builder(
      controller: _pageController,
      itemCount: widget.candidates.length,
      onPageChanged: (index) {
        setState(() {
          _selectedIndex = index;
          _foilOverride = null;
        });
      },
      itemBuilder: (context, index) {
        final item = widget.candidates[index];
        final active = index == safeIndex;
        final itemFoil = active ? isFoil : _isFoilDefault(item);
        return AnimatedScale(
          scale: active ? 1.0 : 0.92,
          duration: const Duration(milliseconds: 180),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: active
                      ? (itemFoil
                            ? AuraColors.solarGold
                            : AuraColors.emeraldAura)
                      : AuraColors.silverMuted.withValues(alpha: 0.2),
                  width: active ? 2 : 1,
                ),
                boxShadow: active
                    ? [
                        BoxShadow(
                          color: (itemFoil
                                  ? AuraColors.solarGold
                                  : AuraColors.emeraldAura)
                              .withValues(alpha: 0.2),
                          blurRadius: 16,
                        ),
                      ]
                    : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AuraCardImage(
                  imageUrl: item.imageUrl,
                  fallbackImageUrl:
                      item.metadata['fallbackImageUrl']?.toString(),
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        );
      },
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AuraColors.emeraldAura.withValues(alpha: 0.65),
          width: 1.4,
        ),
      ),
      child: Column(
        mainAxisSize: widget.expandedMode ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.candidates.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_left),
                    onPressed: safeIndex > 0
                        ? () => _goToPage(safeIndex - 1)
                        : null,
                  ),
                  Text(
                    '${safeIndex + 1} / ${widget.candidates.length} · ${l10n.scannerVariantSelectorLabel(widget.candidates.length)}',
                    style: const TextStyle(
                      color: AuraColors.manaCyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.chevron_right),
                    onPressed: safeIndex < widget.candidates.length - 1
                        ? () => _goToPage(safeIndex + 1)
                        : null,
                  ),
                ],
              ),
            ),
          if (widget.expandedMode)
            Expanded(child: pageView)
          else
            SizedBox(height: 300, child: pageView),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _localizedCardTitle(context, card),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${card.metadata['expansion'] ?? ''} ${card.metadata['number'] != null ? '· #${card.metadata['number']}' : ''}'
                          .trim(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AuraColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      effectivePrice != null
                          ? formatUsd(effectivePrice)
                          : l10n.scannerPriceUnavailable,
                      style: TextStyle(
                        color: effectivePrice != null
                            ? AuraColors.solarGold
                            : AuraColors.silverMuted,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              _FinishToggleChip(
                isFoil: isFoil,
                normalLabel: l10n.scannerFinishNormal,
                foilLabel: l10n.scannerFinishFoil,
                onToggle: () => setState(() => _foilOverride = !isFoil),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onRescan,
                  child: Text(l10n.scanAnotherButton),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.onConfirm(card, isFoil),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.addItemButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FinishToggleChip extends StatelessWidget {
  const _FinishToggleChip({
    required this.isFoil,
    required this.normalLabel,
    required this.foilLabel,
    required this.onToggle,
  });

  final bool isFoil;
  final String normalLabel;
  final String foilLabel;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: isFoil
              ? const LinearGradient(
                  colors: [
                    AuraColors.manaCyan,
                    AuraColors.solarGold,
                    AuraColors.psychicMagenta,
                  ],
                )
              : null,
          color: isFoil ? null : AuraColors.obsidianVoid,
          borderRadius: BorderRadius.circular(999),
          border: isFoil
              ? null
              : Border.all(color: AuraColors.silverMuted.withValues(alpha: 0.4)),
        ),
        child: Text(
          isFoil ? foilLabel : normalLabel,
          style: TextStyle(
            color: isFoil ? AuraColors.obsidianVoid : AuraColors.pureWhite,
            fontWeight: FontWeight.w800,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
