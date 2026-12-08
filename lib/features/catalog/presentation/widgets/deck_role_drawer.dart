import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_registry.dart';
import '../../../../core/models/deck_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/cr_vault_widgets.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/catalog_repository.dart';
import '../../domain/deck_blueprint.dart';
import '../../providers/catalog_providers.dart';
import '../../providers/deck_providers.dart';
import 'deck_role_l10n.dart';

class DeckRoleDrawer extends ConsumerStatefulWidget {
  const DeckRoleDrawer({
    super.key,
    required this.deck,
    required this.roleKey,
    required this.profile,
    required this.inventory,
    required this.vaultItems,
  });

  final DeckModel deck;
  final String roleKey;
  final DeckFormatProfile profile;
  final DeckInventoryMatch inventory;
  final List<ItemModel> vaultItems;

  @override
  ConsumerState<DeckRoleDrawer> createState() => _DeckRoleDrawerState();
}

class _DeckRoleDrawerState extends ConsumerState<DeckRoleDrawer> {
  final _searchCtrl = TextEditingController();
  List<CatalogResult> _results = const [];
  bool _searching = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch() async {
    final q = _searchCtrl.text.trim();
    if (q.length < 2) return;
    setState(() => _searching = true);
    try {
      final lang = Localizations.localeOf(context).languageCode;
      final hits = await ref.read(catalogRepositoryProvider).search(
            provider: CatalogProvider.scryfall,
            query: q,
            languageCode: lang,
          );
      if (mounted) setState(() => _results = hits.take(40).toList());
    } catch (_) {
      if (mounted) setState(() => _results = const []);
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _tryAddCard({
    required String name,
    int cost = 2,
    double usd = 0,
    String? imageUrl,
  }) async {
    final l10n = AppLocalizations.of(context);
    final isSb = widget.roleKey == 'sideboard';
    final check = DeckBlueprintRegistry.canAddCard(
      widget.deck,
      name,
      isSideboard: isSb,
      role: widget.roleKey,
    );
    if (!check.allowed) {
      final msg = check.reasonKey == 'deckZoneFull'
          ? l10n.deckZoneFull
          : l10n.deckCopyLimitReached;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    await ref.read(decksProvider.notifier).addCard(
          deckId: widget.deck.id,
          cardName: name,
          cost: (widget.roleKey == 'land' || widget.roleKey == 'energy')
              ? 0
              : cost,
          estimatedUnitUsd: usd,
          imageUrl: imageUrl,
          role: widget.roleKey,
          isSideboard: isSb,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roleEntries = [
      for (var i = 0; i < widget.deck.entries.length; i++)
        if ((widget.deck.entries[i].isSideboard
                ? 'sideboard'
                : widget.deck.entries[i].role) ==
            widget.roleKey)
          (i, widget.deck.entries[i]),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AuraColors.smokedCharcoal,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AuraColors.manaCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizedDeckRole(l10n, widget.roleKey).toUpperCase(),
            style: const TextStyle(
              color: AuraColors.solarGold,
              fontWeight: FontWeight.w900,
              fontSize: 12,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          for (final pair in roleEntries)
            _RoleEntryRow(
              deckId: widget.deck.id,
              entryIndex: pair.$1,
              entry: pair.$2,
              ownedLocations:
                  widget.inventory.locationsByCardName[pair.$2.name.toLowerCase()],
            ),
          if (widget.vaultItems.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.tapToEquipHint,
              style: const TextStyle(color: AuraColors.emeraldAura, fontSize: 11),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final item in widget.vaultItems.take(8))
                  ActionChip(
                    avatar: const Icon(Icons.add, size: 14),
                    label: Text(
                      TcgTextTranslator.displayCardName(
                        name: item.name,
                        metadata: item.metadata,
                        langCode: Localizations.localeOf(context).languageCode,
                      ),
                      style: const TextStyle(fontSize: 11),
                    ),
                    onPressed: () => _tryAddCard(
                      name: item.name,
                      usd: item.estimatedPrice ?? 0,
                      imageUrl: item.imageUrl,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.deckCatalogSearchHint,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _runSearch(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _searching ? null : _runSearch,
                icon: _searching
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
              ),
            ],
          ),
          if (_results.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.deckStaplesTitle,
              style: const TextStyle(color: AuraColors.silverMuted, fontSize: 11),
            ),
            const SizedBox(height: 4),
            for (final hit in _results)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(hit.name, style: const TextStyle(fontSize: 12)),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: AuraColors.solarGold),
                  onPressed: () => _tryAddCard(
                    name: hit.name,
                    usd: hit.estimatedPrice ?? 0,
                    imageUrl: hit.imageUrl,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _RoleEntryRow extends ConsumerWidget {
  const _RoleEntryRow({
    required this.deckId,
    required this.entryIndex,
    required this.entry,
    this.ownedLocations,
  });

  final String deckId;
  final int entryIndex;
  final DeckCardEntry entry;
  final List<OwnedCardLocation>? ownedLocations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loc = ownedLocations?.isNotEmpty == true
        ? ownedLocations!.first.binderTitle
        : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          CrManaBadge(cost: entry.cost),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${entry.quantity}x ${TcgTextTranslator.displayCardName(name: entry.name, metadata: entry.printedName != null ? {'printedName': entry.printedName} : null, langCode: Localizations.localeOf(context).languageCode)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                if (loc != null)
                  Text(
                    l10n.deckOwnedInBinderTag(loc),
                    style: const TextStyle(color: AuraColors.emeraldAura, fontSize: 10),
                  ),
              ],
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.remove_circle_outline, size: 18),
            onPressed: () => ref
                .read(decksProvider.notifier)
                .updateQuantity(deckId: deckId, entryIndex: entryIndex, delta: -1),
          ),
        ],
      ),
    );
  }
}
