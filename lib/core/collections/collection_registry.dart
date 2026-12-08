import 'package:flutter/material.dart';

enum CollectionFamily {
  cards('cards');

  const CollectionFamily(this.code);
  final String code;

  static CollectionFamily fromCode(String code) => CollectionFamily.cards;
}

enum CatalogProvider {
  scryfall('api_scryfall');

  const CatalogProvider(this.sourceType);
  final String sourceType;
}

class CollectionSpec {
  const CollectionSpec({
    required this.code,
    required this.family,
    required this.monogram,
    required this.icon,
    required this.accentColor,
    this.catalogProvider,
    this.requiresCustomName = false,
  });

  final String code;
  final CollectionFamily family;
  final String monogram;
  final IconData icon;
  final Color accentColor;
  final CatalogProvider? catalogProvider;
  final bool requiresCustomName;

  bool get supportsApiSearch => catalogProvider != null;
  bool get supportsCardScanner => catalogProvider != null;
  bool get allowsManualPhoto => true;
}

abstract final class CollectionRegistry {
  static const CollectionSpec magicSpec = CollectionSpec(
    code: 'magic',
    family: CollectionFamily.cards,
    monogram: 'M',
    icon: Icons.auto_fix_high,
    accentColor: Color(0xFFF3A55A),
    catalogProvider: CatalogProvider.scryfall,
  );

  static const List<CollectionSpec> cardCollections = [magicSpec];

  static const List<CollectionSpec> objectCollections = [];

  static List<CollectionSpec> get all => cardCollections;

  static List<CollectionSpec> forFamily(CollectionFamily family) =>
      cardCollections;

  static CollectionSpec byCode(String code) => magicSpec;
}
