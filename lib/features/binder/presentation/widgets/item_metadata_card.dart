import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/providers/catalog_providers.dart';

class ItemMetadataCard extends ConsumerStatefulWidget {
  const ItemMetadataCard({
    required this.metadata,
    this.estimatedPrice,
    super.key,
  });

  final Map<String, dynamic> metadata;
  final double? estimatedPrice;

  @override
  ConsumerState<ItemMetadataCard> createState() => _ItemMetadataCardState();
}

class _ItemMetadataCardState extends ConsumerState<ItemMetadataCard> {
  String? _translatedRules;
  String? _translatedLang;
  String? _lastRulesKey;
  bool _showTranslated = false;
  bool _translating = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLocalizedRules();
  }

  @override
  void didUpdateWidget(covariant ItemMetadataCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.metadata != widget.metadata) {
      _syncLocalizedRules();
    }
  }

  void _syncLocalizedRules() {
    final langCode = Localizations.localeOf(context).languageCode;
    final rulesText = _readValue(['oracleText', 'oracle_text']);
    final printedText = _readValue(['printedText', 'printed_text']);
    final cardLang = _readValue(['lang']);
    final key = '$langCode|${rulesText ?? ''}|${printedText ?? ''}';
    if (key == _lastRulesKey) return;
    _lastRulesKey = key;

    _translatedRules = null;
    _translatedLang = null;
    _showTranslated = false;

    if (langCode == 'en') return;

    if (printedText != null &&
        (cardLang == langCode || printedText != rulesText)) {
      _translatedRules = printedText;
      _translatedLang = langCode;
      _showTranslated = true;
      return;
    }

    if (rulesText != null) {
      Future.microtask(() {
        if (mounted && _lastRulesKey == key) {
          _autoTranslate(rulesText, langCode, key);
        }
      });
    }
  }

  Future<void> _autoTranslate(String text, String langCode, String key) async {
    final quickFallback = TcgTextTranslator.fallbackTranslate(text, langCode);
    if (quickFallback != null && quickFallback.trim() != text.trim()) {
      if (!mounted || _lastRulesKey != key) return;
      setState(() {
        _translatedRules = quickFallback;
        _translatedLang = langCode;
        _showTranslated = true;
      });
    }
    try {
      final translated = await ref
          .read(mlKitServiceProvider)
          .translateTextOffline(text, langCode);
      if (!mounted || _lastRulesKey != key) return;
      if (translated.trim().isNotEmpty &&
          translated.trim() != text.trim() &&
          translated.trim() != _translatedRules?.trim()) {
        setState(() {
          _translatedRules = translated;
          _translatedLang = langCode;
          _showTranslated = true;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final langCode = Localizations.localeOf(context).languageCode;
    final expansion = _readValue(['expansion', 'set_name']);
    final rawCardType = _readValue(['type', 'card_type']);
    final cardType = rawCardType == null
        ? null
        : TcgTextTranslator.translateCardType(
            rawCardType,
            langCode,
            printedType: _readValue(['printedType', 'printed_type_line']),
          );
    final rawRarity = _readValue(['rarity']);
    final rarity = rawRarity == null
        ? null
        : TcgTextTranslator.translateRarity(rawRarity, langCode);
    final number = _readValue(['number', 'collector_number']);
    final manaCost = _readValue(['manaCost', 'mana_cost']);
    final power = _readValue(['power']);
    final toughness = _readValue(['toughness']);
    final loyalty = _readValue(['loyalty']);
    final artist = _readValue(['artist']);
    final flavorText = _readValue(['flavorText', 'flavor_text']);
    final rulesText = _readValue(['oracleText', 'oracle_text']);
    final stats = (power != null && toughness != null)
        ? '$power / $toughness'
        : null;
    final slabGrader = _readValue(['slab_grader']);
    final slabScore = _readValue(['slab_score']) ?? '10';
    final slabCert = _readValue(['slab_cert']);
    final centering = _readValue(['centering_ratio']);
    final estGrade = _readValue(['estimated_grade']);
    final purchaseCost = (widget.metadata['purchase_cost'] as num?)?.toDouble();
    final formatUsd = ref.watch(formatUsdProvider);

    final slabSummary = slabGrader == null
        ? null
        : '$slabGrader $slabScore${slabCert != null ? ' · #$slabCert' : ''}';
    final roiDelta = (widget.estimatedPrice != null && purchaseCost != null)
        ? widget.estimatedPrice! - purchaseCost
        : null;

    final rows = <(String, String)>[
      if (widget.estimatedPrice != null)
        (l10n.estimatedPriceLabel, formatUsd(widget.estimatedPrice!)),
      if (purchaseCost != null)
        (l10n.purchaseCostLabel, formatUsd(purchaseCost)),
      if (roiDelta != null)
        (
          l10n.roiLabel,
          '${roiDelta >= 0 ? '+' : '-'}${formatUsd(roiDelta.abs())}',
        ),
      if (slabSummary != null) (l10n.slabGraderLabel, slabSummary),
      if (centering != null)
        (
          l10n
              .scannerCenteringLabel(centering, estGrade ?? 'PSA 10')
              .split('·')
              .first
              .trim(),
          estGrade != null ? '$centering ($estGrade)' : centering,
        ),
      if (manaCost != null) (l10n.manaCostLabel, manaCost),
      if (expansion != null) (l10n.expansionLabel, expansion),
      if (cardType != null) (l10n.cardTypeLabel, cardType),
      if (stats != null) (l10n.statsLabel, stats),
      if (loyalty != null) (l10n.loyaltyLabel, loyalty),
      if (rarity != null) (l10n.rarityLabel, rarity),
      if (number != null) (l10n.cardNumberLabel, number),
      if (artist != null) (l10n.artistLabel, artist),
    ];

    if (rows.isEmpty && rulesText == null && flavorText == null) {
      return const SizedBox.shrink();
    }

    final displayedRules = _showTranslated && _translatedRules != null
        ? _translatedRules!
        : rulesText;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.technicalSheetTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AuraColors.champagneGold,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (rows.isNotEmpty) const SizedBox(height: 12),
            for (final (label, value) in rows) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 118,
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: AuraColors.silverMuted,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
            ],
            if (displayedRules != null) ...[
              const Divider(height: 20),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      l10n.rulesTextLabel,
                      style: const TextStyle(
                        color: AuraColors.silverMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                    onPressed: _translating
                        ? null
                        : () => _toggleTranslate(rulesText!),
                    icon: _translating
                        ? const SizedBox.square(
                            dimension: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.translate, size: 16),
                    label: Text(
                      _showTranslated
                          ? l10n.showOriginalTextButton
                          : l10n.translateOfflineButton,
                    ),
                  ),
                ],
              ),
              ),
              const SizedBox(height: 6),
              Text(displayedRules, style: const TextStyle(height: 1.45)),
            ],
            if (flavorText != null) ...[
              const SizedBox(height: 12),
              Text(
                l10n.flavorTextLabel,
                style: const TextStyle(
                  color: AuraColors.silverMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                flavorText,
                style: const TextStyle(
                  height: 1.4,
                  fontStyle: FontStyle.italic,
                  color: AuraColors.silverMuted,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _toggleTranslate(String originalText) async {
    final langCode = Localizations.localeOf(context).languageCode;
    if (_showTranslated && _translatedLang == langCode) {
      setState(() => _showTranslated = false);
      return;
    }
    if (_translatedRules != null && _translatedLang == langCode) {
      setState(() => _showTranslated = true);
      return;
    }
    setState(() => _translating = true);
    try {
      final translated = await ref
          .read(mlKitServiceProvider)
          .translateTextOffline(originalText, langCode);
      if (!mounted) {
        return;
      }
      if (translated.trim() == originalText.trim() && langCode != 'en') {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).genericError),
              duration: const Duration(seconds: 3),
            ),
          );
        return;
      }
      setState(() {
        _translatedRules = translated;
        _translatedLang = langCode;
        _showTranslated = true;
      });
    } finally {
      if (mounted) {
        setState(() => _translating = false);
      }
    }
  }

  String? _readValue(List<String> keys) {
    for (final key in keys) {
      final raw = widget.metadata[key]?.toString().trim();
      if (raw != null && raw.isNotEmpty && raw != 'null') {
        return raw;
      }
    }
    return null;
  }
}
