import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/collections/collection_l10n.dart';
import '../../../../core/collections/collection_registry.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/repositories/binder_repository.dart';
import '../../providers/binder_providers.dart';

enum _CreateBinderOutcome { created, limitReached }

Future<bool> showCreateBinderFlow(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onViewPro,
}) async {
  final binders = await ref.read(bindersProvider.future);
  final profile = await ref.read(activeProfileProvider.future);
  if (!context.mounted) {
    return false;
  }
  final canCreate =
      binders.isEmpty ||
      profile.isPro ||
      profile.isAdmin ||
      profile.extraBinderCredits > 0 ||
      profile.availableSlots >= AppConstants.standardBinderSlots;
  if (!canCreate) {
    await _showFreemiumLimitDialog(context, onViewPro: onViewPro);
    return false;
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
    return false;
  }
  if (outcome == _CreateBinderOutcome.created) {
    ref.invalidate(bindersProvider);
    ref.invalidate(activeProfileProvider);
    return true;
  }
  if (outcome == _CreateBinderOutcome.limitReached) {
    await _showFreemiumLimitDialog(context, onViewPro: onViewPro);
  }
  return false;
}

Future<void> _showFreemiumLimitDialog(
  BuildContext context, {
  VoidCallback? onViewPro,
}) {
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
        if (onViewPro != null)
          FilledButton.tonal(
            onPressed: () {
              Navigator.pop(dialogContext);
              onViewPro();
            },
            child: Text(l10n.viewAuraProButton),
          ),
      ],
    ),
  );
}

class _CreateBinderSheet extends StatelessWidget {
  const _CreateBinderSheet({required this.repository});

  final BinderRepository repository;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: CreateBinderForm(
              repository: repository,
              submitLabel: l10n.createButton,
              onCreated: () {
                if (context.mounted) {
                  Navigator.of(context).pop(_CreateBinderOutcome.created);
                }
              },
              onLimitReached: () {
                if (context.mounted) {
                  Navigator.of(context).pop(_CreateBinderOutcome.limitReached);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CreateBinderForm extends StatefulWidget {
  const CreateBinderForm({
    super.key,
    required this.repository,
    required this.submitLabel,
    required this.onCreated,
    this.onLimitReached,
  });

  final BinderRepository repository;
  final String submitLabel;
  final VoidCallback onCreated;
  final VoidCallback? onLimitReached;

  @override
  State<CreateBinderForm> createState() => _CreateBinderFormState();
}

class _CreateBinderFormState extends State<CreateBinderForm> {
  final _titleController = TextEditingController();
  final _customNameController = TextEditingController();
  String? _selectedCode = 'magic';
  bool _isPublic = false;
  bool _submitting = false;
  bool _userEditedTitle = false;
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

  void _selectCollection(AppLocalizations l10n, CollectionSpec spec) {
    if (_submitting) {
      return;
    }
    setState(() {
      _selectedCode = spec.code;
      _errorMessage = null;
      if (!_userEditedTitle) {
        _titleController.text = CollectionL10n.suggestedBinderTitle(
          l10n,
          spec,
          customName: _customNameController.text,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spec = _selectedSpec;
    final cardSpecs = CollectionRegistry.forFamily(CollectionFamily.cards);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.createBinderTitle,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: AuraColors.champagneGold,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.freeBinderCapacityHint,
          style: const TextStyle(
            color: AuraColors.silverMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cardSpecs.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.8,
          ),
          itemBuilder: (context, index) {
            final item = cardSpecs[index];
            final selected = item.code == _selectedCode;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => _selectCollection(l10n, item),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: selected
                      ? AuraColors.solarGold.withValues(alpha: 0.14)
                      : AuraColors.smokedCharcoal,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? AuraColors.solarGold
                        : AuraColors.silverMuted.withValues(alpha: 0.24),
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      item.icon,
                      size: 18,
                      color: selected
                          ? AuraColors.solarGold
                          : item.accentColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        CollectionL10n.collectionName(l10n, item.code),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: AuraColors.pureWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (spec?.requiresCustomName == true) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _customNameController,
            enabled: !_submitting,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.customCollectionNameLabel,
              hintText: l10n.customCollectionNameHint,
            ),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          controller: _titleController,
          enabled: !_submitting,
          onChanged: (_) => setState(() => _userEditedTitle = true),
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
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _canSubmit ? _submit : null,
          style: FilledButton.styleFrom(
            backgroundColor: AuraColors.solarGold,
            foregroundColor: AuraColors.obsidianVoid,
            minimumSize: const Size.fromHeight(48),
          ),
          child: _submitting
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(widget.submitLabel),
        ),
      ],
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
      widget.onCreated();
    } on BinderLimitException {
      if (widget.onLimitReached != null) {
        widget.onLimitReached!();
      } else if (mounted) {
        setState(() {
          _submitting = false;
          _errorMessage = AppLocalizations.of(context).freeTierLimitMessage;
        });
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
