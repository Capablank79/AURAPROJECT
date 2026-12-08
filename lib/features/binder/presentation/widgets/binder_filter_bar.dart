import 'package:flutter/material.dart';

import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../core/utils/tcg_text_translator.dart';
import '../../../../core/widgets/aura_sigil_logo.dart';
import '../../../../l10n/generated/app_localizations.dart';

class BinderOwnerFilterBar extends StatelessWidget {
  const BinderOwnerFilterBar({
    super.key,
    required this.activeFilter,
    required this.searchOpen,
    required this.searchController,
    required this.onFilterChanged,
    required this.onToggleSearch,
    required this.onSearchChanged,
  });

  final String activeFilter;
  final bool searchOpen;
  final TextEditingController searchController;
  final ValueChanged<String> onFilterChanged;
  final VoidCallback onToggleSearch;
  final ValueChanged<String> onSearchChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filters = [
      ('all', l10n.filterAll),
      ('foil', l10n.filterFoil),
      (ItemTradeStatus.forTrade, l10n.filterForTrade),
      (ItemTradeStatus.forSale, l10n.filterForSale),
      ('unverified', l10n.filterUnverified),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: Icon(searchOpen ? Icons.close : Icons.search),
                onPressed: onToggleSearch,
              ),
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (_, index) {
                      final (value, label) = filters[index];
                      return ChoiceChip(
                        visualDensity: VisualDensity.compact,
                        label: Text(label, style: const TextStyle(fontSize: 11)),
                        selected: activeFilter == value,
                        onSelected: (_) => onFilterChanged(value),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
          if (searchOpen) ...[
            const SizedBox(height: 6),
            TextField(
              controller: searchController,
              onChanged: onSearchChanged,
              decoration: InputDecoration(
                isDense: true,
                hintText: l10n.searchInBinderHint,
                prefixIcon: const Icon(Icons.search, size: 18),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class BinderFilteredResultsGrid extends StatelessWidget {
  const BinderFilteredResultsGrid({
    super.key,
    required this.items,
    required this.perSheet,
    required this.onItemTap,
    this.onQuickActions,
  });

  final List<ItemModel> items;
  final int perSheet;
  final ValueChanged<ItemModel> onItemTap;
  final ValueChanged<ItemModel>? onQuickActions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(l10n.noResults, textAlign: TextAlign.center),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.68,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final displayName = TcgTextTranslator.displayCardName(
          name: item.name,
          metadata: item.metadata,
          langCode: lang,
        );
        final page = (item.positionIndex / perSheet).floor() + 1;
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onItemTap(item),
          child: Container(
            decoration: BoxDecoration(
              color: AuraColors.smokedCharcoal,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: item.isFoil
                    ? AuraColors.solarGold
                    : AuraColors.silverMuted.withValues(alpha: 0.28),
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: item.imageUrl.startsWith('mock://')
                      ? AuraCardCrestPlaceholder(name: displayName, compact: true)
                      : Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => AuraCardCrestPlaceholder(
                            name: displayName,
                            compact: true,
                          ),
                        ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(11),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AuraColors.obsidianVoid.withValues(alpha: 0.9),
                        ],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AuraColors.pureWhite,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${l10n.pageNumber(page)} · #${item.positionIndex + 1}',
                          style: const TextStyle(
                            color: AuraColors.manaCyan,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onQuickActions != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 26,
                        minHeight: 26,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: AuraColors.obsidianVoid.withValues(
                          alpha: 0.72,
                        ),
                      ),
                      icon: const Icon(
                        Icons.more_horiz,
                        size: 16,
                        color: AuraColors.pureWhite,
                      ),
                      onPressed: () => onQuickActions!(item),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
