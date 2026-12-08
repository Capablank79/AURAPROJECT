import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import 'holo_foil_card_widget.dart';

class ItemDetailHero extends StatelessWidget {
  const ItemDetailHero({
    required this.item,
    required this.isFoil,
    required this.publicView,
    required this.onVerifyWithScanner,
    super.key,
  });

  final ItemModel item;
  final bool isFoil;
  final bool publicView;
  final VoidCallback onVerifyWithScanner;

  Color _haloColor() {
    if (!item.isPhysicallyVerified) return AuraColors.psychicMagenta;
    if (isFoil) return AuraColors.solarGold;
    if (item.tradeStatus == ItemTradeStatus.forTrade) return AuraColors.manaCyan;
    if (item.tradeStatus == ItemTradeStatus.forSale) return AuraColors.solarGold;
    return AuraColors.champagneGold;
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final halo = _haloColor();
    final displayName = TcgTextTranslator.displayCardName(
      name: item.name,
      metadata: item.metadata,
      langCode: lang,
    );
    final expansion =
        (item.metadata['expansion'] ?? item.metadata['set_name'])?.toString();
    final number =
        (item.metadata['number'] ?? item.metadata['collector_number'])
            ?.toString();
    final subtitleParts = [
      if (expansion != null && expansion.isNotEmpty) expansion,
      if (number != null && number.isNotEmpty) '#$number',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.85,
              colors: [
                halo.withValues(alpha: isFoil ? 0.24 : 0.14),
                AuraColors.smokedCharcoal.withValues(alpha: 0.45),
                AuraColors.obsidianVoid.withValues(alpha: 0.2),
              ],
            ),
            border: Border.all(color: halo.withValues(alpha: 0.28)),
          ),
          child: HolographicItemCard(item: item, isFoil: isFoil),
        ),
        const SizedBox(height: 12),
        Text(
          displayName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (subtitleParts.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitleParts.join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AuraColors.silverMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 10),
        _AuthenticityStatusBanner(
          item: item,
          publicView: publicView,
          onVerifyWithScanner: onVerifyWithScanner,
        ),
      ],
    );
  }
}

class _AuthenticityStatusBanner extends StatelessWidget {
  const _AuthenticityStatusBanner({
    required this.item,
    required this.publicView,
    required this.onVerifyWithScanner,
  });

  final ItemModel item;
  final bool publicView;
  final VoidCallback onVerifyWithScanner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (item.isPhysicallyVerified) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AuraColors.emeraldAura.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AuraColors.emeraldAura.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              size: 18,
              color: AuraColors.emeraldAura,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.physicalVerifiedBanner,
                style: const TextStyle(
                  color: AuraColors.emeraldAura,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuraColors.psychicMagenta.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.psychicMagenta.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 18,
                color: AuraColors.psychicMagenta,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.apiUnverifiedBannerTitle,
                  style: const TextStyle(
                    color: AuraColors.psychicMagenta,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.apiUnverifiedBannerBody,
            style: const TextStyle(
              color: AuraColors.creamText,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          if (!publicView) ...[
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: onVerifyWithScanner,
              icon: const Icon(Icons.document_scanner_outlined, size: 18),
              label: Text(l10n.verifyWithScannerButton),
            ),
          ],
        ],
      ),
    );
  }
}
