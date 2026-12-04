import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aura_colors.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/deck_blueprint.dart';
import '../../providers/deck_providers.dart';
import 'deck_role_l10n.dart';

Future<void> showCreateDeckDialog(
  BuildContext context,
  WidgetRef ref,
) async {
  final l10n = AppLocalizations.of(context);
  final nameCtrl = TextEditingController();
  final commanderCtrl = TextEditingController();
  var selectedFormat = DeckFormatKind.commander100;
  var selectedTheme = _archetypesFor(selectedFormat).first;

  await showDialog<void>(
    context: context,
    builder: (dialogCtx) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final profile = DeckBlueprintRegistry.profileFor(selectedFormat);
        final archetypes = _archetypesFor(selectedFormat);
        return AlertDialog(
          backgroundColor: AuraColors.smokedCharcoal,
          title: Text(l10n.createNewDeckButton),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final kind in DeckFormatKind.values)
                      ChoiceChip(
                        label: Text(
                          localizedDeckFormat(l10n, kind),
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: selectedFormat == kind,
                        selectedColor: AuraColors.solarGold,
                        labelStyle: TextStyle(
                          color: selectedFormat == kind
                              ? AuraColors.obsidianVoid
                              : Colors.white,
                        ),
                        onSelected: (_) {
                          final nextArchs = _archetypesFor(kind);
                          setLocal(() {
                            selectedFormat = kind;
                            selectedTheme = nextArchs.first;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: l10n.deckNameLabel),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.deckArchetypeLabel,
                  style: const TextStyle(
                    color: AuraColors.silverMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final arch in archetypes)
                      ChoiceChip(
                        label: Text(arch, style: const TextStyle(fontSize: 11)),
                        selected: selectedTheme == arch,
                        selectedColor: AuraColors.manaCyan,
                        labelStyle: TextStyle(
                          color: selectedTheme == arch
                              ? AuraColors.obsidianVoid
                              : Colors.white,
                        ),
                        onSelected: (_) => setLocal(() => selectedTheme = arch),
                      ),
                  ],
                ),
                if (selectedFormat != DeckFormatKind.classic60) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: commanderCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.deckCommanderLabel,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text(l10n.cancelButton),
            ),
            FilledButton(
              onPressed: () async {
                final title = nameCtrl.text.trim().isEmpty
                    ? localizedDeckFormat(l10n, selectedFormat)
                    : nameCtrl.text.trim();
                final commander = commanderCtrl.text.trim();
                final created = await ref
                    .read(decksProvider.notifier)
                    .createDeck(
                      title: title,
                      gameType: profile.gameType,
                      format: selectedFormat.name,
                      commanderName: commander.isEmpty ? null : commander,
                      theme: selectedTheme,
                    );
                ref.read(selectedDeckIdProvider.notifier).select(created.id);
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: Text(l10n.createButton),
            ),
          ],
        );
      },
    ),
  );
  nameCtrl.dispose();
  commanderCtrl.dispose();
}

List<String> _archetypesFor(DeckFormatKind kind) {
  switch (kind) {
    case DeckFormatKind.commander100:
      return const ['Ramp', 'Tokens', 'Control', 'Spellslinger', 'Voltron', 'Reanimator'];
    case DeckFormatKind.classic60:
      return const ['Aggro', 'Midrange', 'Control', 'Combo'];
    case DeckFormatKind.pokemon60:
      return const ['Fire', 'Control', 'Lost Box'];
    case DeckFormatKind.yugioh40:
      return const ['Midrange', 'Combo', 'Control'];
  }
}
