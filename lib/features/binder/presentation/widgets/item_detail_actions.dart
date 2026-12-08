import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_registry.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/data/catalog_repository.dart';
import '../../../catalog/presentation/card_scanner_screen.dart';
import '../../../catalog/providers/deck_providers.dart';
import '../../providers/binder_providers.dart';

Future<void> verifyDetailItemWithScanner(
  BuildContext context,
  WidgetRef ref, {
  required String binderId,
  required ItemModel item,
  required String collectionLabel,
}) async {
  final spec = CollectionRegistry.byCode(item.collectionCode);
  final scanned = await Navigator.of(context).push<Object?>(
    MaterialPageRoute(
      builder: (_) => CardScannerScreen(
        collectionLabel: collectionLabel,
        provider: spec.catalogProvider,
      ),
    ),
  );
  if (!context.mounted || scanned == null) return;

  final expectedName = item.name.trim().toLowerCase();
  final matchesIdentity = switch (scanned) {
    CatalogResult r =>
      (item.externalId != null && r.externalId == item.externalId) ||
          r.name.trim().toLowerCase() == expectedName,
    String s =>
      s.trim().toLowerCase().contains(expectedName) ||
          expectedName.contains(s.trim().toLowerCase()),
    _ => false,
  };
  if (!matchesIdentity) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).noResults)),
    );
    return;
  }
  final upgraded = item.withVaultMetadata(
    verificationOrigin: ItemVerificationOrigin.scanned,
    tradeStatus: ItemTradeStatus.none,
  );
  await ref.read(binderRepositoryProvider).updateItem(upgraded);
  _invalidateItemGraph(ref, binderId, item.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).verifiedSuccessMessage),
      ),
    );
  }
}

Future<void> quickSaveItemFields(
  WidgetRef ref, {
  required String binderId,
  required ItemModel item,
  bool? isFoil,
  String? tradeStatus,
}) async {
  final nextFoil = isFoil ?? item.isFoil;
  double? nextPrice = item.estimatedPrice;
  if (isFoil != null) {
    final finishPrice = nextFoil
        ? (item.metadata['priceFoil'] as num?)?.toDouble()
        : (item.metadata['priceNormal'] as num?)?.toDouble();
    if (finishPrice != null) {
      nextPrice = finishPrice;
    }
  }
  var updated = item.copyWith(isFoil: nextFoil, estimatedPrice: nextPrice);
  if (tradeStatus != null && item.isPhysicallyVerified) {
    updated = updated.withVaultMetadata(tradeStatus: tradeStatus);
  }
  await ref.read(binderRepositoryProvider).updateItem(updated);
  _invalidateItemGraph(ref, binderId, item.id);
}

Future<bool> moveDetailItemToTrash(
  BuildContext context,
  WidgetRef ref, {
  required String binderId,
  required ItemModel item,
}) async {
  final l10n = AppLocalizations.of(context);
  final displayName = TcgTextTranslator.displayCardName(
    name: item.name,
    metadata: item.metadata,
    langCode: Localizations.localeOf(context).languageCode,
  );
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.moveToTrashButton),
      content: Text(l10n.moveToTrashConfirm(displayName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.cancelButton),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.moveToTrashButton),
        ),
      ],
    ),
  );
  if (confirmed != true) return false;
  await ref.read(binderRepositoryProvider).moveItemToTrash(item.id);
  ref.invalidate(binderItemsProvider(binderId));
  ref.invalidate(bindersProvider);
  ref.invalidate(trashedItemsProvider);
  ref.invalidate(portfolioValuationProvider);
  ref.invalidate(deckInventoryMatchProvider);
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.saved)));
  }
  return true;
}

Future<void> reportDetailItem(
  BuildContext context,
  WidgetRef ref, {
  required ItemModel item,
}) async {
  final l10n = AppLocalizations.of(context);
  final reason = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AuraColors.obsidianVoid,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(title: Text(l10n.reportReasonTitle)),
          for (final entry in [
            l10n.reasonInappropriate,
            l10n.reasonCopyright,
            l10n.reasonSpam,
            l10n.reasonOther,
          ])
            ListTile(
              title: Text(entry),
              onTap: () => Navigator.pop(ctx, entry),
            ),
        ],
      ),
    ),
  );
  if (reason == null || !context.mounted) return;
  final profile = ref.read(activeProfileProvider).valueOrNull;
  await ref.read(reportRepositoryProvider).createReport(
        itemId: item.id,
        reporterId: profile?.id ?? 'guest',
        reason: reason,
      );
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.reportSubmitted)));
  }
}

void _invalidateItemGraph(WidgetRef ref, String binderId, String itemId) {
  ref.invalidate(binderItemsProvider(binderId));
  ref.invalidate(itemProvider((binderId: binderId, itemId: itemId)));
  ref.invalidate(portfolioValuationProvider);
  ref.invalidate(deckInventoryMatchProvider);
}
