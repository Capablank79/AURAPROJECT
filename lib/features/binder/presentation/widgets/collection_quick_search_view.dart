import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/collections/collection_registry.dart';
import '../../../../core/models/binder_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../catalog/data/catalog_repository.dart';
import '../../../catalog/providers/catalog_providers.dart';
import '../../providers/binder_providers.dart';
import 'online_search_results_list.dart';

class CollectionQuickSearchView extends ConsumerStatefulWidget {
  const CollectionQuickSearchView({super.key, required this.bindersAsync});

  final AsyncValue<List<BinderModel>> bindersAsync;

  @override
  ConsumerState<CollectionQuickSearchView> createState() =>
      _CollectionQuickSearchViewState();
}

class _CollectionQuickSearchViewState
    extends ConsumerState<CollectionQuickSearchView> {
  final _queryController = TextEditingController();
  bool _onlineMode = false;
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
      error: (_, _) => Center(
        child: FilledButton.tonal(
          onPressed: () => ref.invalidate(bindersProvider),
          child: Text(l10n.retryButton),
        ),
      ),
      data: (binders) {
        final query = _queryController.text.trim().toLowerCase();
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: Text(l10n.searchInBindersLabel),
                    icon: const Icon(Icons.collections_bookmark_outlined),
                  ),
                  ButtonSegment(
                    value: true,
                    label: Text(l10n.searchOnlineCatalogLabel),
                    icon: const Icon(Icons.public),
                  ),
                ],
                selected: {_onlineMode},
                onSelectionChanged: (values) {
                  setState(() => _onlineMode = values.first);
                  _onQueryChanged(_queryController.text);
                },
              ),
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
                    ? OnlineSearchResultsList(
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
