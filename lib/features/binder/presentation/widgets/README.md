# `lib/features/binder/presentation/widgets/`

Modular UI widgets for `BinderHomeScreen` and `BinderDetailScreen`.

- `collection_tab_view.dart`: `CollectionTabView`, `ShowcasesListView`, and `_PendingScanListBanner` (routes pending scans to `/provisional-deck` instead of auto-committing).
- `collection_quick_search_view.dart` & `online_search_results_list.dart`: `CollectionQuickSearchView` with **En mis vitrinas** (`_SearchMatchesList`) and **Catálogo online** (`OnlineSearchResultsList`) toggle.
- `binder_showcase_card.dart`: `BinderShowcaseCard`, `PortfolioTickerCard`, and `AuraProTeaserCard`.
- `create_binder_sheet.dart`: Shared `showCreateBinderFlow(BuildContext, WidgetRef)` and freemium limit dialog used by both `BinderHomeScreen` and `ProvisionalDeckScreen`.
- `decks_coming_soon_tab.dart`: Stateless `DecksComingSoonTab` ("Próximamente") roadmap card.
