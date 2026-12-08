import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/collections/collection_registry.dart';
import '../../../core/providers/app_providers.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/providers/auth_providers.dart';
import '../providers/provisional_deck_provider.dart';
import 'card_scanner_screen.dart';
import 'widgets/scan_list_actions.dart';
import 'widgets/scan_list_body.dart';
import 'widgets/scan_list_bottom_bar.dart';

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
        final state = ref.read(provisionalDeckProvider);
        if (mounted && state.entries.isEmpty && !_didAutoStart) {
          _didAutoStart = true;
          _openScanner(AppLocalizations.of(context));
        }
      });
    }
  }

  Future<void> _openScanner(AppLocalizations l10n) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => CardScannerScreen(
          collectionLabel: l10n.gameMagic,
          provider: CatalogProvider.scryfall,
          initialAddedCount: ref.read(provisionalDeckProvider).totalCards,
          onCardAdded: (card) async {
            ref.read(provisionalDeckProvider.notifier).addScannedCard(card);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(provisionalDeckProvider);
    final formatUsd = ref.watch(formatUsdProvider);
    final isLoggedIn = ref.watch(authStateProvider) != null;
    final canPop =
        Navigator.of(context).canPop() ||
        (GoRouter.maybeOf(context)?.canPop() ?? false);

    return Scaffold(
      appBar: AppBar(
        leading: canPop
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _saving
                    ? null
                    : () => discardProvisionalAndExit(
                          context: context,
                          ref: ref,
                        ),
              ),
        title: Text(l10n.scanListTitle),
        actions: [
          if (state.entries.isNotEmpty)
            IconButton(
              tooltip: l10n.discardProvisionalDeckButton,
              icon: const Icon(Icons.delete_outline),
              onPressed: _saving
                  ? null
                  : () => discardProvisionalAndExit(context: context, ref: ref),
            ),
        ],
      ),
      body: ScanListBody(
        state: state,
        isLoggedIn: isLoggedIn,
        formatUsd: formatUsd,
        onStartScan: () => _openScanner(l10n),
      ),
      bottomNavigationBar: state.entries.isEmpty
          ? null
          : ScanListBottomBar(
              isLoggedIn: isLoggedIn,
              isSaving: _saving,
              onSendToBinder: () => sendProvisionalToBinder(
                context: context,
                ref: ref,
                l10n: l10n,
                onSavingChanged: (v) => setState(() => _saving = v),
              ),
              onSendToDeck: () => sendProvisionalToDeck(
                context: context,
                ref: ref,
                l10n: l10n,
                onSavingChanged: (v) => setState(() => _saving = v),
              ),
              onAuthAndSave: () => context.push('/auth'),
              onDiscardAndExit: () =>
                  discardProvisionalAndExit(context: context, ref: ref),
            ),
    );
  }
}
