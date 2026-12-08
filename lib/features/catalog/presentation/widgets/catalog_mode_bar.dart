import 'package:flutter/material.dart';

import '../../../../core/collections/collection_registry.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Selectable inner tabs for adding a card; scanning triggers the camera directly.
enum CatalogTab { search, photo }

class LockedCollectionBanner extends StatelessWidget {
  const LockedCollectionBanner({
    required this.spec,
    required this.collectionLabel,
    required this.positionIndex,
    super.key,
  });

  final CollectionSpec spec;
  final String collectionLabel;
  final int positionIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: spec.accentColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              spec.monogram,
              style: TextStyle(
                color: spec.accentColor,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              collectionLabel,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AuraColors.manaCyan.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AuraColors.manaCyan.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              l10n.targetPocketBadge(positionIndex + 1),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AuraColors.manaCyan,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.lock_outline, size: 15, color: AuraColors.mutedText),
        ],
      ),
    );
  }
}

class CatalogModeBar extends StatelessWidget {
  const CatalogModeBar({
    required this.activeTab,
    required this.supportsApiSearch,
    required this.supportsCardScanner,
    required this.allowsManualPhoto,
    required this.onSelectTab,
    required this.onTapScan,
    super.key,
  });

  final CatalogTab activeTab;
  final bool supportsApiSearch;
  final bool supportsCardScanner;
  final bool allowsManualPhoto;
  final ValueChanged<CatalogTab> onSelectTab;
  final VoidCallback onTapScan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: _ModeTile(
            icon: Icons.search,
            label: l10n.modeSearchLabel,
            selected: activeTab == CatalogTab.search,
            enabled: supportsApiSearch,
            onTap: () => onSelectTab(CatalogTab.search),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModeTile(
            icon: Icons.document_scanner_outlined,
            label: l10n.modeScanLabel,
            selected: false,
            enabled: supportsCardScanner,
            onTap: onTapScan,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ModeTile(
            icon: Icons.camera_alt_outlined,
            label: l10n.modePhotoLabel,
            selected: activeTab == CatalogTab.photo,
            enabled: allowsManualPhoto,
            onTap: () => onSelectTab(CatalogTab.photo),
          ),
        ),
      ],
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.38,
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        label: label,
        child: Material(
          color: selected
              ? AuraColors.champagneGold.withValues(alpha: 0.14)
              : AuraColors.smokedCharcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected
                  ? AuraColors.champagneGold
                  : AuraColors.champagneGold.withValues(alpha: 0.16),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected
                        ? AuraColors.champagneGold
                        : AuraColors.creamText,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AuraColors.champagneGold
                          : AuraColors.creamText,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
