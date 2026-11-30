import 'package:flutter/material.dart';

import '../../../core/models/deck_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/widgets/aura_sigil_logo.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/goldfish_engine.dart';

class DeckPlaytesterScreen extends StatefulWidget {
  const DeckPlaytesterScreen({required this.deck, super.key});

  final DeckModel deck;

  @override
  State<DeckPlaytesterScreen> createState() => _DeckPlaytesterScreenState();
}

class _DeckPlaytesterScreenState extends State<DeckPlaytesterScreen> {
  late GoldfishState _state;
  String? _keyCardName;

  @override
  void initState() {
    super.initState();
    _state = GoldfishEngine.newGame(widget.deck);
    if (widget.deck.entries.isNotEmpty) {
      _keyCardName = widget.deck.entries.first.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final uniqueNames = widget.deck.entries.map((e) => e.name).toSet().toList();
    final nextPct = _state.nextDrawProbability(_keyCardName);
    final threePct = _state.multiDrawProbability(_keyCardName, draws: 3);

    return Scaffold(
      appBar: AppBar(title: Text('${l10n.goldfishTitle} · ${widget.deck.title}')),
      body: AuraBackdrop(
        child: SafeArea(
          child: widget.deck.entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      l10n.goldfishEmptyDeck,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AuraColors.mutedText),
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: Row(
                        children: [
                          _StatChip(label: l10n.goldfishTurnLabel(_state.turn), color: AuraColors.solarGold),
                          const SizedBox(width: 8),
                          _StatChip(label: l10n.goldfishLibraryCount(_state.library.length), color: AuraColors.manaCyan),
                          const SizedBox(width: 8),
                          if (_state.mulliganCount > 0)
                            _StatChip(label: l10n.goldfishMulliganCount(_state.mulliganCount), color: AuraColors.psychicMagenta),
                        ],
                      ),
                    ),
                    if (uniqueNames.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: uniqueNames.contains(_keyCardName) ? _keyCardName : uniqueNames.first,
                                  isExpanded: true,
                                  decoration: InputDecoration(labelText: l10n.goldfishKeyCardLabel, isDense: true),
                                  items: uniqueNames.map((n) => DropdownMenuItem(value: n, child: Text(n, overflow: TextOverflow.ellipsis))).toList(),
                                  onChanged: (v) => setState(() => _keyCardName = v),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.goldfishNextDrawChance(nextPct.toStringAsFixed(1), threePct.toStringAsFixed(1)),
                                  style: const TextStyle(color: AuraColors.emeraldAura, fontWeight: FontWeight.w700, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          Text(l10n.goldfishFieldTitle(_state.battlefield.length), style: const TextStyle(color: AuraColors.champagneGold, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final card in _state.battlefield)
                                _MiniBoardCard(card: card, inField: true),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(l10n.goldfishHandTitle(_state.hand.length), style: const TextStyle(color: AuraColors.manaCyan, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(l10n.goldfishTapToPlayHint, style: const TextStyle(color: AuraColors.silverMuted, fontSize: 11)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < _state.hand.length; i++)
                                _MiniBoardCard(
                                  card: _state.hand[i],
                                  inField: false,
                                  onTap: () => setState(() => _state = GoldfishEngine.playToField(_state, i)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => setState(() => _state = GoldfishEngine.newGame(widget.deck)),
                            child: Text(l10n.goldfishNewHandButton),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => setState(() => _state = GoldfishEngine.mulligan(widget.deck, _state)),
                            child: Text(l10n.goldfishMulliganButton),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: _state.library.isEmpty ? null : () => setState(() => _state = GoldfishEngine.nextTurn(_state)),
                              child: Text(l10n.goldfishNextTurnButton),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
    );
  }
}

class _MiniBoardCard extends StatelessWidget {
  const _MiniBoardCard({required this.card, required this.inField, this.onTap});

  final DeckCardEntry card;
  final bool inField;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 104,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AuraColors.smokedCharcoal,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: inField ? AuraColors.solarGold : AuraColors.manaCyan.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${card.cost} mana', style: TextStyle(color: inField ? AuraColors.solarGold : AuraColors.manaCyan, fontSize: 10, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(card.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
