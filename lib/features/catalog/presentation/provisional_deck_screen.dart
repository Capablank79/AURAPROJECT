import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/collections/collection_registry.dart';
import '../../../core/models/binder_model.dart';
import '../../../core/models/deck_model.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../../binder/data/repositories/binder_repository.dart';
import '../../binder/presentation/widgets/create_binder_sheet.dart';
import '../../binder/presentation/widgets/holo_foil_card_widget.dart';
import '../../binder/providers/binder_providers.dart';
import '../providers/deck_providers.dart';
import '../providers/provisional_deck_provider.dart';
import 'card_scanner_screen.dart';
import 'widgets/scan_list_vault_widgets.dart';

class ProvisionalDeckScreen extends ConsumerStatefulWidget {
  const ProvisionalDeckScreen({super.key, this.autoStartScanner = false});

  final bool autoStartScanner;

  @override
  ConsumerState<ProvisionalDeckScreen> createState() =>
      _ProvisionalDeckScreenState();
}

class _ProvisionalDeckScreenState extends ConsumerState<ProvisionalDeckScreen> {
  bool _saving = false;
  bool _didAutoStart = false;

  @override
  void initState() {
    super.initState();
    if (widget.autoStartScanner) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _didAutoStart) return;
        final state = ref.read(provisionalDeckProvider);
        if (state.entries.isEmpty) {
          _didAutoStart = true;
          _openScanner(AppLocalizations.of(context), state.gameType);
        }
      });
    }
  }

  CatalogProvider _providerForGame(String gameType) => switch (gameType) {
    'pokemon' => CatalogProvider.tcgdex,
    'yugioh' => CatalogProvider.ygoprodeck,
    _ => CatalogProvider.scryfall,
  };

  String _labelForGame(AppLocalizations l10n, String gameType) =>
      switch (gameType) {
        'pokemon' => l10n.gamePokemon,
        'yugioh' => l10n.gameYugioh,
        _ => l10n.gameMagic,
      };

  Future<void> _openScanner(
    AppLocalizations l10n,
    String gameType,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CardScannerScreen(
          collectionLabel: _labelForGame(l10n, gameType),
          provider: _providerForGame(gameType),
          initialAddedCount: ref.read(provisionalDeckProvider).totalCards,
          onCardAdded: (card) async {
            ref.read(provisionalDeckProvider.notifier).addScannedCard(card);
          },
        ),
      ),
    );
  }

  Future<void> _sendToBinder(AppLocalizations l10n) async {
    final state = ref.read(provisionalDeckProvider);
    if (state.entries.isEmpty) {
      return;
    }
    final binders = await ref.read(bindersProvider.future);
    if (!mounted) {
      return;
    }
    final entryCodes = state.entries
        .map((e) => e.collectionCode ?? state.gameType)
        .toSet();
    final compatible = binders
        .where(
          (b) =>
              b.collectionCode == 'other_card' ||
              entryCodes.contains(b.collectionCode),
        )
        .toList(growable: false);

    final selected = await showModalBottomSheet<BinderModel>(
      context: context,
      backgroundColor: AuraColors.smokedCharcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.selectTargetBinderTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  color: AuraColors.champagneGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (compatible.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.noCompatibleBinderHint,
                    style: const TextStyle(color: AuraColors.silverMuted),
                  ),
                )
              else
                ...compatible.map(
                  (b) => ListTile(
                    leading: const Icon(
                      Icons.collections_bookmark_outlined,
                      color: AuraColors.solarGold,
                    ),
                    title: Text(b.title),
                    subtitle: Text(
                      CollectionL10n.binderCollectionLabel(l10n, b),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(sheetContext).pop(b),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  Navigator.of(sheetContext).pop();
                  await showCreateBinderFlow(context, ref);
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.addBinderButton),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) {
      return;
    }

    setState(() => _saving = true);
    try {
      final count = await commitProvisionalScansToBinder(ref, binder: selected);
      if (!mounted) {
        return;
      }
      if (count > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saved)),
        );
        if (ref.read(provisionalDeckProvider).entries.isEmpty) {
          context.go('/home');
        }
      }
    } on BinderCapacityException {
      if (!mounted) {
        return;
      }
      final existing = await ref
          .read(binderRepositoryProvider)
          .getItems(selected.id);
      final remaining = (selected.maxSlots - existing.length).clamp(
        0,
        selected.maxSlots,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.binderCapacityError(selected.title, remaining)),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _sendToDeck(AppLocalizations l10n) async {
    final state = ref.read(provisionalDeckProvider);
    if (state.entries.isEmpty) {
      return;
    }
    final decks = await ref.read(decksProvider.future);
    if (!mounted) {
      return;
    }
    final selected = await showModalBottomSheet<DeckModel>(
      context: context,
      backgroundColor: AuraColors.smokedCharcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.selectTargetDeckTitle,
                style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                  color: AuraColors.manaCyan,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              if (decks.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.noDecksEmptyHint,
                    style: const TextStyle(color: AuraColors.silverMuted),
                  ),
                )
              else
                ...decks.map(
                  (d) => ListTile(
                    leading: const Icon(
                      Icons.style_outlined,
                      color: AuraColors.manaCyan,
                    ),
                    title: Text(d.title),
                    subtitle: Text(
                      CollectionL10n.collectionName(l10n, d.gameType),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(sheetCtx).pop(d),
                  ),
                ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () async {
                  final created = await ref
                      .read(decksProvider.notifier)
                      .createDeck(
                        title: '${l10n.tabDecks} ${decks.length + 1}',
                        gameType: state.gameType,
                      );
                  if (sheetCtx.mounted) {
                    Navigator.of(sheetCtx).pop(created);
                  }
                },
                icon: const Icon(Icons.add),
                label: Text(l10n.createNewDeckButton),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) {
      return;
    }

    setState(() => _saving = true);
    try {
      final matching = state.entries.where((e) {
        final code = e.collectionCode ?? state.gameType;
        return code == selected.gameType;
      }).toList(growable: false);
      final committedKeys = <String>{};
      for (final entry in matching) {
        committedKeys.add(provisionalEntryKey(entry));
        for (var i = 0; i < entry.quantity; i++) {
          await ref.read(decksProvider.notifier).addCard(
            deckId: selected.id,
            cardName: entry.name,
            cost: entry.cost,
            estimatedUnitUsd: entry.estimatedUnitUsd,
            imageUrl: entry.imageUrl,
          );
        }
      }
      ref.read(provisionalDeckProvider.notifier).removeEntries(committedKeys);
      ref.read(selectedDeckIdProvider.notifier).select(selected.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.saved)),
        );
        if (ref.read(provisionalDeckProvider).entries.isEmpty) {
          context.go('/home');
        }
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _discardAndExit() async {
    final total = ref.read(provisionalDeckProvider).totalCards;
    if (total > 0) {
      final l10n = AppLocalizations.of(context);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AuraColors.smokedCharcoal,
          content: Text(l10n.discardDeckConfirm(total)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancelButton),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.discardProvisionalDeckButton),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    ref.read(provisionalDeckProvider.notifier).clear();
    final user = ref.read(authStateProvider);
    if (user == null && context.canPop()) {
      context.pop();
    } else {
      context.go(user == null ? '/auth' : '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(provisionalDeckProvider);
    final formatUsd = ref.watch(formatUsdProvider);
    final isLoggedIn = ref.watch(authStateProvider) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.scanListTitle),
        actions: [
          if (state.entries.isNotEmpty)
            IconButton(
              tooltip: l10n.discardProvisionalDeckButton,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving ? null : _discardAndExit,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'magic', label: Text(l10n.gameMagic)),
              ButtonSegment(value: 'pokemon', label: Text(l10n.gamePokemon)),
            ],
            selected: {state.gameType == 'pokemon' ? 'pokemon' : 'magic'},
            onSelectionChanged: (values) {
              ref.read(provisionalDeckProvider.notifier).setGameType(values.first);
            },
          ),
          const SizedBox(height: 14),
          if (state.entries.isEmpty) ...[
            if (!isLoggedIn) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AuraColors.solarGold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AuraColors.solarGold.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AuraColors.solarGold,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.provisionalDeckWarning,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AuraColors.pureWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            ScanListHeroEmptyCard(
              onStartScan: () => _openScanner(l10n, state.gameType),
            ),
          ] else ...[
            ScanListVaultTicker(
              totalCards: state.totalCards,
              totalUsd: state.totalEstimatedUsd,
              formatUsd: formatUsd,
              mvpName: state.entries
                  .reduce(
                    (a, b) => a.estimatedUnitUsd >= b.estimatedUnitUsd ? a : b,
                  )
                  .name,
            ),
            const SizedBox(height: 12),
            if (!isLoggedIn) ...[
              ScanLootGuestBanner(
                totalCards: state.totalCards,
                formattedValue: formatUsd(state.totalEstimatedUsd),
              ),
              const SizedBox(height: 12),
            ],
            ScanListShowcaseCarousel(
              entries: state.entries,
              formatUsd: formatUsd,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _openScanner(l10n, state.gameType),
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(l10n.scanMoreCardsButton),
            ),
            const SizedBox(height: 14),
            ...state.entries.asMap().entries.map((item) {
              final idx = item.key;
              final entry = item.value;
              final code = entry.collectionCode ?? state.gameType;
              return Card(
                color: AuraColors.smokedCharcoal,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: entry.imageUrl != null && entry.imageUrl!.isNotEmpty
                        ? HoloFoilImageEffect(
                            enabled: entry.isFoil,
                            tiltX: 0.14,
                            tiltY: -0.12,
                            child: Image.network(
                              entry.imageUrl!,
                              width: 40,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox(
                                width: 40,
                                height: 56,
                                child: Icon(Icons.style_outlined),
                              ),
                            ),
                          )
                        : const SizedBox(
                            width: 40,
                            height: 56,
                            child: Icon(Icons.style_outlined),
                          ),
                  ),
                  title: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(formatUsd(entry.estimatedUnitUsd)),
                      Text(
                        CollectionL10n.collectionName(l10n, code),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AuraColors.manaCyan,
                        ),
                      ),
                      FilterChip(
                        label: Text(
                          l10n.foilBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: entry.isFoil
                                ? AuraColors.obsidianVoid
                                : AuraColors.silverMuted,
                          ),
                        ),
                        selected: entry.isFoil,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                        selectedColor: AuraColors.solarGold,
                        backgroundColor: AuraColors.obsidianVoid,
                        side: BorderSide(
                          color: entry.isFoil
                              ? AuraColors.solarGold
                              : AuraColors.silverMuted.withValues(alpha: 0.35),
                        ),
                        onSelected: (_) => ref
                            .read(provisionalDeckProvider.notifier)
                            .toggleFoil(idx),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => ref
                            .read(provisionalDeckProvider.notifier)
                            .updateQuantity(idx, -1),
                      ),
                      Text('${entry.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => ref
                            .read(provisionalDeckProvider.notifier)
                            .updateQuantity(idx, 1),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: isLoggedIn
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.icon(
                      onPressed: state.entries.isEmpty || _saving
                          ? null
                          : () => _sendToBinder(l10n),
                      style: FilledButton.styleFrom(
                        backgroundColor: AuraColors.solarGold,
                        foregroundColor: AuraColors.obsidianVoid,
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.collections_bookmark_outlined),
                      label: Text(l10n.sendToBinderButton),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: state.entries.isEmpty || _saving
                          ? null
                          : () => _sendToDeck(l10n),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AuraColors.manaCyan,
                        side: const BorderSide(color: AuraColors.manaCyan),
                        minimumSize: const Size.fromHeight(44),
                      ),
                      icon: const Icon(Icons.style_outlined),
                      label: Text(l10n.sendToDeckButton),
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving ? null : _discardAndExit,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AuraColors.silverMuted,
                          side: BorderSide(
                            color: AuraColors.silverMuted.withValues(alpha: 0.4),
                          ),
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.close),
                        label: Text(l10n.discardProvisionalDeckButton),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: state.entries.isEmpty || _saving
                            ? null
                            : () => context.push('/auth'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AuraColors.solarGold,
                          foregroundColor: AuraColors.obsidianVoid,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.login),
                        label: Text(l10n.saveDeckToAccountButton),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
