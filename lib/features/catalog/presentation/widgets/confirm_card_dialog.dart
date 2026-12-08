import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../data/catalog_repository.dart';
import '../card_preview_screen.dart';

class ConfirmCardSelection {
  const ConfirmCardSelection({
    required this.condition,
    required this.isFoil,
    this.estimatedPrice,
    this.purchaseCost,
    this.tradeStatus = ItemTradeStatus.none,
    this.notes,
  });

  final String condition;
  final bool isFoil;
  final double? estimatedPrice;
  final double? purchaseCost;
  final String tradeStatus;
  final String? notes;
}

Future<ConfirmCardSelection?> showConfirmCardDialog(
  BuildContext context, {
  required CatalogResult result,
  bool fromApiSearch = false,
}) {
  return Navigator.of(context).push<ConfirmCardSelection>(
    MaterialPageRoute(
      builder: (_) => CardPreviewScreen(
        result: result,
        fromApiSearch: fromApiSearch,
        pickBinderOnSave: false,
      ),
    ),
  );
}
