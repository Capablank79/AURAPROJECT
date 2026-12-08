import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/data/catalog_repository.dart';
import '../../../catalog/presentation/widgets/confirm_card_dialog.dart';
import '../../providers/binder_providers.dart';

class OnlineSearchResultsList extends ConsumerWidget {
  const OnlineSearchResultsList({
    super.key,
    required this.loading,
    required this.results,
    required this.binders,
    required this.query,
  });

  final bool loading;
  final List<CatalogResult> results;
  final List<BinderModel> binders;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formatUsd = ref.watch(formatUsdProvider);
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (query.length < 2) {
      return Center(
        child: Text(
          l10n.searchMyShowcasesHint,
          style: const TextStyle(color: AuraColors.mutedText),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.noStoredItemsFound,
          style: const TextStyle(color: AuraColors.mutedText),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.separated(
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final card = results[index];
        return Card(
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 40,
                height: 54,
                child: card.imageUrl.isEmpty
                    ? AuraCardCrestPlaceholder(name: card.name, compact: true)
                    : Image.network(
                        card.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => AuraCardCrestPlaceholder(
                          name: card.name,
                          compact: true,
                        ),
                      ),
              ),
            ),
            title: Text(
              TcgTextTranslator.displayCardName(
                name: card.name,
                metadata: card.metadata,
                langCode: Localizations.localeOf(context).languageCode,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              [
                if ((card.metadata['expansion'] ?? card.metadata['set_name']) !=
                    null)
                  (card.metadata['expansion'] ?? card.metadata['set_name'])
                      .toString(),
                if (card.estimatedPrice != null)
                  formatUsd(card.estimatedPrice!),
              ].join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: l10n.addItemButton,
              icon: const Icon(
                Icons.add_circle_outline,
                color: AuraColors.champagneGold,
              ),
              onPressed: binders.isEmpty
                  ? null
                  : () => _addResultToBinder(context, ref, l10n, card),
            ),
          ),
        );
      },
    );
  }

  Future<void> _addResultToBinder(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    CatalogResult card,
  ) async {
    final matching = binders
        .where((b) => b.collectionCode == card.collectionCode)
        .toList();
    if (matching.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.chooseFirstCollectionButton)),
      );
      return;
    }
    final target = matching.first;
    try {
      final items = await ref.read(binderItemsProvider(target.id).future);
      final occupied = items.map((e) => e.positionIndex).toSet();
      var nextPos = 0;
      while (occupied.contains(nextPos) && nextPos < target.maxSlots) {
        nextPos++;
      }
      if (!context.mounted) {
        return;
      }
      if (nextPos >= target.maxSlots) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.binderFullButton)),
        );
        return;
      }
      final selection = await showConfirmCardDialog(context, result: card);
      if (selection == null || !context.mounted) {
        return;
      }
      final profile = await ref.read(activeProfileProvider.future);
      final item = card
          .toItem(
            binderId: target.id,
            userId: profile.id,
            positionIndex: nextPos,
            condition: selection.condition,
            isFoil: selection.isFoil,
          )
          .withVaultMetadata(
            verificationOrigin: ItemVerificationOrigin.apiUnverified,
            tradeStatus: selection.tradeStatus,
            purchaseCost: selection.purchaseCost,
          )
          .copyWith(
            estimatedPrice: selection.estimatedPrice,
            notes: selection.notes,
          );
      await ref.read(binderRepositoryProvider).addItem(item);
      ref.invalidate(binderItemsProvider(target.id));
      ref.invalidate(portfolioValuationProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saved)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.genericError)),
        );
      }
    }
  }
}
