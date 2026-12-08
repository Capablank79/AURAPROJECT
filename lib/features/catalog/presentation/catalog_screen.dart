import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/collections/collection_registry.dart';
import '../../../core/models/binder_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../binder/providers/binder_providers.dart';
import '../data/catalog_repository.dart';
import 'card_scanner_screen.dart';
import 'widgets/card_search_tab.dart';
import 'widgets/catalog_mode_bar.dart';
import 'widgets/catalog_save_helper.dart';
import 'widgets/physical_item_tab.dart';

export 'widgets/physical_item_tab.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({
    required this.binderId,
    required this.positionIndex,
    super.key,
  });

  final String binderId;
  final int positionIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final binderAsync = ref.watch(binderProvider(binderId));

    return binderAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.addItemButton)),
        body: const SafeArea(child: Center(child: CircularProgressIndicator())),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.addItemButton)),
        body: SafeArea(
          child: Center(
            child: FilledButton.tonal(
              onPressed: () => ref.invalidate(binderProvider(binderId)),
              child: Text(l10n.retryButton),
            ),
          ),
        ),
      ),
      data: (binder) {
        if (binder == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.addItemButton)),
            body: SafeArea(child: Center(child: Text(l10n.unavailableBinder))),
          );
        }
        return _CatalogBody(
          key: ValueKey('${binder.id}-$positionIndex'),
          binder: binder,
          positionIndex: positionIndex,
        );
      },
    );
  }
}

class _CatalogBody extends ConsumerStatefulWidget {
  const _CatalogBody({
    required this.binder,
    required this.positionIndex,
    super.key,
  });

  final BinderModel binder;
  final int positionIndex;

  @override
  ConsumerState<_CatalogBody> createState() => _CatalogBodyState();
}

class _CatalogBodyState extends ConsumerState<_CatalogBody> {
  late final CollectionSpec _spec;
  late CatalogTab _activeTab;
  String? _scannedQuery;
  bool _launchingScanner = false;

  @override
  void initState() {
    super.initState();
    _spec = CollectionRegistry.byCode(widget.binder.collectionCode);
    _activeTab = _spec.supportsApiSearch ? CatalogTab.search : CatalogTab.photo;
  }

  void _selectTab(CatalogTab nextTab, AppLocalizations l10n) {
    final allowed = switch (nextTab) {
      CatalogTab.search => _spec.supportsApiSearch,
      CatalogTab.photo => _spec.allowsManualPhoto,
    };
    if (!allowed) {
      final label = CollectionL10n.binderCollectionLabel(l10n, widget.binder);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.noCatalogApiNotice(label))));
      return;
    }
    setState(() => _activeTab = nextTab);
  }

  Future<void> _launchDirectScanner(
    String collectionLabel,
    AppLocalizations l10n,
  ) async {
    if (!_spec.supportsCardScanner) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noCatalogApiNotice(collectionLabel))),
      );
      return;
    }
    if (_launchingScanner) return;
    _launchingScanner = true;
    try {
      final scanned = await Navigator.of(context).push<Object?>(
        MaterialPageRoute(
          builder: (_) => CardScannerScreen(
            collectionLabel: collectionLabel,
            provider: _spec.catalogProvider,
          ),
        ),
      );
      if (!mounted) return;
      if (scanned == CardScannerScreen.manualPhotoSentinel) {
        if (_spec.allowsManualPhoto) {
          setState(() => _activeTab = CatalogTab.photo);
        }
      } else if (scanned is CatalogResult) {
        await confirmAndAddCatalogCard(
          context: context,
          ref: ref,
          binder: widget.binder,
          positionIndex: widget.positionIndex,
          result: scanned,
          fromApiSearch: false,
        );
      } else if (scanned is String &&
          scanned.isNotEmpty &&
          _spec.supportsApiSearch) {
        setState(() {
          _scannedQuery = scanned;
          _activeTab = CatalogTab.search;
        });
      }
    } finally {
      _launchingScanner = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collectionLabel = CollectionL10n.binderCollectionLabel(
      l10n,
      widget.binder,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.addToShowcaseTitle(widget.binder.title),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: AuraBackdrop(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: LockedCollectionBanner(
                  spec: _spec,
                  collectionLabel: collectionLabel,
                  positionIndex: widget.positionIndex,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: CatalogModeBar(
                  activeTab: _activeTab,
                  supportsApiSearch: _spec.supportsApiSearch,
                  supportsCardScanner: _spec.supportsCardScanner,
                  allowsManualPhoto: _spec.allowsManualPhoto,
                  onSelectTab: (tab) => _selectTab(tab, l10n),
                  onTapScan: () =>
                      unawaited(_launchDirectScanner(collectionLabel, l10n)),
                ),
              ),
              if (!_spec.supportsApiSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
                  child: Text(
                    l10n.noCatalogApiNotice(collectionLabel),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AuraColors.mutedText,
                    ),
                  ),
                ),
              Expanded(
                child: switch (_activeTab) {
                  CatalogTab.search => CardSearchTab(
                    binder: widget.binder,
                    spec: _spec,
                    positionIndex: widget.positionIndex,
                    initialQuery: _scannedQuery,
                  ),
                  CatalogTab.photo => PhysicalItemTab(
                    binder: widget.binder,
                    positionIndex: widget.positionIndex,
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
