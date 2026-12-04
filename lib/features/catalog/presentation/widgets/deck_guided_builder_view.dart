import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/deck_model.dart';
import '../../../../core/models/item_model.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../binder/providers/binder_providers.dart';
import '../../domain/deck_blueprint.dart';
import '../../providers/deck_providers.dart';
import 'deck_role_drawer.dart';
import 'deck_role_l10n.dart';

class DeckGuidedBuilderView extends ConsumerStatefulWidget {
  const DeckGuidedBuilderView({super.key, required this.deck});

  final DeckModel deck;

  @override
  ConsumerState<DeckGuidedBuilderView> createState() =>
      _DeckGuidedBuilderViewState();
}

class _DeckGuidedBuilderViewState extends ConsumerState<DeckGuidedBuilderView> {
  String? _selectedRole;

  Map<String, int> _roleCounts(DeckModel deck) {
    final counts = <String, int>{};
    for (final entry in deck.entries) {
      final key = entry.isSideboard ? 'sideboard' : (entry.role ?? 'synergy');
      counts[key] = (counts[key] ?? 0) + entry.quantity;
    }
    return counts;
  }

  Future<void> _showImportDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AuraColors.smokedCharcoal,
        title: Text(l10n.deckImportButton),
        content: TextField(
          controller: ctrl,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: l10n.deckImportHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () async {
              await ref
                  .read(decksProvider.notifier)
                  .importLines(deckId: widget.deck.id, rawText: ctrl.text);
              if (dialogCtx.mounted) Navigator.pop(dialogCtx);
            },
            child: Text(l10n.deckImportButton),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = DeckBlueprintRegistry.resolveFormat(
      widget.deck.gameType,
      widget.deck.format,
    );
    final profile = DeckBlueprintRegistry.profileFor(
      kind,
      archetype: widget.deck.theme,
    );
    final counts = _roleCounts(widget.deck);
    final activeRole = profile.roleTargets.any((r) => r.role == _selectedRole)
        ? _selectedRole!
        : profile.roleTargets.first.role;

    final inventory = ref.watch(deckInventoryMatchProvider).valueOrNull ??
        const DeckInventoryMatch(locationsByCardName: {});
    final binders = ref.watch(bindersProvider).valueOrNull ?? const [];
    final vaultItems = <ItemModel>[];
    for (final b in binders) {
      if (b.collectionCode == widget.deck.gameType ||
          b.collectionCode == 'other_card') {
        vaultItems.addAll(
          ref.watch(binderItemsProvider(b.id)).valueOrNull ?? const [],
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                [
                  localizedDeckFormat(l10n, kind),
                  if (widget.deck.theme != null) widget.deck.theme!,
                  if (widget.deck.commanderName != null)
                    widget.deck.commanderName!,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AuraColors.silverMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _showImportDialog(context),
              icon: const Icon(Icons.playlist_add, size: 16),
              label: Text(l10n.deckImportButton),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final roleTarget in profile.roleTargets)
              _RoleProgressChip(
                label: localizedDeckRole(l10n, roleTarget.role),
                current: counts[roleTarget.role] ?? 0,
                target: roleTarget.goal,
                selected: activeRole == roleTarget.role,
                onTap: () => setState(() => _selectedRole = roleTarget.role),
              ),
          ],
        ),
        const SizedBox(height: 12),
        DeckRoleDrawer(
          deck: widget.deck,
          roleKey: activeRole,
          profile: profile,
          inventory: inventory,
          vaultItems: vaultItems,
        ),
      ],
    );
  }
}

class _RoleProgressChip extends StatelessWidget {
  const _RoleProgressChip({
    required this.label,
    required this.current,
    required this.target,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int current;
  final int target;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = (target - current).clamp(0, target);
    final met = missing == 0 && target > 0;
    return ChoiceChip(
      selected: selected,
      selectedColor: AuraColors.solarGold,
      backgroundColor: AuraColors.smokedCharcoal,
      onSelected: (_) => onTap(),
      label: Text(
        met
            ? '$label $current/$target ✓'
            : '$label $current/$target (${l10n.deckMissingCount(missing)})',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: selected
              ? AuraColors.obsidianVoid
              : (met ? AuraColors.emeraldAura : Colors.white),
        ),
      ),
    );
  }
}
