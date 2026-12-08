import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/scan_history_provider.dart';

class ScanHistorySheet extends ConsumerWidget {
  const ScanHistorySheet({super.key, this.onPromoteCard});

  final Future<void> Function(CatalogResult card)? onPromoteCard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(scanHistoryProvider);
    final formatUsd = ref.watch(formatUsdProvider);
    final totalUsd = entries.fold<double>(
      0,
      (sum, e) => sum + (e.estimatedPrice ?? 0),
    );

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.history, color: AuraColors.manaCyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.scanHistoryTitle,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${entries.length} · ${formatUsd(totalUsd)}',
                    style: const TextStyle(
                      color: AuraColors.emeraldAura,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (entries.isNotEmpty)
                    IconButton(
                      tooltip: l10n.clearHistoryTooltip,
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            backgroundColor: AuraColors.smokedCharcoal,
                            content: Text(l10n.clearHistoryConfirm),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, false),
                                child: Text(l10n.cancelButton),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.pop(dialogContext, true),
                                child: Text(l10n.deleteButton),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          ref.read(scanHistoryProvider.notifier).clear();
                        }
                      },
                      icon: const Icon(Icons.delete_sweep_outlined),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: entries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          l10n.scanHistoryEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AuraColors.silverMuted),
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(12),
                      itemCount: entries.length,
                      itemBuilder: (context, index) {
                        final item = entries[index];
                        final displayText =
                            item.translatedText ?? item.oracleText;
                        return Card(
                          color: AuraColors.smokedCharcoal,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: item.imageUrl.isNotEmpty
                                          ? Image.network(
                                              item.imageUrl,
                                              width: 38,
                                              height: 52,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) =>
                                                  const SizedBox(
                                                    width: 38,
                                                    height: 52,
                                                    child: Icon(
                                                      Icons.style_outlined,
                                                    ),
                                                  ),
                                            )
                                          : const SizedBox(
                                              width: 38,
                                              height: 52,
                                              child: Icon(Icons.style_outlined),
                                            ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            TcgTextTranslator.displayCardName(
                                              name: item.name,
                                              langCode: Localizations.localeOf(
                                                context,
                                              ).languageCode,
                                            ),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          if (item.estimatedPrice != null)
                                            Text(
                                              formatUsd(item.estimatedPrice!),
                                              style: const TextStyle(
                                                color: AuraColors.emeraldAura,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (onPromoteCard != null)
                                      IconButton(
                                        tooltip: l10n.addToListTooltip,
                                        icon: const Icon(
                                          Icons.add_circle_outline,
                                          color: AuraColors.solarGold,
                                        ),
                                        onPressed: () async {
                                          await onPromoteCard!(
                                            item.toCatalogResult(),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                                if (displayText != null &&
                                    displayText.isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    displayText,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AuraColors.silverMuted,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (item.translatedText == null)
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton.icon(
                                        onPressed: () async {
                                          final target = Localizations.localeOf(
                                            context,
                                          ).languageCode;
                                          final expectedId = item.externalId;
                                          final translated = await ref
                                              .read(mlKitServiceProvider)
                                              .translateTextOffline(
                                                item.oracleText!,
                                                target,
                                              );
                                          if (!context.mounted) return;
                                          final current = ref.read(
                                            scanHistoryProvider,
                                          );
                                          if (index < current.length &&
                                              current[index].externalId ==
                                                  expectedId) {
                                            ref
                                                .read(
                                                  scanHistoryProvider.notifier,
                                                )
                                                .saveTranslation(
                                                  index,
                                                  translated,
                                                );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.translate,
                                          size: 15,
                                        ),
                                        label: Text(l10n.translateEffectButton),
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
