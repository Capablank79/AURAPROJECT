import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/collections/collection_registry.dart';
import '../../../core/models/binder_model.dart';
import '../../../core/models/item_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/utils/tcg_text_translator.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/presentation/card_scanner_screen.dart';
import '../../catalog/providers/deck_providers.dart';
import '../domain/binder_slot_helper.dart';
import '../providers/binder_providers.dart';
import 'widgets/binder_filter_bar.dart';
import 'widgets/binder_manage_sheet.dart';
import 'widgets/binder_pocket_grid.dart';
import 'widgets/pocket_quick_actions_sheet.dart';
import 'widgets/qr_poster_sheet.dart';

class BinderDetailScreen extends ConsumerStatefulWidget {
  const BinderDetailScreen({
    required this.binderId,
    this.publicView = false,
    this.publicBasePath,
    super.key,
  });

  final String binderId;
  final bool publicView;
  final String? publicBasePath;

  @override
  ConsumerState<BinderDetailScreen> createState() => _BinderDetailScreenState();
}

class _BinderDetailScreenState extends ConsumerState<BinderDetailScreen> {
  late final PageController _pageController;
  final TextEditingController _searchController = TextEditingController();
  int _page = 0;
  String _publicFilter = 'all';
  String _ownerFilter = 'all';
  String _searchQuery = '';
  bool _searchOpen = false;
  bool _showcaseMode = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final targetProvider = widget.publicView
        ? publicBinderProvider(widget.binderId)
        : binderProvider(widget.binderId);
    final binderAsync = ref.watch(targetProvider);
    final profile = ref.watch(activeProfileProvider).valueOrNull;
    final username = profile?.username ?? 'coleccionista_aura';
    final binder = binderAsync.value;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (!widget.publicView && binder != null) ...[
            IconButton(
              tooltip: l10n.publicPreviewButton,
              onPressed: () => setState(() => _showcaseMode = !_showcaseMode),
              icon: Icon(
                _showcaseMode ? Icons.auto_awesome : Icons.auto_awesome_outlined,
                color: _showcaseMode ? AuraColors.solarGold : null,
              ),
            ),
            IconButton(
              tooltip: l10n.editBinderTitle,
              onPressed: () => _openManageSheet(binder),
              icon: const Icon(Icons.tune_outlined),
            ),
            PopupMenuButton<String>(
              onSelected: (action) => _onMenuAction(action, binder, username),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'qr',
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.qr_code_2),
                    title: Text(l10n.qrPosterButton),
                  ),
                ),
                if (binder.isPublic)
                  PopupMenuItem(
                    value: 'preview',
                    child: ListTile(
                      dense: true,
                      leading: const Icon(Icons.visibility_outlined),
                      title: Text(l10n.publicPreviewButton),
                    ),
                  ),
                PopupMenuItem(
                  value: 'share',
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.ios_share),
                    title: Text(l10n.shareBinder),
                  ),
                ),
              ],
            ),
          ] else if (binder != null)
            IconButton(
              tooltip: l10n.qrPosterButton,
              onPressed: () => _openQrPoster(binder, username),
              icon: const Icon(Icons.qr_code_2),
            ),
        ],
      ),
      body: AuraBackdrop(
        child: SafeArea(
          top: false,
          child: binderAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                _DetailError(onRetry: () => ref.invalidate(targetProvider)),
            data: (resolvedBinder) {
              if (resolvedBinder == null) {
                return _UnavailableBinder(publicView: widget.publicView);
              }
              return _BinderPages(
                binder: resolvedBinder,
                publicView: widget.publicView || _showcaseMode,
                publicBasePath: widget.publicBasePath,
                page: _page,
                publicFilter: _publicFilter,
                ownerFilter: _ownerFilter,
                searchQuery: _searchQuery,
                searchOpen: _searchOpen,
                searchController: _searchController,
                onPublicFilterChanged: (f) => setState(() => _publicFilter = f),
                onOwnerFilterChanged: (f) => setState(() => _ownerFilter = f),
                onToggleSearch: () => setState(() {
                  _searchOpen = !_searchOpen;
                  if (!_searchOpen) {
                    _searchController.clear();
                    _searchQuery = '';
                  }
                }),
                onSearchChanged: (q) => setState(() => _searchQuery = q),
                controller: _pageController,
                onPageChanged: (page) {
                  HapticFeedback.lightImpact();
                  setState(() => _page = page);
                },
                onJump: () => _jumpToPage(resolvedBinder),
                onScanToBinder: () => _scanIntoBinder(resolvedBinder),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _onMenuAction(
    String action,
    BinderModel binder,
    String username,
  ) async {
    final l10n = AppLocalizations.of(context);
    if (action == 'qr') {
      await _openQrPoster(binder, username);
    } else if (action == 'preview') {
      if (mounted) context.push('/u/$username/${widget.binderId}');
    } else if (action == 'share') {
      if (binder.isPublic) {
        await SharePlus.instance.share(
          ShareParams(
            text: l10n.shareBinderMessage(
              'auradeck.app/u/$username/${widget.binderId}',
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.publicRestrictedMessage)),
        );
      }
    }
  }

  Future<void> _openQrPoster(BinderModel binder, String username) async {
    final items =
        ref.read(binderItemsProvider(binder.id)).valueOrNull ??
        const <ItemModel>[];
    await showQrPosterSheet(
      context,
      binder: binder,
      username: username,
      items: items,
    );
  }

  Future<void> _openManageSheet(BinderModel binder) async {
    final items =
        ref.read(binderItemsProvider(binder.id)).valueOrNull ??
        const <ItemModel>[];
    final deleted = await showBinderManageSheet(
      context,
      binder: binder,
      occupiedCount: items.length,
    );
    if (deleted && mounted) {
      context.pop();
    }
  }

  Future<void> _scanIntoBinder(BinderModel binder) async {
    final l10n = AppLocalizations.of(context);
    final initialItems =
        ref.read(binderItemsProvider(binder.id)).valueOrNull ??
        const <ItemModel>[];
    final occupied = initialItems.map((e) => e.positionIndex).toSet();
    final freeSlots = computeFreeSlots(initialItems, binder.maxSlots);
    if (freeSlots.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.binderFullButton)));
      }
      return;
    }

    var cursor = 0;
    Future<void> queue = Future.value();

    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => CardScannerScreen(
          collectionLabel: binder.title,
          provider: CatalogProvider.scryfall,
          initialAddedCount: 0,
          onCardAdded: (card) {
            final completer = Completer<void>();
            queue = queue.then((_) async {
              try {
                while (cursor < freeSlots.length &&
                    occupied.contains(freeSlots[cursor])) {
                  cursor++;
                }
                if (cursor >= freeSlots.length) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.binderFullButton)),
                    );
                  }
                  return;
                }
                final slot = freeSlots[cursor++];
                occupied.add(slot);
                final isFoil = card.metadata['foilOnly'] == true;
                final item = card
                    .toItem(
                      binderId: binder.id,
                      userId: binder.userId,
                      positionIndex: slot,
                      isFoil: isFoil,
                    )
                    .withVaultMetadata(
                      verificationOrigin: ItemVerificationOrigin.scanned,
                      tradeStatus: ItemTradeStatus.none,
                    );
                await ref.read(binderRepositoryProvider).addItem(item);
                ref.invalidate(binderItemsProvider(binder.id));
                ref.invalidate(bindersProvider);
                ref.invalidate(portfolioValuationProvider);
                ref.invalidate(deckInventoryMatchProvider);
              } finally {
                if (!completer.isCompleted) completer.complete();
              }
            });
            return completer.future;
          },
        ),
      ),
    );
  }

  Future<void> _jumpToPage(BinderModel binder) async {
    final l10n = AppLocalizations.of(context);
    final perSheet = slotsPerSheetForFormat(binder.gridFormat);
    final pages = (binder.maxSlots / perSheet).ceil().clamp(1, 999);
    final selected = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AuraColors.obsidianVoid,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.jumpToPage)),
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: pages,
                itemBuilder: (context, index) => ListTile(
                  selected: index == _page,
                  title: Text(l10n.pageNumber(index + 1)),
                  onTap: () => Navigator.pop(context, index),
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) {
      await _pageController.animateToPage(
        selected,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }
}

class _BinderPages extends ConsumerWidget {
  const _BinderPages({
    required this.binder,
    required this.publicView,
    this.publicBasePath,
    required this.page,
    required this.publicFilter,
    required this.ownerFilter,
    required this.searchQuery,
    required this.searchOpen,
    required this.searchController,
    required this.onPublicFilterChanged,
    required this.onOwnerFilterChanged,
    required this.onToggleSearch,
    required this.onSearchChanged,
    required this.controller,
    required this.onPageChanged,
    required this.onJump,
    required this.onScanToBinder,
  });

  final BinderModel binder;
  final bool publicView;
  final String? publicBasePath;
  final int page;
  final String publicFilter;
  final String ownerFilter;
  final String searchQuery;
  final bool searchOpen;
  final TextEditingController searchController;
  final ValueChanged<String> onPublicFilterChanged;
  final ValueChanged<String> onOwnerFilterChanged;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onSearchChanged;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onJump;
  final VoidCallback onScanToBinder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final itemsAsync = ref.watch(binderItemsProvider(binder.id));
    final perSheet = slotsPerSheetForFormat(binder.gridFormat);
    final pageCount = (binder.maxSlots / perSheet).ceil().clamp(1, 999);

    if (itemsAsync.isLoading && itemsAsync.valueOrNull == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (itemsAsync.hasError && itemsAsync.valueOrNull == null) {
      return _DetailError(
        onRetry: () => ref.invalidate(binderItemsProvider(binder.id)),
      );
    }

    final allItems = itemsAsync.valueOrNull ?? const <ItemModel>[];
    final unverifiedCount =
        allItems.where((it) => !it.isPhysicallyVerified).length;
    final isOwnerFiltering =
        !publicView &&
        (ownerFilter != 'all' || searchQuery.trim().isNotEmpty);

    final filtered = allItems.where((it) {
      if (publicView) {
        if (publicFilter == 'all') return true;
        if (publicFilter == 'physical') return it.isPhysicallyVerified;
        return it.isPhysicallyVerified && it.tradeStatus == publicFilter;
      }
      if (ownerFilter == 'foil' && !it.isFoil) return false;
      if (ownerFilter == 'unverified' && it.isPhysicallyVerified) return false;
      if ((ownerFilter == ItemTradeStatus.forTrade ||
              ownerFilter == ItemTradeStatus.forSale) &&
          it.tradeStatus != ownerFilter) {
        return false;
      }
      final q = searchQuery.trim().toLowerCase();
      if (q.isNotEmpty) {
        final display = TcgTextTranslator.displayCardName(
          name: it.name,
          metadata: it.metadata,
          langCode: lang,
        ).toLowerCase();
        final exp = (it.metadata['expansion']?.toString() ?? '').toLowerCase();
        return it.name.toLowerCase().contains(q) ||
            display.contains(q) ||
            exp.contains(q);
      }
      return true;
    }).toList();

    final itemsByPosition = {
      for (final item in filtered) item.positionIndex: item,
    };
    final freeSlots = computeFreeSlots(allItems, binder.maxSlots);
    final nextPosition = freeSlots.isEmpty ? null : freeSlots.first;
    final startSlot = page * perSheet + 1;
    final endSlot = ((page + 1) * perSheet).clamp(1, binder.maxSlots);

    void openItem(ItemModel item) {
      final prefix = publicView
          ? (publicBasePath ?? '/public/binder/${binder.id}')
          : '/binder/${binder.id}';
      context.push('$prefix/item/${item.id}');
    }

    void openQuickActions(ItemModel item) {
      showPocketQuickActionsSheet(
        context,
        ref,
        binder: binder,
        item: item,
        allItems: allItems,
        onOpenDetail: () => openItem(item),
      );
    }

    return Column(
      children: [
        _BinderHeader(
          binder: binder,
          allItemsCount: allItems.length,
          unverifiedCount: unverifiedCount,
        ),
        if (publicView)
          _PublicFilterStrip(
            publicFilter: publicFilter,
            onFilterChanged: onPublicFilterChanged,
          )
        else
          BinderOwnerFilterBar(
            activeFilter: ownerFilter,
            searchOpen: searchOpen,
            searchController: searchController,
            onFilterChanged: onOwnerFilterChanged,
            onToggleSearch: onToggleSearch,
            onSearchChanged: onSearchChanged,
          ),
        if (allItems.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
            child: Text(
              l10n.emptyBinderMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AuraColors.mutedText, fontSize: 12),
            ),
          ),
        if (!isOwnerFiltering)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 2),
            child: Row(
              children: [
                Text(
                  '${l10n.pageIndicator(page + 1, pageCount)} · ${l10n.pocketRangeIndicator(startSlot, endSlot)}',
                  style: const TextStyle(
                    color: AuraColors.mutedText,
                    fontSize: 12,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: onJump,
                  icon: const Icon(Icons.keyboard_double_arrow_right, size: 18),
                  label: Text(l10n.jumpButton),
                ),
              ],
            ),
          ),
        Expanded(
          child: isOwnerFiltering
              ? BinderFilteredResultsGrid(
                  items: filtered,
                  perSheet: perSheet,
                  onItemTap: openItem,
                  onQuickActions: openQuickActions,
                )
              : PageView.builder(
                  scrollDirection: Axis.vertical,
                  controller: controller,
                  onPageChanged: onPageChanged,
                  itemCount: pageCount,
                  itemBuilder: (context, pageIndex) => BinderPocketGrid(
                    binder: binder,
                    startIndex: pageIndex * perSheet,
                    itemsByPosition: itemsByPosition,
                    publicView: publicView,
                    onEmptyTap: publicView
                        ? null
                        : (pos) => context.push(
                              '/binder/${binder.id}/catalog?position=$pos',
                            ),
                    onItemTap: openItem,
                    onQuickActions: publicView ? null : openQuickActions,
                    onSwapPositions: publicView
                        ? null
                        : (fromPos, toPos) async {
                            await ref
                                .read(binderRepositoryProvider)
                                .swapItemPositions(
                                  binderId: binder.id,
                                  fromPosition: fromPos,
                                  toPosition: toPos,
                                );
                            ref.invalidate(binderItemsProvider(binder.id));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.positionsSwappedMessage),
                                ),
                              );
                            }
                          },
                    onMoveToTrash: publicView
                        ? null
                        : (item) async {
                            await ref
                                .read(binderRepositoryProvider)
                                .moveItemToTrash(item.id);
                            ref.invalidate(binderItemsProvider(binder.id));
                            ref.invalidate(bindersProvider);
                            ref.invalidate(trashedItemsProvider);
                            ref.invalidate(portfolioValuationProvider);
                            ref.invalidate(deckInventoryMatchProvider);
                          },
                  ),
                ),
        ),
        if (!publicView)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: nextPosition == null
                        ? null
                        : () => context.push(
                              '/binder/${binder.id}/catalog?position=$nextPosition',
                            ),
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      nextPosition == null
                          ? l10n.binderFullButton
                          : l10n.addItemButton,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton.icon(
                  onPressed: nextPosition == null ? null : onScanToBinder,
                  icon: const Icon(Icons.document_scanner_outlined),
                  label: Text(l10n.scanToBinderButton),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BinderHeader extends StatelessWidget {
  const _BinderHeader({
    required this.binder,
    required this.allItemsCount,
    required this.unverifiedCount,
  });

  final BinderModel binder;
  final int allItemsCount;
  final int unverifiedCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final collectionLabel = CollectionL10n.binderCollectionLabel(l10n, binder);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const AuraSigilLogo(size: 40, showAura: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            binder.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AuraColors.champagneLight,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          children: [
            Text(
              '◆ $collectionLabel · ${binder.gridFormat}',
              style: const TextStyle(
                color: AuraColors.champagneGold,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              unverifiedCount == 0
                  ? l10n.trustBadgeFullPhysical
                  : l10n.trustBadgeHasApi(unverifiedCount),
              style: TextStyle(
                color: unverifiedCount == 0
                    ? AuraColors.emeraldAura
                    : AuraColors.psychicMagenta,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        Text(
          binder.isCompleted
              ? '✓ ${l10n.collectionCompleteBadge} ($allItemsCount/${binder.maxSlots})'
              : l10n.remainingSlotsBanner(
                  (binder.maxSlots - allItemsCount).clamp(0, binder.maxSlots),
                ),
          style: TextStyle(
            color: binder.isCompleted
                ? AuraColors.emeraldAura
                : AuraColors.silverMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PublicFilterStrip extends ConsumerWidget {
  const _PublicFilterStrip({
    required this.publicFilter,
    required this.onFilterChanged,
  });

  final String publicFilter;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contact = ref.watch(activeProfileProvider).valueOrNull?.tradeContact;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Row(
        children: [
          for (final entry in {
            'all': l10n.filterAll,
            'physical': l10n.filterPhysicalOnly,
            ItemTradeStatus.forTrade: l10n.filterForTrade,
            ItemTradeStatus.forSale: l10n.filterForSale,
          }.entries)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(
                label: Text(entry.value),
                selected: publicFilter == entry.key,
                onSelected: (_) => onFilterChanged(entry.key),
              ),
            ),
          if (contact != null && contact.isNotEmpty)
            ActionChip(
              avatar: const Icon(
                Icons.chat_bubble_outline,
                size: 15,
                color: AuraColors.manaCyan,
              ),
              label: Text(l10n.contactSellerButton(contact)),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: contact));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.contactCopiedMessage(contact))),
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}

class _UnavailableBinder extends StatelessWidget {
  const _UnavailableBinder({required this.publicView});

  final bool publicView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.lock_outline,
              size: 54,
              color: AuraColors.champagneGold,
            ),
            const SizedBox(height: 16),
            Text(
              publicView ? l10n.publicRestrictedTitle : l10n.unavailableBinder,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(l10n.publicRestrictedMessage, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _DetailError extends StatelessWidget {
  const _DetailError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.genericError),
          const SizedBox(height: 12),
          FilledButton.tonal(onPressed: onRetry, child: Text(l10n.retryButton)),
        ],
      ),
    );
  }
}
