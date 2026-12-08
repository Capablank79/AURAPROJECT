import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../binder/providers/binder_providers.dart';
import '../../data/catalog_repository.dart';
import 'confirm_card_dialog.dart';

Future<bool> saveCardPreviewToBinder({
  required BuildContext context,
  required WidgetRef ref,
  required CatalogResult result,
  required ConfirmCardSelection selection,
  required bool fromApiSearch,
}) async {
  if (ref.read(authStateProvider) == null) {
    await context.push('/auth');
    return false;
  }
  final binders = await ref.read(bindersProvider.future);
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context);
  if (binders.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.unavailableBinder)));
    return false;
  }
  final chosen = binders.length == 1
      ? binders.first
      : await showModalBottomSheet<BinderModel>(
          context: context,
          backgroundColor: AuraColors.smokedCharcoal,
          builder: (sheetCtx) => SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.addToShowcaseButton,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                for (final b in binders)
                  ListTile(
                    title: Text(b.title),
                    onTap: () => Navigator.of(sheetCtx).pop(b),
                  ),
              ],
            ),
          ),
        );
  if (chosen == null || !context.mounted) return false;

  final profile = await ref.read(activeProfileProvider.future);
  final item = result
      .toItem(
        binderId: chosen.id,
        userId: profile.id,
        positionIndex: 0,
        condition: selection.condition,
        isFoil: selection.isFoil,
      )
      .copyWith(estimatedPrice: selection.estimatedPrice, notes: selection.notes)
      .withVaultMetadata(
        verificationOrigin: fromApiSearch
            ? ItemVerificationOrigin.apiUnverified
            : ItemVerificationOrigin.scanned,
        tradeStatus: selection.tradeStatus,
        purchaseCost: selection.purchaseCost,
      );
  await ref
      .read(binderRepositoryProvider)
      .insertItemsBatch(binderId: chosen.id, items: [item]);
  ref.invalidate(binderItemsProvider(chosen.id));
  if (!context.mounted) return true;
  final displayTitle = TcgTextTranslator.displayCardName(
    name: result.name,
    metadata: result.metadata,
    langCode: Localizations.localeOf(context).languageCode,
  );
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(l10n.sentToShowcaseMessage(displayTitle, chosen.title)),
    ),
  );
  return true;
}
