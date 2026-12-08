import 'package:flutter/material.dart';

import '../../../core/models/deck_model.dart';
import '../../../core/theme/aura_colors.dart';
import '../../../core/utils/tcg_text_translator.dart';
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
  bool _spendMana = false;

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
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _StatChip(label: l10n.goldfishTurnLabel(_state.turn), color: AuraColors.solarGold),
                          _StatChip(label: l10n.goldfishLibraryCount(_state.library.length), color: AuraColors.manaCyan),
                          _ManaControls(
                            label: l10n.deckGoldfishManaPool(_state.availableMana),
                            onMinus: () => setState(() => _state = GoldfishEngine.adjustMana(_state, -1)),
                            onPlus: () => setState(() => _state = GoldfishEngine.adjustMana(_state, 1)),
                          ),
                          FilterChip(
                            label: Text(l10n.deckGoldfishSpendMana, style: const TextStyle(fontSize: 11)),
                            selected: _spendMana,
                            visualDensity: VisualDensity.compact,
                            onSelected: (v) => setState(() => _spendMana = v),
                          ),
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
                              for (var i = 0; i < _state.battlefield.length; i++)
                                _MiniBoardCard(
                                  card: _state.battlefield[i],
                                  inField: true,
                                  isTapped: _state.tappedBattlefieldIndices.contains(i),
                                  onTap: () => setState(() => _state = GoldfishEngine.toggleTapBattlefieldCard(_state, i)),
                                ),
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
                                  onTap: () => setState(() => _state = GoldfishEngine.playToField(_state, i, spendMana: _spendMana)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: () => setState(() => _state = GoldfishEngine.newGame(widget.deck)),
                            child: Text(l10n.goldfishNewHandButton),
                          ),
                          OutlinedButton(
                            onPressed: () => setState(() => _state = GoldfishEngine.mulligan(widget.deck, _state)),
                            child: Text(l10n.goldfishMulliganButton),
                          ),
                          FilledButton(
                            onPressed: _state.library.isEmpty ? null : () => setState(() => _state = GoldfishEngine.nextTurn(_state)),
                            child: Text(l10n.goldfishNextTurnButton),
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

class _ManaControls extends StatelessWidget {
  const _ManaControls({required this.label, required this.onMinus, required this.onPlus});

  final String label;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AuraColors.emeraldAura.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AuraColors.emeraldAura.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(onTap: onMinus, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('-', style: TextStyle(color: AuraColors.emeraldAura, fontWeight: FontWeight.w900)))),
          Text(label, style: const TextStyle(color: AuraColors.emeraldAura, fontWeight: FontWeight.w800, fontSize: 12)),
          InkWell(onTap: onPlus, child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('+', style: TextStyle(color: AuraColors.emeraldAura, fontWeight: FontWeight.w900)))),
        ],
      ),
    );
  }
}

class _MiniBoardCard extends StatelessWidget {
  const _MiniBoardCard({required this.card, required this.inField, this.isTapped = false, this.onTap});

  final DeckCardEntry card;
  final bool inField;
  final bool isTapped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: isTapped ? 0.1 : 0,
      child: Opacity(
        opacity: isTapped ? 0.65 : 1,
        child: InkWell(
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
                Text(
                  TcgTextTranslator.displayCardName(
                    name: card.name,
                    langCode: Localizations.localeOf(context).languageCode,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
