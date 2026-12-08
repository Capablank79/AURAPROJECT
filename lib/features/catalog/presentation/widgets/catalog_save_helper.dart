import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/data/repositories/binder_repository.dart';
import '../../../binder/providers/binder_providers.dart';
import '../../data/catalog_repository.dart';
import 'confirm_card_dialog.dart';

/// Prompts for card condition/finish/vault metadata, saves the card into [binder]
/// at [positionIndex], handles repository errors, and closes the add flow.
Future<bool> confirmAndAddCatalogCard({
  required BuildContext context,
  required WidgetRef ref,
  required BinderModel binder,
  required int positionIndex,
  required CatalogResult result,
  required bool fromApiSearch,
  VoidCallback? onSavingStart,
}) async {
  final selection = await showConfirmCardDialog(
    context,
    result: result,
    fromApiSearch: fromApiSearch,
  );
  if (selection == null || !context.mounted) {
    return false;
  }

  onSavingStart?.call();
  final l10n = AppLocalizations.of(context);
  try {
    final profile = await ref.read(activeProfileProvider.future);
    final item = result
        .toItem(
          binderId: binder.id,
          userId: profile.id,
          positionIndex: positionIndex,
          condition: selection.condition,
          isFoil: selection.isFoil,
        )
        .copyWith(
          estimatedPrice: selection.estimatedPrice,
          notes: selection.notes,
        )
        .withVaultMetadata(
          verificationOrigin: fromApiSearch
              ? ItemVerificationOrigin.apiUnverified
              : ItemVerificationOrigin.scanned,
          tradeStatus: selection.tradeStatus,
          purchaseCost: selection.purchaseCost,
        );
    await ref.read(binderRepositoryProvider).addItem(item);
    ref.invalidate(binderItemsProvider(binder.id));
    if (context.mounted) {
      await Navigator.of(context).maybePop(true);
    }
    return true;
  } on CollectionMismatchException catch (error) {
    if (context.mounted) {
      final expectedLabel = CollectionL10n.collectionName(
        l10n,
        error.expectedCollectionCode,
        customName: binder.customCollectionName,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.collectionMismatchError(expectedLabel))),
      );
    }
  } on ItemPositionException {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pocketOccupiedError)));
    }
  } on BinderCapacityException {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.binderFullButton)));
    }
  } on BinderRepositoryException {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
    }
  }
  return false;
}
