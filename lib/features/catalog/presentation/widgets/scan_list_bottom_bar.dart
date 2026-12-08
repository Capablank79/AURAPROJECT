import 'package:flutter/material.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';

class ScanListBottomBar extends StatelessWidget {
  const ScanListBottomBar({
    super.key,
    required this.isLoggedIn,
    required this.isSaving,
    required this.onSendToBinder,
    required this.onSendToDeck,
    required this.onAuthAndSave,
    required this.onDiscardAndExit,
  });

  final bool isLoggedIn;
  final bool isSaving;
  final VoidCallback onSendToBinder;
  final VoidCallback onSendToDeck;
  final VoidCallback onAuthAndSave;
  final VoidCallback onDiscardAndExit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: isLoggedIn
              ? [
                  FilledButton.icon(
                    onPressed: isSaving ? null : onSendToBinder,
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
                    onPressed: isSaving ? null : onSendToDeck,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AuraColors.manaCyan,
                      side: const BorderSide(color: AuraColors.manaCyan),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    icon: const Icon(Icons.style_outlined),
                    label: Text(l10n.sendToDeckButton),
                  ),
                ]
              : [
                  FilledButton.icon(
                    onPressed: isSaving ? null : onAuthAndSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: AuraColors.solarGold,
                      foregroundColor: AuraColors.obsidianVoid,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.login),
                    label: Text(
                      l10n.saveDeckToAccountButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: isSaving ? null : onDiscardAndExit,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AuraColors.silverMuted,
                      side: BorderSide(
                        color: AuraColors.silverMuted.withValues(alpha: 0.4),
                      ),
                      minimumSize: const Size.fromHeight(42),
                    ),
                    icon: const Icon(Icons.close, size: 18),
                    label: Text(
                      l10n.discardProvisionalDeckButton,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
        ),
      ),
    );
  }
}
