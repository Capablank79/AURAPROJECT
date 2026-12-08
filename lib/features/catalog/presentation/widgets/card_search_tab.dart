import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/collections/collection_registry.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';
import '../../data/debounced_search.dart';
import '../../providers/catalog_providers.dart';
import '../card_scanner_screen.dart';
import 'burst_scan_card.dart';
import 'catalog_save_helper.dart';
import 'catalog_search_results.dart';

class CardSearchTab extends ConsumerStatefulWidget {
  const CardSearchTab({
    required this.binder,
    required this.spec,
    required this.positionIndex,
    this.initialQuery,
    super.key,
  });

  final BinderModel binder;
  final CollectionSpec spec;
  final int positionIndex;
  final String? initialQuery;

  @override
  ConsumerState<CardSearchTab> createState() => _CardSearchTabState();
}

class _CardSearchTabState extends ConsumerState<CardSearchTab> {
  late final TextEditingController _queryController;
  final _search = DebouncedSearch<List<CatalogResult>>();
  List<CatalogResult> _results = const [];
  CatalogErrorType? _error;
  bool _loading = false;
  bool _galleryBusy = false;
  String? _addingExternalId;

  @override
  void initState() {
    super.initState();
    _queryController = TextEditingController(text: widget.initialQuery ?? '');
    if (_queryController.text.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _queueSearch());
    }
  }

  @override
  void didUpdateWidget(covariant CardSearchTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incoming = widget.initialQuery?.trim();
    if (incoming != null &&
        incoming.isNotEmpty &&
        incoming != _queryController.text.trim()) {
      _queryController.text = incoming;
      _queueSearch();
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    _search.dispose();
    super.dispose();
  }

  void _queueSearch() {
    final provider = widget.spec.catalogProvider;
    final query = _queryController.text.trim();
    _search.cancel();
    if (provider == null || query.isEmpty) {
      setState(() {
        _results = const [];
        _error = null;
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    final locale = Localizations.localeOf(context).languageCode;
    _search
        .run(
          () => ref
              .read(catalogRepositoryProvider)
              .search(provider: provider, query: query, languageCode: locale),
        )
        .then((results) {
          if (results != null && mounted) {
            setState(() {
              _results = results;
              _error = null;
              _loading = false;
            });
          }
        })
        .onError<CatalogRepositoryException>((error, _) {
          if (mounted) {
            setState(() {
              _error = error.type;
              _loading = false;
            });
          }
        });
  }

  Future<void> _scanFromGallery() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _galleryBusy = true);
    try {
      final image = await ref
          .read(imagePickerProvider)
          .pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (image == null || !mounted) return;
      final title = await ref
          .read(mlKitServiceProvider)
          .extractSuggestedTitle(image.path);
      if (!mounted) return;
      if (title != null && title.isNotEmpty) {
        _queryController.text = title;
        _queueSearch();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.ocrNoTextDetected)));
      }
    } on PlatformException {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.imagePermissionError)));
      }
    } finally {
      if (mounted) setState(() => _galleryBusy = false);
    }
  }

  Future<void> _openInlineScanner(String collectionLabel) async {
    final scanned = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => CardScannerScreen(
          collectionLabel: collectionLabel,
          provider: widget.spec.catalogProvider,
        ),
      ),
    );
    if (!mounted) return;
    if (scanned is CatalogResult) {
      await _saveCard(scanned, fromApiSearch: false);
    } else if (scanned is String && scanned.isNotEmpty) {
      _queryController.text = scanned;
      _queueSearch();
    }
  }

  Future<void> _saveCard(
    CatalogResult result, {
    required bool fromApiSearch,
  }) async {
    try {
      await confirmAndAddCatalogCard(
        context: context,
        ref: ref,
        binder: widget.binder,
        positionIndex: widget.positionIndex,
        result: result,
        fromApiSearch: fromApiSearch,
        onSavingStart: () {
          if (mounted) setState(() => _addingExternalId = result.externalId);
        },
      );
    } finally {
      if (mounted) setState(() => _addingExternalId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collectionLabel = CollectionL10n.binderCollectionLabel(
      l10n,
      widget.binder,
    );
    final showIdleHelpers =
        _queryController.text.trim().isEmpty && !_loading && _error == null;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AuraColors.psychicMagenta.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AuraColors.psychicMagenta.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.cloud_outlined,
                  size: 16,
                  color: AuraColors.psychicMagenta,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${l10n.apiPolicyBannerTitle}: ${l10n.apiPolicyBannerBody}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AuraColors.creamText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
          child: TextField(
            controller: _queryController,
            onChanged: (_) => _queueSearch(),
            decoration: InputDecoration(
              labelText: l10n.searchCardLabel,
              hintText: l10n.searchInCollectionHint(collectionLabel),
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _loading || _galleryBusy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: l10n.galleryScanHint,
                          icon: const Icon(Icons.photo_library_outlined),
                          onPressed: _scanFromGallery,
                        ),
                        IconButton(
                          tooltip: l10n.modeScanLabel,
                          icon: const Icon(Icons.document_scanner_outlined),
                          onPressed: () => _openInlineScanner(collectionLabel),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (showIdleHelpers)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: BurstScanCard(
              binderTitle: widget.binder.title,
              collectionLabel: collectionLabel,
              provider: widget.spec.catalogProvider,
            ),
          ),
        Expanded(
          child: CatalogSearchResults(
            results: _results,
            error: _error,
            queryEmpty: _queryController.text.isEmpty,
            collectionLabel: collectionLabel,
            addingExternalId: _addingExternalId,
            onRetry: _queueSearch,
            onSelectResult: (r) => _saveCard(r, fromApiSearch: true),
          ),
        ),
      ],
    );
  }
}
