import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/collections/collection_registry.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/binder_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_bottom_bar.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../core/widgets/collection_category_selector.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/presentation/card_scanner_screen.dart';
import '../../catalog/presentation/widgets/confirm_card_dialog.dart';
import '../../catalog/presentation/widgets/scan_history_sheet.dart';
import '../../catalog/providers/catalog_providers.dart';
import '../../catalog/providers/deck_providers.dart';
import '../../catalog/providers/provisional_deck_provider.dart';
import '../../profile/presentation/profile_screen.dart';
import '../data/repositories/binder_repository.dart';
import '../providers/binder_providers.dart';

class BinderHomeScreen extends ConsumerStatefulWidget {
  const BinderHomeScreen({super.key});

  @override
  ConsumerState<BinderHomeScreen> createState() => _BinderHomeScreenState();
}

class _BinderHomeScreenState extends ConsumerState<BinderHomeScreen> {
  AuraNavTab _activeTab = AuraNavTab.showcases;

  @override
  Widget build(BuildContext context) {
    final binders = ref.watch(bindersProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: const [
            AuraSigilLogo(size: 28, showAura: false),
            SizedBox(width: 10),
            AuraWordmark(fontSize: 21),
          ],
        ),
        actions: [
          if (_activeTab == AuraNavTab.showcases)
            IconButton(
              tooltip: AppLocalizations.of(context).preGraderTitle,
              icon: const Icon(
                Icons.straighten,
                color: AuraColors.champagneGold,
              ),
              onPressed: () => context.push('/grader'),
            ),
        ],
      ),
      bottomNavigationBar: AuraBottomBar(
        activeTab: _activeTab,
        onSelected: (tab) => setState(() => _activeTab = tab),
      ),
      body: AuraBackdrop(
        child: SafeArea(
          child: switch (_activeTab) {
            AuraNavTab.showcases => binders.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) =>
                  _ErrorState(onRetry: () => ref.invalidate(bindersProvider)),
              data: (items) => items.isEmpty
                  ? _EmptyCollectionState(
                      onCreate: () => _showCreateBinder(context, ref),
                    )
                  : _ShowcasesListView(
                      binders: items,
                      onCreateBinder: () => _showCreateBinder(context, ref),
                      onShowProInfo: () =>
                          setState(() => _activeTab = AuraNavTab.settings),
                    ),
            ),
            AuraNavTab.scanner => _ScannerHubView(
              bindersAsync: binders,
              onOpenLiveCamera: () => _openQuickScan(context, ref),
            ),
            AuraNavTab.settings => const ProfileScreen(),
          },
        ),
      ),
    );
  }

  Future<void> _openQuickScan(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    var decks = ref.read(decksProvider).valueOrNull ?? const [];
    if (decks.isEmpty) {
      decks = await ref.read(decksProvider.future);
    }
    if (!context.mounted) {
      return;
    }
    if (decks.isEmpty) {
      await ref.read(decksProvider.notifier).createDeck(
            title: l10n.decksTitle,
            gameType: 'magic',
          );
      decks = ref.read(decksProvider).valueOrNull ?? const [];
    }
    if (decks.isEmpty || !context.mounted) {
      return;
    }

    final selectedId = ref.read(selectedDeckIdProvider);
    final targetDeck = decks.firstWhere(
      (d) => d.id == selectedId,
      orElse: () => decks.first,
    );
    ref.read(selectedDeckIdProvider.notifier).select(targetDeck.id);
    final spec = CollectionRegistry.byCode(targetDeck.gameType);
    final provider = spec.catalogProvider ?? CatalogProvider.scryfall;
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => CardScannerScreen(
          collectionLabel: targetDeck.title,
          provider: provider,
          initialAddedCount: targetDeck.totalCards,
          onCardAdded: (card) async {
            await ref.read(decksProvider.notifier).addCard(
                  deckId: targetDeck.id,
                  cardName: card.name,
                  estimatedUnitUsd: card.estimatedPrice ?? 4.5,
                  imageUrl: card.imageUrl,
                );
          },
        ),
      ),
    );
  }

  Future<void> _showCreateBinder(BuildContext context, WidgetRef ref) async {
    final binders = ref.read(bindersProvider).valueOrNull ?? const [];
    final profile = await ref.read(activeProfileProvider.future);
    if (!context.mounted) {
      return;
    }
    final canCreate =
        binders.isEmpty ||
        profile.isPro ||
        profile.isAdmin ||
        profile.extraBinderCredits > 0 ||
        profile.availableSlots >= AppConstants.sheetSlots;
    if (!canCreate) {
      await _showFreemiumLimit(context);
      return;
    }

    final repository = ref.read(binderRepositoryProvider);
    final outcome = await showModalBottomSheet<_CreateBinderOutcome>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AuraColors.obsidianVoid,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(
          color: AuraColors.champagneGold.withValues(alpha: 0.25),
        ),
      ),
      builder: (context) => _CreateBinderSheet(repository: repository),
    );
    if (!context.mounted) {
      return;
    }
    if (outcome == _CreateBinderOutcome.created) {
      ref.invalidate(bindersProvider);
      ref.invalidate(activeProfileProvider);
    } else if (outcome == _CreateBinderOutcome.limitReached) {
      await _showFreemiumLimit(context);
    }
  }

  Future<void> _showFreemiumLimit(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.workspace_premium, color: AuraColors.solarGold),
        title: Text(l10n.freeTierLimitTitle),
        content: Text(l10n.freeTierLimitMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.notNowButton),
          ),
          FilledButton.tonal(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() => _activeTab = AuraNavTab.settings);
            },
            child: Text(l10n.viewAuraProButton),
          ),
        ],
      ),
    );
  }
}

class _ShowcasesListView extends ConsumerWidget {
  const _ShowcasesListView({
    required this.binders,
    required this.onCreateBinder,
    required this.onShowProInfo,
  });

  final List<BinderModel> binders;
  final VoidCallback onCreateBinder;
  final VoidCallback onShowProInfo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final valuation = ref.watch(portfolioValuationProvider).valueOrNull;
    final formatUsd = ref.watch(formatUsdProvider);
    final provisional = ref.watch(provisionalDeckProvider);

    ItemModel? mvpItem;
    for (final b in binders) {
      final items = ref.watch(binderItemsProvider(b.id)).valueOrNull ?? const [];
      for (final it in items) {
        if (it.isPhysicallyVerified &&
            (it.estimatedPrice ?? 0) > (mvpItem?.estimatedPrice ?? 0)) {
          mvpItem = it;
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 92),
      children: [
        if (provisional.entries.isNotEmpty) ...[
          Card(
            color: AuraColors.smokedCharcoal,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: AuraColors.solarGold.withValues(alpha: 0.45),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton.icon(
                    onPressed: () async {
                      final matching = binders
                          .where(
                            (b) =>
                                b.collectionCode == provisional.gameType ||
                                b.collectionCode == 'other_card',
                          )
                          .toList();
                      if (matching.isEmpty) {
                        final expectedLabel = CollectionL10n.collectionName(
                          l10n,
                          binders.first.collectionCode,
                          customName: binders.first.customCollectionName,
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.collectionMismatchError(expectedLabel),
                            ),
                            action: SnackBarAction(
                              label: l10n.discardProvisionalDeckButton,
                              onPressed: () => ref
                                  .read(provisionalDeckProvider.notifier)
                                  .clear(),
                            ),
                          ),
                        );
                        return;
                      }
                      final added = await commitProvisionalScansToBinder(
                        ref,
                        binder: matching.first,
                      );
                      if (context.mounted && added > 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.saved)),
                        );
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: AuraColors.solarGold,
                      foregroundColor: AuraColors.obsidianVoid,
                      minimumSize: const Size.fromHeight(44),
                    ),
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(
                      l10n.importPendingScansButton(provisional.totalCards),
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () =>
                        ref.read(provisionalDeckProvider.notifier).clear(),
                    child: Text(l10n.discardProvisionalDeckButton),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (valuation != null) ...[
          _PortfolioTickerCard(
            totalValue: formatUsd(valuation.totalValue),
            totalItems: valuation.totalItems,
            slabsCount: valuation.slabsCount,
            mvpName: mvpItem?.name,
            mvpValue: mvpItem?.estimatedPrice != null
                ? formatUsd(mvpItem!.estimatedPrice!)
                : null,
          ),
          const SizedBox(height: 10),
        ],
        Text(
          l10n.yourCollection,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        for (final binder in binders) _BinderShowcase(binder: binder),
        const SizedBox(height: 6),
        FilledButton.icon(
          onPressed: onCreateBinder,
          style: FilledButton.styleFrom(
            backgroundColor: AuraColors.solarGold,
            foregroundColor: AuraColors.obsidianVoid,
          ),
          icon: const Icon(Icons.add),
          label: Text(l10n.addBinderButton),
        ),
        const SizedBox(height: 16),
        _AuraProTeaserCard(onTap: onShowProInfo),
      ],
    );
  }
}

class _PortfolioTickerCard extends StatelessWidget {
  const _PortfolioTickerCard({
    required this.totalValue,
    required this.totalItems,
    required this.slabsCount,
    this.mvpName,
    this.mvpValue,
  });

  final String totalValue;
  final int totalItems;
  final int slabsCount;
  final String? mvpName;
  final String? mvpValue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1D172B), AuraColors.smokedCharcoal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.trending_up,
            color: AuraColors.emeraldAura,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      totalValue,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AuraColors.champagneGold,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '· $totalItems ${l10n.totalPiecesLabel}${slabsCount > 0 ? ' · $slabsCount ${l10n.slabsCountLabel}' : ''}',
                      style: const TextStyle(
                        color: AuraColors.silverMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (mvpName != null)
                  Text(
                    '${l10n.mvpPieceLabel(mvpName!)}${mvpValue != null ? ' ($mvpValue)' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AuraColors.creamText,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuraProTeaserCard extends StatelessWidget {
  const _AuraProTeaserCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: AuraColors.smokedCharcoal.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: AuraColors.solarGold.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(
                Icons.workspace_premium,
                color: AuraColors.solarGold,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.auraProBannerTitle,
                      style: const TextStyle(
                        color: AuraColors.champagneGold,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.auraProBannerSubtitle,
                      style: const TextStyle(
                        color: AuraColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AuraColors.champagneGold),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CreateBinderOutcome { created, limitReached }

class _CreateBinderSheet extends StatefulWidget {
  const _CreateBinderSheet({required this.repository});

  final BinderRepository repository;

  @override
  State<_CreateBinderSheet> createState() => _CreateBinderSheetState();
}

class _CreateBinderSheetState extends State<_CreateBinderSheet> {
  final _titleController = TextEditingController();
  final _customNameController = TextEditingController();
  CollectionFamily? _selectedFamily;
  String? _selectedCode;
  bool _isPublic = false;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _customNameController.dispose();
    super.dispose();
  }

  CollectionSpec? get _selectedSpec =>
      _selectedCode == null ? null : CollectionRegistry.byCode(_selectedCode!);

  bool get _canSubmit {
    final spec = _selectedSpec;
    if (spec == null || _submitting || _titleController.text.trim().isEmpty) {
      return false;
    }
    if (spec.requiresCustomName && _customNameController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spec = _selectedSpec;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.createBinderTitle,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AuraColors.champagneGold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),
                CollectionFamilySelector(
                  selectedFamily: _selectedFamily,
                  onSelected: _submitting
                      ? (_) {}
                      : (family) {
                          setState(() {
                            if (_selectedFamily != family) {
                              _selectedCode = null;
                              _customNameController.clear();
                            }
                            _selectedFamily = family;
                            _errorMessage = null;
                          });
                        },
                ),
                if (_selectedFamily != null) ...[
                  const SizedBox(height: 18),
                  CollectionSpecSelector(
                    family: _selectedFamily!,
                    selectedCode: _selectedCode,
                    customNameController: _customNameController,
                    onCustomNameChanged: (_) => setState(() {}),
                    onSelected: (chosen) {
                      if (!_submitting) {
                        setState(() {
                          _selectedCode = chosen.code;
                          _errorMessage = null;
                        });
                      }
                    },
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _titleController,
                  enabled: !_submitting,
                  onChanged: (_) => setState(() {}),
                  maxLength: 60,
                  decoration: InputDecoration(
                    labelText: l10n.binderTitleLabel,
                    hintText: CollectionL10n.suggestedBinderTitle(
                      l10n,
                      spec,
                      customName: _customNameController.text,
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isPublic,
                  onChanged: _submitting
                      ? null
                      : (value) => setState(() => _isPublic = value),
                  title: Text(l10n.publicBinderLabel),
                  subtitle: Text(l10n.publicBinderHint),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AuraColors.psychicMagenta),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _canSubmit ? _submit : null,
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.createButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final spec = _selectedSpec;
    if (spec == null) {
      return;
    }
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      await widget.repository.createBinder(
        title: _titleController.text.trim(),
        family: spec.family.code,
        collectionCode: spec.code,
        customCollectionName: spec.requiresCustomName
            ? _customNameController.text.trim()
            : null,
        isPublic: _isPublic,
      );
      if (mounted) {
        Navigator.of(context).pop(_CreateBinderOutcome.created);
      }
    } on BinderLimitException {
      if (mounted) {
        Navigator.of(context).pop(_CreateBinderOutcome.limitReached);
      }
    } on BinderRepositoryException {
      if (mounted) {
        setState(() {
          _submitting = false;
          _errorMessage = AppLocalizations.of(context).createBinderError;
        });
      }
    }
  }
}

class _ScannerHubView extends StatefulWidget {
  const _ScannerHubView({
    required this.bindersAsync,
    required this.onOpenLiveCamera,
  });

  final AsyncValue<List<BinderModel>> bindersAsync;
  final VoidCallback onOpenLiveCamera;

  @override
  State<_ScannerHubView> createState() => _ScannerHubViewState();
}

class _ScannerHubViewState extends State<_ScannerHubView> {
  bool _textSearchMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_textSearchMode) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _textSearchMode = false),
                  icon: const Icon(Icons.qr_code_scanner, size: 18),
                  label: Text(l10n.modeScanLabel),
                ),
                const Spacer(),
                IconButton(
                  tooltip: l10n.scanHistoryTitle,
                  icon: const Icon(Icons.history),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const ScanHistorySheet(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _CollectionQuickSearchView(
              bindersAsync: widget.bindersAsync,
            ),
          ),
        ],
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.qr_code_scanner,
                size: 64,
                color: AuraColors.solarGold,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.modeScanLabel,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.liveAutoScanActive,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AuraColors.silverMuted),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: widget.onOpenLiveCamera,
                style: FilledButton.styleFrom(
                  backgroundColor: AuraColors.solarGold,
                  foregroundColor: AuraColors.obsidianVoid,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(l10n.scanMoreCardsButton),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => setState(() => _textSearchMode = true),
                icon: const Icon(Icons.search),
                label: Text(l10n.searchByTextButton),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const ScanHistorySheet(),
                ),
                icon: const Icon(Icons.history),
                label: Text(l10n.scanHistoryTitle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollectionQuickSearchView extends ConsumerStatefulWidget {
  const _CollectionQuickSearchView({required this.bindersAsync});

  final AsyncValue<List<BinderModel>> bindersAsync;

  @override
  ConsumerState<_CollectionQuickSearchView> createState() =>
      _CollectionQuickSearchViewState();
}

class _CollectionQuickSearchViewState
    extends ConsumerState<_CollectionQuickSearchView> {
  final _queryController = TextEditingController();
  final bool _onlineMode = true;
  CatalogProvider _onlineProvider = CatalogProvider.scryfall;
  Timer? _debounce;
  bool _searchingOnline = false;
  List<CatalogResult> _onlineResults = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {});
    if (!_onlineMode) {
      return;
    }
    _debounce?.cancel();
    final trimmed = value.trim();
    if (trimmed.length < 2) {
      setState(() {
        _onlineResults = const [];
        _searchingOnline = false;
      });
      return;
    }
    final expectedQuery = trimmed;
    final expectedProvider = _onlineProvider;
    setState(() => _searchingOnline = true);
    _debounce = Timer(const Duration(milliseconds: 380), () async {
      try {
        final results = await ref
            .read(catalogRepositoryProvider)
            .search(
              provider: expectedProvider,
              query: expectedQuery,
              languageCode: ref.read(appLocaleProvider).languageCode,
            );
        if (mounted &&
            _queryController.text.trim() == expectedQuery &&
            _onlineProvider == expectedProvider) {
          setState(() {
            _onlineResults = results;
            _searchingOnline = false;
          });
        }
      } catch (_) {
        if (mounted &&
            _queryController.text.trim() == expectedQuery &&
            _onlineProvider == expectedProvider) {
          setState(() {
            _onlineResults = const [];
            _searchingOnline = false;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return widget.bindersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          _ErrorState(onRetry: () => ref.invalidate(bindersProvider)),
      data: (binders) {
        final query = _queryController.text.trim().toLowerCase();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_onlineMode) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l10n.gameMagic),
                      selected: _onlineProvider == CatalogProvider.scryfall,
                      onSelected: (_) {
                        setState(
                          () => _onlineProvider = CatalogProvider.scryfall,
                        );
                        _onQueryChanged(_queryController.text);
                      },
                    ),
                    ChoiceChip(
                      label: Text(l10n.gamePokemon),
                      selected: _onlineProvider == CatalogProvider.tcgdex,
                      onSelected: (_) {
                        setState(() => _onlineProvider = CatalogProvider.tcgdex);
                        _onQueryChanged(_queryController.text);
                      },
                    ),
                    ChoiceChip(
                      label: Text(l10n.gameYugioh),
                      selected: _onlineProvider == CatalogProvider.ygoprodeck,
                      onSelected: (_) {
                        setState(
                          () => _onlineProvider = CatalogProvider.ygoprodeck,
                        );
                        _onQueryChanged(_queryController.text);
                      },
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _queryController,
                onChanged: _onQueryChanged,
                decoration: InputDecoration(
                  labelText: _onlineMode
                      ? l10n.modeSearchLabel
                      : l10n.searchMyShowcasesLabel,
                  hintText: _onlineMode
                      ? l10n.onlineSearchHint
                      : l10n.searchMyShowcasesHint,
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: _onlineMode
                    ? _OnlineSearchResultsList(
                        loading: _searchingOnline,
                        results: _onlineResults,
                        binders: binders,
                        query: query,
                      )
                    : _SearchMatchesList(binders: binders, query: query),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OnlineSearchResultsList extends ConsumerWidget {
  const _OnlineSearchResultsList({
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
              card.name,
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
                  : () async {
                      final matching = binders
                          .where((b) => b.collectionCode == card.collectionCode)
                          .toList();
                      if (matching.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.chooseFirstCollectionButton),
                          ),
                        );
                        return;
                      }
                      final target = matching.first;
                      try {
                        final items = await ref.read(
                          binderItemsProvider(target.id).future,
                        );
                        final occupied = items
                            .map((e) => e.positionIndex)
                            .toSet();
                        var nextPos = 0;
                        while (occupied.contains(nextPos) &&
                            nextPos < target.maxSlots) {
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
                        final selection = await showConfirmCardDialog(
                          context,
                          result: card,
                        );
                        if (selection == null || !context.mounted) {
                          return;
                        }
                        final profile = await ref.read(
                          activeProfileProvider.future,
                        );
                        final item = card
                            .toItem(
                              binderId: target.id,
                              userId: profile.id,
                              positionIndex: nextPos,
                              condition: selection.condition,
                              isFoil: selection.isFoil,
                            )
                            .withVaultMetadata(
                              verificationOrigin:
                                  ItemVerificationOrigin.apiUnverified,
                              slabGrader: selection.slabGrader,
                              slabScore: selection.slabScore,
                              slabCert: selection.slabCert,
                            )
                            .copyWith(estimatedPrice: selection.estimatedPrice);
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
                    },
            ),
          ),
        );
      },
    );
  }
}

class _SearchMatchesList extends ConsumerWidget {
  const _SearchMatchesList({required this.binders, required this.query});

  final List<BinderModel> binders;
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = <(BinderModel, ItemModel)>[];
    for (final binder in binders) {
      final items =
          ref.watch(binderItemsProvider(binder.id)).valueOrNull ?? const [];
      for (final item in items) {
        if (query.isEmpty || item.name.toLowerCase().contains(query)) {
          entries.add((binder, item));
        }
      }
    }
    if (entries.isEmpty) {
      return Center(
        child: Text(
          l10n.noStoredItemsFound,
          style: const TextStyle(color: AuraColors.mutedText),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.separated(
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final (binder, item) = entries[index];
        return Card(
          child: ListTile(
            onTap: () => context.push('/binder/${binder.id}/item/${item.id}'),
            leading: const Icon(
              Icons.auto_awesome,
              color: AuraColors.champagneGold,
            ),
            title: Text(item.name),
            subtitle: Text(
              '${binder.title} · ${CollectionL10n.binderCollectionLabel(l10n, binder)}',
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _EmptyCollectionState extends StatelessWidget {
  const _EmptyCollectionState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AuraSigilLogo(size: 84),
            const SizedBox(height: 20),
            Text(
              l10n.emptyCollectionTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.emptyCollectionMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AuraColors.mutedText),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: Text(l10n.chooseFirstCollectionButton),
            ),
          ],
        ),
      ),
    );
  }
}

class _BinderShowcase extends ConsumerWidget {
  const _BinderShowcase({required this.binder});

  final BinderModel binder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(binderItemsProvider(binder.id));
    final formatUsd = ref.watch(formatUsdProvider);
    final spec = CollectionRegistry.byCode(binder.collectionCode);
    final collectionLabel = CollectionL10n.binderCollectionLabel(l10n, binder);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/binder/${binder.id}'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1A1624),
                      AuraColors.smokedCharcoal,
                      AuraColors.obsidianVoid,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: spec.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AuraColors.champagneGold.withValues(
                            alpha: 0.45,
                          ),
                        ),
                      ),
                      child: Icon(spec.icon, color: AuraColors.champagneGold),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            binder.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              _SmallBadge(label: collectionLabel),
                              _SmallBadge(label: binder.gridFormat),
                              _SmallBadge(
                                label: binder.isPublic
                                    ? l10n.visibilityPublic
                                    : l10n.visibilityPrivate,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      color: AuraColors.champagneGold,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                child: items.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (_, _) => Text(l10n.genericError),
                  data: (binderItems) {
                    final verifiedItems = binderItems
                        .where((i) => i.isPhysicallyVerified)
                        .toList();
                    final unverifiedCount =
                        binderItems.length - verifiedItems.length;
                    final value = verifiedItems.fold<double>(
                      0,
                      (sum, item) => sum + (item.estimatedPrice ?? 0),
                    );
                    final progress = binder.maxSlots == 0
                        ? 0.0
                        : (binderItems.length / binder.maxSlots).clamp(
                            0.0,
                            1.0,
                          );
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${l10n.occupiedCount(binderItems.length, binder.maxSlots)} (${(progress * 100).round()}%)',
                              style: const TextStyle(
                                color: AuraColors.mutedText,
                              ),
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.diamond,
                              size: 14,
                              color: AuraColors.champagneGold,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l10n.estimatedValue(formatUsd(value)),
                              style: const TextStyle(
                                color: AuraColors.champagneGold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        if (binderItems.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            unverifiedCount == 0
                                ? l10n.trustBadgeFullPhysical
                                : l10n.trustBadgeHasApi(unverifiedCount),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: unverifiedCount == 0
                                  ? AuraColors.emeraldAura
                                  : AuraColors.psychicMagenta,
                            ),
                          ),
                        ],
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            value: progress,
                            backgroundColor: AuraColors.surfaceRaised,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              unverifiedCount == 0
                                  ? AuraColors.champagneGold
                                  : AuraColors.psychicMagenta,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallBadge extends StatelessWidget {
  const _SmallBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AuraColors.champagneGold.withValues(alpha: 0.32),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: AuraColors.champagneGold,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.genericError),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: Text(l10n.retryButton),
            ),
          ],
        ),
      ),
    );
  }
}
