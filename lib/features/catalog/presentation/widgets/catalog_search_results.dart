import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_card_image.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';

/// Displays Scryfall search errors, empty notices, or large vertically
/// scrollable card tiles so users can distinguish art and editions clearly.
class CatalogSearchResults extends ConsumerWidget {
  const CatalogSearchResults({
    required this.results,
    required this.error,
    required this.queryEmpty,
    required this.collectionLabel,
    required this.addingExternalId,
    required this.onRetry,
    required this.onSelectResult,
    super.key,
  });

  final List<CatalogResult> results;
  final CatalogErrorType? error;
  final bool queryEmpty;
  final String collectionLabel;
  final String? addingExternalId;
  final VoidCallback onRetry;
  final ValueChanged<CatalogResult> onSelectResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (error != null) {
      final message = switch (error!) {
        CatalogErrorType.offline => l10n.catalogOffline,
        CatalogErrorType.rateLimited => l10n.catalogRateLimited,
        CatalogErrorType.unavailable => l10n.catalogUnavailable,
      };
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(message, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(l10n.retryButton),
            ),
          ],
        ),
      );
    }
    if (results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            queryEmpty
                ? l10n.onlyCollectionResultsNotice(collectionLabel)
                : l10n.noResults,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AuraColors.mutedText),
          ),
        ),
      );
    }

    final formatUsd = ref.watch(formatUsdProvider);
    final langCode = Localizations.localeOf(context).languageCode;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        final isAdding = addingExternalId == result.externalId;
        final setCode = result.metadata['setCode']?.toString().toUpperCase();
        final number = result.metadata['number']?.toString();
        final expansion =
            result.metadata['expansion']?.toString() ?? collectionLabel;
        final editionLine = [
          expansion,
          if (setCode != null && setCode.isNotEmpty)
            number != null && number.isNotEmpty ? '$setCode #$number' : setCode,
        ].join(' · ');

        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: addingExternalId != null
                ? null
                : () => onSelectResult(result),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: AuraCardImage(
                        imageUrl: result.imageUrl,
                        fallbackImageUrl:
                            result.metadata['fallbackImageUrl']?.toString(),
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    TcgTextTranslator.displayCardName(
                      name: result.name,
                      metadata: result.metadata,
                      langCode: langCode,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    editionLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AuraColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          result.estimatedPrice != null
                              ? formatUsd(result.estimatedPrice!)
                              : l10n.apiUnverifiedBadge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: result.estimatedPrice != null
                                ? AuraColors.solarGold
                                : AuraColors.psychicMagenta,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: l10n.addItemButton,
                        onPressed: addingExternalId != null
                            ? null
                            : () => onSelectResult(result),
                        icon: isAdding
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(
                                Icons.add_circle_outline,
                                size: 22,
                                color: AuraColors.champagneGold,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
