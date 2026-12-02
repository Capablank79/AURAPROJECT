import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_l10n.dart';
import '../../../core/collections/collection_registry.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/models/binder_model.dart';
import '../../../core/services/audio_bgm_service.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_bottom_bar.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../core/widgets/cr_vault_widgets.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../catalog/presentation/card_scanner_screen.dart';
import '../../catalog/presentation/widgets/decks_tab_view.dart';
import '../../catalog/presentation/widgets/scan_history_sheet.dart';
import '../../catalog/providers/provisional_deck_provider.dart';
import '../../grader/presentation/pre_grader_teaser_sheet.dart';
import '../../profile/presentation/profile_screen.dart';
import '../providers/binder_providers.dart';
import 'widgets/collection_quick_search_view.dart';
import 'widgets/collection_tab_view.dart';
import 'widgets/create_binder_sheet.dart';
import 'widgets/decks_coming_soon_tab.dart';

class BinderHomeScreen extends ConsumerStatefulWidget {
  const BinderHomeScreen({super.key});

  @override
  ConsumerState<BinderHomeScreen> createState() => _BinderHomeScreenState();
}

class _BinderHomeScreenState extends ConsumerState<BinderHomeScreen> {
  AuraNavTab _activeTab = AuraNavTab.showcases;
  int _topTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final binders = ref.watch(bindersProvider);
    final bgmOn = ref.watch(bgmProvider);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(
          children: [
            AuraSigilLogo(size: 26, showAura: false),
            SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AuraWordmark(fontSize: 19),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ref.read(bgmProvider.notifier).toggle(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF162040),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: bgmOn ? AuraColors.manaCyan : AuraColors.silverMuted,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      bgmOn ? Icons.music_note : Icons.music_off,
                      size: 14,
                      color: bgmOn
                          ? AuraColors.manaCyan
                          : AuraColors.silverMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      bgmOn ? l10n.bgmOnLabel : l10n.bgmMutedLabel,
                      style: TextStyle(
                        fontSize: 10,
                        color: bgmOn ? Colors.white : AuraColors.silverMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_activeTab == AuraNavTab.showcases)
            IconButton(
              tooltip: l10n.preGraderTitle,
              icon: Badge(
                label: Icon(
                  AppConstants.preGraderEnabled
                      ? Icons.workspace_premium
                      : Icons.lock_outline,
                  size: 10,
                  color: AuraColors.obsidianVoid,
                ),
                backgroundColor: AuraColors.solarGold,
                child: const Icon(
                  Icons.straighten,
                  color: AuraColors.champagneGold,
                ),
              ),
              onPressed: () {
                if (AppConstants.preGraderEnabled) {
                  context.push('/grader');
                } else {
                  showPreGraderProTeaserSheet(context);
                }
              },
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
            AuraNavTab.showcases => Column(
              children: [
                _TopBranchSwitcher(
                  selectedIndex: _topTabIndex,
                  onChanged: (idx) => setState(() => _topTabIndex = idx),
                ),
                Expanded(
                  child: _topTabIndex == 0
                      ? CollectionTabView(
                          bindersAsync: binders,
                          onCreateBinder: () => showCreateBinderFlow(
                            context,
                            ref,
                            onViewPro: () =>
                                setState(() => _activeTab = AuraNavTab.settings),
                          ),
                          onShowProInfo: () =>
                              setState(() => _activeTab = AuraNavTab.settings),
                        )
                      : (AppConstants.decksTabEnabled
                            ? const DecksTabView()
                            : const DecksComingSoonTab()),
                ),
              ],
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
    final specs = CollectionRegistry.all
        .where((s) => s.catalogProvider != null)
        .toList(growable: false);
    if (specs.isEmpty) {
      return;
    }
    final chosen = await showModalBottomSheet<CollectionSpec>(
      context: context,
      backgroundColor: AuraColors.smokedCharcoal,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                l10n.chooseScannerGameTitle,
                style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                  color: AuraColors.champagneGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              for (final spec in specs)
                ListTile(
                  leading: Icon(spec.icon, color: spec.accentColor),
                  title: Text(CollectionL10n.collectionName(l10n, spec.code)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(sheetContext).pop(spec),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen == null || !context.mounted) {
      return;
    }
    await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (_) => CardScannerScreen(
          collectionLabel: CollectionL10n.collectionName(l10n, chosen.code),
          provider: chosen.catalogProvider!,
          initialAddedCount: ref.read(provisionalDeckProvider).totalCards,
          onCardAdded: (card) async {
            ref.read(provisionalDeckProvider.notifier).addScannedCard(card);
          },
        ),
      ),
    );
  }
}

class _TopBranchSwitcher extends StatelessWidget {
  const _TopBranchSwitcher({
    required this.selectedIndex,
    required this.onChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AuraColors.smokedCharcoal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AuraColors.silverMuted.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _VaultTabPill(
                selected: selectedIndex == 0,
                activeColor: AuraColors.solarGold,
                icon: Icons.collections_bookmark_outlined,
                label: l10n.tabCollection,
                onTap: () => onChanged(0),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _VaultTabPill(
                selected: selectedIndex == 1,
                activeColor: AuraColors.manaCyan,
                icon: Icons.style_outlined,
                label: l10n.tabDecks,
                badge: AppConstants.decksTabEnabled ? null : l10n.comingSoonBadge,
                onTap: () => onChanged(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VaultTabPill extends StatelessWidget {
  const _VaultTabPill({
    required this.selected,
    required this.activeColor,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final bool selected;
  final Color activeColor;
  final IconData icon;
  final String label;
  final String? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? activeColor : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? AuraColors.obsidianVoid
                    : AuraColors.silverMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: CrOutlinedText(
                  label,
                  fontSize: 12,
                  color: selected ? Colors.white : AuraColors.silverMuted,
                  strokeColor: selected
                      ? const Color(0xFF3E2900)
                      : Colors.black54,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AuraColors.obsidianVoid.withValues(alpha: 0.16)
                        : AuraColors.manaCyan.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: selected
                          ? AuraColors.obsidianVoid.withValues(alpha: 0.35)
                          : AuraColors.manaCyan.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: selected
                          ? AuraColors.obsidianVoid
                          : AuraColors.manaCyan,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ScannerHubView extends ConsumerStatefulWidget {
  const _ScannerHubView({
    required this.bindersAsync,
    required this.onOpenLiveCamera,
  });

  final AsyncValue<List<BinderModel>> bindersAsync;
  final VoidCallback onOpenLiveCamera;

  @override
  ConsumerState<_ScannerHubView> createState() => _ScannerHubViewState();
}

class _ScannerHubViewState extends ConsumerState<_ScannerHubView> {
  bool _textSearchMode = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pendingCount = ref.watch(provisionalDeckProvider).totalCards;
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
            child: CollectionQuickSearchView(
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
                onPressed: () => context.push('/provisional-deck'),
                icon: const Icon(Icons.playlist_add_check),
                label: Text(
                  pendingCount > 0
                      ? '${l10n.openScanListButton} ($pendingCount)'
                      : l10n.openScanListButton,
                ),
              ),
              const SizedBox(height: 10),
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
