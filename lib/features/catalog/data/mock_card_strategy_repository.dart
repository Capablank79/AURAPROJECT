import '../../../../core/models/deck_model.dart';
import '../../../../core/models/item_model.dart';
import '../../binder/data/repositories/binder_repository.dart';
import 'repositories/card_strategy_repository.dart';

class MockCardStrategyRepository implements CardStrategyRepository {
  const MockCardStrategyRepository({this.binderRepository});

  final BinderRepository? binderRepository;

  @override
  Future<CardStrategyAnalysis> analyzeItem({
    required ItemModel item,
    required String targetLanguage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final isSpanish = targetLanguage == 'es';
    final isPortuguese = targetLanguage == 'pt';
    final isJapanese = targetLanguage == 'ja';

    final rules =
        (item.metadata['oracleText'] ?? item.metadata['oracle_text'] ?? '')
            .toString()
            .toLowerCase();
    final cardType =
        (item.metadata['type'] ?? item.metadata['card_type'] ?? '')
            .toString()
            .toLowerCase();
    final combined = '$rules $cardType ${item.name.toLowerCase()}';

    final isRamp =
        combined.contains('add ') ||
        combined.contains('mana') ||
        combined.contains('energy') ||
        combined.contains('artifact');
    final isDraw =
        combined.contains('draw') ||
        combined.contains('search') ||
        combined.contains('scry');
    final isRemoval =
        combined.contains('destroy') ||
        combined.contains('exile') ||
        combined.contains('counter') ||
        combined.contains('damage');

    // Cross-reference with cards already owned in the user's binders.
    final ownedSynergies = <ComboSynergy>[];
    if (binderRepository != null) {
      try {
        final binders = await binderRepository!.getBinders();
        for (final binder in binders) {
          if (binder.collectionCode != item.collectionCode) {
            continue;
          }
          final items = await binderRepository!.getItems(binder.id);
          for (final other in items) {
            if (other.id == item.id) {
              continue;
            }
            ownedSynergies.add(
              ComboSynergy(
                cardName: other.name,
                reason: isSpanish
                    ? 'Ya la tienes en «${binder.title}» (bolsillo #${other.positionIndex + 1}) y comparte colección con ${item.name}.'
                    : isPortuguese
                    ? 'Já está em «${binder.title}» (slot #${other.positionIndex + 1}) e combina com ${item.name}.'
                    : isJapanese
                    ? '「${binder.title}」(#${other.positionIndex + 1})に所持しており、${item.name}と相性が良いです。'
                    : 'Already owned in «${binder.title}» (slot #${other.positionIndex + 1}) and pairs with ${item.name}.',
              ),
            );
            if (ownedSynergies.length >= 2) {
              break;
            }
          }
          if (ownedSynergies.length >= 2) {
            break;
          }
        }
      } catch (_) {
        // Ignore repository errors and fall back to curated staples.
      }
    }

    final archetypes = <String>[
      if (isRamp)
        'Commander Ramp'
      else if (isRemoval)
        (isSpanish ? 'Control / Interacción' : 'Control / Interaction')
      else if (isDraw)
        (isSpanish ? 'Motor de Robo' : 'Card Advantage Engine')
      else
        (isSpanish ? 'Midrange Valor' : 'Midrange Value'),
      if (cardType.contains('artifact'))
        'Artifact Storm'
      else if (cardType.contains('creature'))
        'Aggro / Combat'
      else
        (isSpanish ? 'Sinergia Temática' : 'Theme Synergy'),
      if (isJapanese) '統率者戦 (EDH)' else 'Commander (EDH)',
    ];

    final fallbackStaples = isSpanish
        ? [
            if (isRamp)
              const ComboSynergy(
                cardName: 'Arcane Signet',
                reason:
                    'Acelera maná colorido desde turno 2 junto a tu aceleración.',
              )
            else if (isRemoval)
              const ComboSynergy(
                cardName: 'Snapcaster Mage',
                reason:
                    'Permite reutilizar tus hechizos de interacción desde el cementerio.',
              )
            else
              const ComboSynergy(
                cardName: 'Rhystic Study',
                reason:
                    'Convierte cada jugada rival en ventaja de cartas constante.',
              ),
            const ComboSynergy(
              cardName: 'Unwinding Clock',
              reason:
                  'Endereza tus artefactos en cada turno rival para multiplicar recursos.',
            ),
            const ComboSynergy(
              cardName: 'Mystic Forge',
              reason:
                  'Convierte la ventaja de maná en robo continuo desde el tope del mazo.',
            ),
          ]
        : isPortuguese
        ? const [
            ComboSynergy(
              cardName: 'Arcane Signet',
              reason:
                  'Acelera mana colorido desde o turno 2 junto à aceleração incolor.',
            ),
            ComboSynergy(
              cardName: 'Unwinding Clock',
              reason: 'Desvira seus artefatos no turno de cada oponente.',
            ),
            ComboSynergy(
              cardName: 'Mystic Forge',
              reason:
                  'Converte mana extra em vantagem contínua do topo do grimório.',
            ),
          ]
        : isJapanese
        ? const [
            ComboSynergy(
              cardName: 'Arcane Signet',
              reason: '無色マナ加速と合わせて2ターン目から色マナを確保できます。',
            ),
            ComboSynergy(
              cardName: 'Unwinding Clock',
              reason: '各対戦相手のターンにアーティファクトをアンタップし続けます。',
            ),
            ComboSynergy(
              cardName: 'Mystic Forge',
              reason: '余剰マナをライブラリートップからの連続展開に変換します。',
            ),
          ]
        : const [
            ComboSynergy(
              cardName: 'Arcane Signet',
              reason:
                  'Fixes colored mana from turn 2 alongside colorless acceleration.',
            ),
            ComboSynergy(
              cardName: 'Unwinding Clock',
              reason:
                  'Untaps your artifacts on every opponent turn to double output.',
            ),
            ComboSynergy(
              cardName: 'Mystic Forge',
              reason:
                  'Converts excess mana into continuous top-deck card advantage.',
            ),
          ];

    final merged = [...ownedSynergies];
    for (final staple in fallbackStaples) {
      if (merged.length >= 3) {
        break;
      }
      if (!merged.any((s) => s.cardName == staple.cardName)) {
        merged.add(staple);
      }
    }

    return CardStrategyAnalysis(
      archetypes: archetypes,
      synergies: merged,
      tacticalTip: isSpanish
          ? (isRamp
                ? 'Prioriza jugar ${item.name} temprano solo si tu mano ya tiene robo o protección.'
                : isRemoval
                ? 'Guarda ${item.name} para cortar la pieza clave de combo o motor del rival.'
                : 'Coordina ${item.name} con aceleración de maná para maximizar su impacto en mesa.')
          : isPortuguese
          ? 'Use ${item.name} no momento certo para maximizar sua vantagem de recursos.'
          : isJapanese
          ? '${item.name}は手札のドローや防御手段と合わせて展開しましょう。'
          : 'Sequence ${item.name} alongside card draw or protection for maximum impact.',
    );
  }

  @override
  Future<DeckStrategyGuide> analyzeDeck({
    required DeckModel deck,
    required String targetLanguage,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final names = deck.entries.map((e) => e.name.toLowerCase()).toSet();
    final isEs = targetLanguage == 'es';
    final isPt = targetLanguage == 'pt';
    final isJa = targetLanguage == 'ja';
    final commander = deck.commanderName ?? deck.title;
    final theme = deck.theme ?? 'Midrange';

    String t(String es, String en, String pt, String ja) =>
        isEs ? es : (isPt ? pt : (isJa ? ja : en));

    final combos = <DeckComboPair>[
      DeckComboPair(
        cardA: 'Sol Ring',
        cardB: 'Arcane Signet',
        inDeck: names.contains('sol ring') && names.contains('arcane signet'),
        effect: t(
          'Acelera +3 manás en turno 1–2 para adelantar tu $commander.',
          'Accelerates +3 mana on turns 1–2 to deploy $commander early.',
          'Acelera +3 de mana nos turnos 1–2 para baixar $commander cedo.',
          '1〜2ターン目に+3マナ加速し、$commanderを早期展開します。',
        ),
      ),
      DeckComboPair(
        cardA: 'Rhystic Study',
        cardB: 'Counterspell',
        inDeck: names.contains('rhystic study') || names.contains('counterspell'),
        effect: t(
          'Motor de robo pasivo mientras proteges tus piezas clave.',
          'Passive card draw engine while holding up protection.',
          'Motor de compra passiva enquanto protege suas peças-chave.',
          'キーカードを守りつつ継続ドローを確保します。',
        ),
      ),
    ];

    return DeckStrategyGuide(
      winCondition: t(
        'Plan $theme: establece recursos en turnos 1–3 y cierra con sinergias alrededor de $commander.',
        '$theme plan: build resources on turns 1–3 and close out around $commander synergies.',
        'Plano $theme: construa recursos nos turnos 1–3 e finalize com sinergias de $commander.',
        '$themeプラン：1〜3ターン目に基盤を整え、$commanderのシナジーで勝利します。',
      ),
      mulliganKeep: t(
        'Busca 2–3 recursos iniciales, 1 acelerador/buscador y al menos 1 interacción temprana.',
        'Keep 2–3 starting resources, 1 ramp/search piece, and at least 1 early interaction.',
        'Mantenha 2–3 recursos iniciais, 1 acelerador/busca e 1 interação inicial.',
        '初手はリソース2〜3枚、初動サーチ/加速1枚、序盤の妨害1枚が基準です。',
      ),
      combos: combos,
      upgradeSuggestions: [
        if (deck.entries.length < 10)
          t(
            'Completa tus metas de recursos e interacción en el Constructor.',
            'Fill out your resource and interaction targets in the Builder.',
            'Complete suas metas de recursos e interação no Construtor.',
            'ビルダーでリソースと妨害の目標枚数を満たしましょう。',
          ),
        t(
          'Revisa cartas compatibles en tus Vitrinas antes de comprar faltantes.',
          'Check compatible cards already in your Showcases before buying.',
          'Verifique cartas compatíveis nas suas Vitrines antes de comprar.',
          '購入前にショーケース内の互換カードを確認しましょう。',
        ),
      ],
    );
  }
}
