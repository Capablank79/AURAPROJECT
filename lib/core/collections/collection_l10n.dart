import '../../l10n/generated/app_localizations.dart';
import '../models/binder_model.dart';
import 'collection_registry.dart';

abstract final class CollectionL10n {
  static String familyTitle(AppLocalizations l10n, CollectionFamily family) {
    return l10n.familyCardsTitle;
  }

  static String familySubtitle(AppLocalizations l10n, CollectionFamily family) {
    return l10n.familyCardsSubtitle;
  }

  static String collectionName(
    AppLocalizations l10n,
    String code, {
    String? customName,
  }) {
    final trimmed = customName?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    return l10n.gameMagic;
  }

  static String binderCollectionLabel(
    AppLocalizations l10n,
    BinderModel binder,
  ) {
    return collectionName(
      l10n,
      binder.collectionCode,
      customName: binder.customCollectionName,
    );
  }

  static String suggestedBinderTitle(
    AppLocalizations l10n,
    CollectionSpec? spec, {
    String? customName,
  }) {
    if (spec == null) {
      return l10n.firstBinderNameHint;
    }
    return l10n.magicBinderSuggestion;
  }
}
