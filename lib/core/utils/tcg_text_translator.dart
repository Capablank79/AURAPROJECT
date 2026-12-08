/// Helper for preserving TCG symbols/formatting around on-device ML Kit
/// translation and normalizing card-game terminology.
abstract final class TcgTextTranslator {
  static final RegExp _tokenPattern = RegExp(r'\{[^}]+\}|\[[^\]]+\]');

  static ({String primary, String? secondary}) splitDisplayCardName({
    required String name,
    Map<String, dynamic>? metadata,
    required String langCode,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || langCode == 'en') {
      return (primary: name, secondary: null);
    }
    final printed =
        (metadata?['printedName'] ?? metadata?['printed_name'])
            ?.toString()
            .trim();
    if (printed != null &&
        printed.isNotEmpty &&
        printed.toLowerCase() != trimmed.toLowerCase()) {
      return (primary: printed, secondary: trimmed);
    }
    final translated = translateCardName(trimmed, langCode);
    if (translated != null &&
        translated.toLowerCase() != trimmed.toLowerCase()) {
      return (primary: translated, secondary: trimmed);
    }
    return (primary: name, secondary: null);
  }

  /// Returns a localized display name (`"Traducido (Original)"`) when the app
  /// language is not English and either `metadata['printedName']` or the offline
  /// dictionary provides a translation.
  static String displayCardName({
    required String name,
    Map<String, dynamic>? metadata,
    required String langCode,
  }) {
    final parts = splitDisplayCardName(
      name: name,
      metadata: metadata,
      langCode: langCode,
    );
    return parts.secondary == null
        ? parts.primary
        : '${parts.primary} (${parts.secondary})';
  }

  /// Translates common Magic token/card names offline when Scryfall has no
  /// localized `printed_name`. Returns `null` if no translation applies.
  static String? translateCardName(String name, String targetLangCode) {
    if (targetLangCode != 'es' && targetLangCode != 'pt') {
      return null;
    }
    final key = name.trim().toLowerCase();
    final dict = targetLangCode == 'es' ? _esNameDict : _ptNameDict;
    return dict[key];
  }

  /// Localizes Scryfall rarity values (`common`, `uncommon`, `rare`, `mythic`, etc.).
  static String translateRarity(String rarity, String targetLangCode) {
    final key = rarity.trim().toLowerCase();
    if (key.isEmpty || targetLangCode == 'en') return rarity;
    if (targetLangCode == 'es') {
      return const {
            'common': 'Común',
            'uncommon': 'Infrecuente',
            'rare': 'Rara',
            'mythic': 'Mítica',
            'special': 'Especial',
            'bonus': 'Extra',
          }[key] ??
          rarity;
    }
    if (targetLangCode == 'pt') {
      return const {
            'common': 'Comum',
            'uncommon': 'Incomum',
            'rare': 'Rara',
            'mythic': 'Mítica',
            'special': 'Especial',
            'bonus': 'Bônus',
          }[key] ??
          rarity;
    }
    return rarity;
  }

  /// Localizes Magic card type lines (`Instant`, `Creature — Human Soldier`, etc.).
  static String translateCardType(
    String typeLine,
    String targetLangCode, {
    String? printedType,
  }) {
    if (targetLangCode == 'en') return typeLine;
    final printed = printedType?.trim();
    if (printed != null && printed.isNotEmpty && printed != 'null') {
      return printed;
    }
    if (targetLangCode != 'es' && targetLangCode != 'pt') return typeLine;
    final dict = targetLangCode == 'es' ? _esTypeDict : _ptTypeDict;
    return typeLine.splitMapJoin(
      RegExp(r'[A-Za-z]+'),
      onMatch: (m) {
        final word = m.group(0)!;
        return dict[word.toLowerCase()] ?? word;
      },
    );
  }

  static const Map<String, String> _esTypeDict = {
    'legendary': 'Legendario',
    'basic': 'Básica',
    'snow': 'Nevado',
    'world': 'Mundo',
    'tribal': 'Estirpe',
    'kindred': 'Estirpe',
    'token': 'Ficha',
    'artifact': 'Artefacto',
    'creature': 'Criatura',
    'enchantment': 'Encantamiento',
    'instant': 'Instantáneo',
    'land': 'Tierra',
    'planeswalker': 'Planeswalker',
    'sorcery': 'Conjuro',
    'battle': 'Batalla',
    'equipment': 'Equipo',
    'aura': 'Aura',
    'vehicle': 'Vehículo',
    'saga': 'Saga',
    'plains': 'Llanura',
    'island': 'Isla',
    'swamp': 'Pantano',
    'mountain': 'Montaña',
    'forest': 'Bosque',
    'human': 'Humano',
    'soldier': 'Soldado',
    'elf': 'Elfo',
    'goblin': 'Trasgo',
    'zombie': 'Zombi',
    'dragon': 'Dragón',
    'angel': 'Ángel',
    'wizard': 'Hechicero',
    'warrior': 'Guerrero',
    'spirit': 'Espíritu',
    'beast': 'Bestia',
    'vampire': 'Vampiro',
    'knight': 'Caballero',
    'demon': 'Demonio',
    'cleric': 'Clérigo',
    'rogue': 'Bribón',
    'druid': 'Druida',
    'shaman': 'Chamán',
    'merfolk': 'Tritón',
    'construct': 'Constructo',
    'thopter': 'Tóptero',
    'treasure': 'Tesoro',
    'food': 'Comida',
    'clue': 'Pista',
  };

  static const Map<String, String> _ptTypeDict = {
    'legendary': 'Lendário',
    'basic': 'Básica',
    'snow': 'Nevada',
    'token': 'Ficha',
    'artifact': 'Artefato',
    'creature': 'Criatura',
    'enchantment': 'Encantamento',
    'instant': 'Mágica Instantânea',
    'land': 'Terreno',
    'planeswalker': 'Planeswalker',
    'sorcery': 'Feitiço',
    'battle': 'Batalha',
    'equipment': 'Equipamento',
    'vehicle': 'Veículo',
  };

  static const Map<String, String> _esNameDict = {
    'plains': 'Llanura',
    'island': 'Isla',
    'swamp': 'Pantano',
    'mountain': 'Montaña',
    'forest': 'Bosque',
    'wastes': 'Yermos',
    'sol ring': 'Anillo solar',
    'arcane signet': 'Sello arcano',
    'command tower': 'Torre de mando',
    'lightning bolt': 'Relámpago',
    'counterspell': 'Contrahechizo',
    'swords to plowshares': 'Espadas en guadañas',
    'path to exile': 'Camino al exilio',
    'rhystic study': 'Estudio rístico',
    'cultivate': 'Cultivar',
    'dark ritual': 'Ritual oscuro',
    'llanowar elves': 'Elfos de Llanowar',
    'birds of paradise': 'Aves del paraíso',
    'wrath of god': 'Ira de Dios',
    'bird': 'Ave',
    'soldier': 'Soldado',
    'zombie': 'Zombi',
    'goblin': 'Trasgo',
    'elf': 'Elfo',
    'elf warrior': 'Guerrero elfo',
    'spirit': 'Espíritu',
    'angel': 'Ángel',
    'dragon': 'Dragón',
    'treasure': 'Tesoro',
    'food': 'Comida',
    'clue': 'Pista',
    'blood': 'Sangre',
    'saproling': 'Saprolín',
    'vampire': 'Vampiro',
    'knight': 'Caballero',
    'beast': 'Bestia',
    'human': 'Humano',
    'human soldier': 'Soldado humano',
    'wizard': 'Hechicero',
    'warrior': 'Guerrero',
    'cat': 'Gato',
    'dog': 'Perro',
    'wolf': 'Lobo',
    'bear': 'Oso',
    'thopter': 'Tóptero',
    'construct': 'Constructo',
    'demon': 'Demonio',
    'snake': 'Serpiente',
    'insect': 'Insecto',
    'spider': 'Araña',
    'merfolk': 'Tritón',
    'monk': 'Monje',
    'rat': 'Rata',
    'bat': 'Murciélago',
    'illusion': 'Ilusión',
    'copy': 'Copia',
    'squirrel': 'Ardilla',
    'plant': 'Planta',
    'sheep': 'Oveja',
    'boar': 'Jabalí',
    'elephant': 'Elefante',
    'wurm': 'Sierpe',
    'hydra': 'Hidra',
    'sphinx': 'Esfinge',
    'kraken': 'Kraken',
    'eldrazi': 'Eldrazi',
    'eldrazi spawn': 'Engendro eldrazi',
    'eldrazi scion': 'Vástago eldrazi',
    'phyrexian': 'Pirexiano',
    'incubate': 'Incubar',
    'map': 'Mapa',
    'powerstone': 'Piedra de poder',
    'shard': 'Fragmento',
  };

  static const Map<String, String> _ptNameDict = {
    'plains': 'Planície',
    'island': 'Ilha',
    'swamp': 'Pântano',
    'mountain': 'Montanha',
    'forest': 'Floresta',
    'wastes': 'Ermos',
    'sol ring': 'Anel Solar',
    'arcane signet': 'Sinete Arcano',
    'command tower': 'Torre de Comando',
    'lightning bolt': 'Raio',
    'counterspell': 'Contramágica',
    'swords to plowshares': 'Espadas em Arados',
    'bird': 'Ave',
    'soldier': 'Soldado',
    'zombie': 'Zumbi',
    'goblin': 'Goblin',
    'elf': 'Elfo',
    'spirit': 'Espírito',
    'angel': 'Anjo',
    'dragon': 'Dragão',
    'treasure': 'Tesouro',
    'food': 'Comida',
    'clue': 'Pista',
    'blood': 'Sangue',
    'saproling': 'Saprófita',
    'vampire': 'Vampiro',
    'knight': 'Cavaleiro',
    'beast': 'Fera',
    'human': 'Humano',
    'wizard': 'Mago',
    'warrior': 'Guerreiro',
    'cat': 'Gato',
    'dog': 'Cachorro',
    'wolf': 'Lobo',
    'bear': 'Urso',
    'thopter': 'Tóptero',
    'construct': 'Constructo',
    'demon': 'Demônio',
    'snake': 'Cobra',
    'insect': 'Inseto',
    'spider': 'Aranha',
    'rat': 'Rato',
    'bat': 'Morcego',
    'illusion': 'Ilusão',
    'copy': 'Cópia',
    'squirrel': 'Esquilo',
    'plant': 'Planta',
  };

  /// Replaces TCG symbols like `{T}`, `{C}`, `{2}`, `[P]` with numeric
  /// placeholders so ML Kit does not mangle or translate them.
  static ({String masked, List<String> tokens}) maskTokens(String input) {
    final tokens = <String>[];
    final masked = input.replaceAllMapped(_tokenPattern, (match) {
      final index = tokens.length;
      tokens.add(match.group(0)!);
      return '<<$index>>';
    });
    return (masked: masked, tokens: tokens);
  }

  /// Restores previously masked TCG symbols into the translated text.
  static String unmaskTokens(String translated, List<String> tokens) {
    var result = translated;
    for (var i = 0; i < tokens.length; i++) {
      // ML Kit may insert spaces inside/around <<0>>.
      result = result.replaceAll(
        RegExp('<<\\s*$i\\s*>>'),
        tokens[i],
      );
    }
    return result;
  }

  /// Fixes literal machine-translation mistakes in TCG rules text.
  static String postProcess(String text, String targetLangCode) {
    if (targetLangCode == 'es') {
      return _applyReplacements(text, _esPostRules);
    }
    if (targetLangCode == 'pt') {
      return _applyReplacements(text, _ptPostRules);
    }
    return text;
  }

  /// Lightweight offline dictionary fallback when ML Kit models are unavailable
  /// or not yet downloaded. Returns `null` if no meaningful translation was made.
  static String? fallbackTranslate(String text, String targetLangCode) {
    if (targetLangCode != 'es' && targetLangCode != 'pt') {
      return null;
    }
    final rules = targetLangCode == 'es' ? _esFallbackRules : _ptFallbackRules;
    final lines = text.split('\n');
    final translatedLines = <String>[];
    var changed = false;

    for (final line in lines) {
      var current = line;
      for (final (pattern, replacement) in rules) {
        final next = current.replaceAll(pattern, replacement);
        if (next != current) {
          changed = true;
          current = next;
        }
      }
      translatedLines.add(current);
    }

    if (!changed) {
      return null;
    }
    return translatedLines.join('\n');
  }

  static String _applyReplacements(
    String input,
    List<(RegExp, String)> rules,
  ) {
    var result = input;
    for (final (pattern, replacement) in rules) {
      result = result.replaceAll(pattern, replacement);
    }
    return result;
  }

  static final List<(RegExp, String)> _esPostRules = [
    (RegExp(r'\blibrer[ií]a\b', caseSensitive: false), 'biblioteca'),
    (RegExp(r'\bdeshacer\b', caseSensitive: false), 'enderezar'),
    (RegExp(r'\btocar\b', caseSensitive: false), 'girar'),
    (RegExp(r'\btoque\b', caseSensitive: false), 'gire'),
    (RegExp(r'\baprovechar\b', caseSensitive: false), 'girar'),
    (RegExp(r'\bpiscina de man[aá]\b', caseSensitive: false), 'reserva de maná'),
    (RegExp(r'\bgrupo de man[aá]\b', caseSensitive: false), 'reserva de maná'),
    (RegExp(r'\bcartas de premio\b', caseSensitive: false), 'cartas de Premio'),
    (RegExp(r'\bpila de descarte\b', caseSensitive: false), 'pila de descartes'),
    (RegExp(r'\bnoqueado\b', caseSensitive: false), 'Fuera de Combate'),
    (RegExp(r'\bprimer golpe\b', caseSensitive: false), 'daño primero'),
    (RegExp(r'\bdoble golpe\b', caseSensitive: false), 'daño doble'),
    (RegExp(r'\benlace de vida\b', caseSensitive: false), 'vínculo vital'),
    (RegExp(r'\btoque de muerte\b', caseSensitive: false), 'toque mortal'),
    (RegExp(r'\bpisotear\b', caseSensitive: false), 'arrollar'),
  ];

  static final List<(RegExp, String)> _ptPostRules = [
    (RegExp(r'\blivraria\b', caseSensitive: false), 'grimório'),
    (RegExp(r'\bbiblioteca\b', caseSensitive: false), 'grimório'),
    (RegExp(r'\bdesfazer\b', caseSensitive: false), 'desvirar'),
    (RegExp(r'\btocar\b', caseSensitive: false), 'virar'),
    (RegExp(r'\bpiscina de mana\b', caseSensitive: false), 'reserva de mana'),
    (RegExp(r'\bprimeiro ataque\b', caseSensitive: false), 'iniciativa'),
    (RegExp(r'\bataque duplo\b', caseSensitive: false), 'golpe duplo'),
    (RegExp(r'\batropelar\b', caseSensitive: false), 'atropelar'),
  ];

  static final List<(RegExp, String)> _esFallbackRules = [
    (RegExp(r'\bEnters the battlefield tapped\b', caseSensitive: false), 'Entra al campo de batalla girado'),
    (RegExp(r'\bEnters the battlefield\b', caseSensitive: false), 'Entra al campo de batalla'),
    (RegExp(r'\bSearch your library for\b', caseSensitive: false), 'Busca en tu biblioteca'),
    (RegExp(r'\bShuffle your library\b', caseSensitive: false), 'Baraja tu biblioteca'),
    (RegExp(r'\bDraw a card\b', caseSensitive: false), 'Roba una carta'),
    (RegExp(r'\bDraw two cards\b', caseSensitive: false), 'Roba dos cartas'),
    (RegExp(r'\bDraw (\d+) cards\b', caseSensitive: false), 'Roba \$1 cartas'),
    (RegExp(r'\bDiscard a card\b', caseSensitive: false), 'Descarta una carta'),
    (RegExp(r'\bDiscard your hand\b', caseSensitive: false), 'Descarta tu mano'),
    (RegExp(r'\bDestroy target\b', caseSensitive: false), 'Destruye el objetivo'),
    (RegExp(r'\bExile target\b', caseSensitive: false), 'Exilia el objetivo'),
    (RegExp(r'\bCounter target spell\b', caseSensitive: false), 'Contrarresta el hechizo objetivo'),
    (RegExp(r'\bYou gain (\d+) life\b', caseSensitive: false), 'Ganas \$1 vidas'),
    (RegExp(r'\bdeals (\d+) damage to\b', caseSensitive: false), 'hace \$1 puntos de daño a'),
    (RegExp(r'\bFirst strike\b', caseSensitive: false), 'Daño primero'),
    (RegExp(r'\bDouble strike\b', caseSensitive: false), 'Daño doble'),
    (RegExp(r'\bDeathtouch\b', caseSensitive: false), 'Toque mortal'),
    (RegExp(r'\bLifelink\b', caseSensitive: false), 'Vínculo vital'),
    (RegExp(r'\bVigilance\b', caseSensitive: false), 'Vigilancia'),
    (RegExp(r'\bFlying\b', caseSensitive: false), 'Vuela'),
    (RegExp(r'\bTrample\b', caseSensitive: false), 'Arrollar'),
    (RegExp(r'\bHaste\b', caseSensitive: false), 'Prisa'),
    (RegExp(r'\bHexproof\b', caseSensitive: false), 'Antimaleficio'),
    (RegExp(r'\bMenace\b', caseSensitive: false), 'Amenaza'),
    (RegExp(r'\bReach\b', caseSensitive: false), 'Alcance'),
    (RegExp(r'\bDefender\b', caseSensitive: false), 'Defensor'),
    (RegExp(r'\bAdd\b', caseSensitive: false), 'Agrega'),
    (RegExp(r'\bUntap\b', caseSensitive: false), 'Endereza'),
    (RegExp(r'\bTap\b', caseSensitive: false), 'Gira'),
    (RegExp(r'\buntil end of turn\b', caseSensitive: false), 'hasta el final del turno'),
    (RegExp(r'\bat the beginning of your upkeep\b', caseSensitive: false), 'al comienzo de tu mantenimiento'),
    (RegExp(r'\byour graveyard\b', caseSensitive: false), 'tu cementerio'),
    (RegExp(r'\byour hand\b', caseSensitive: false), 'tu mano'),
    (RegExp(r'\byour library\b', caseSensitive: false), 'tu biblioteca'),
    (RegExp(r'\bActive Pok[eé]mon\b', caseSensitive: false), 'Pokémon Activo'),
    (RegExp(r'\bBenched Pok[eé]mon\b', caseSensitive: false), 'Pokémon en Banca'),
    (RegExp(r'\bdiscard pile\b', caseSensitive: false), 'pila de descartes'),
    (RegExp(r'\bPrize card\b', caseSensitive: false), 'carta de Premio'),
  ];

  static final List<(RegExp, String)> _ptFallbackRules = [
    (RegExp(r'\bEnters the battlefield tapped\b', caseSensitive: false), 'Entra no campo de batalha virado'),
    (RegExp(r'\bEnters the battlefield\b', caseSensitive: false), 'Entra no campo de batalha'),
    (RegExp(r'\bSearch your library for\b', caseSensitive: false), 'Procure em seu grimório'),
    (RegExp(r'\bShuffle your library\b', caseSensitive: false), 'Embaralhe seu grimório'),
    (RegExp(r'\bDraw a card\b', caseSensitive: false), 'Compre um card'),
    (RegExp(r'\bDraw two cards\b', caseSensitive: false), 'Compre dois cards'),
    (RegExp(r'\bFirst strike\b', caseSensitive: false), 'Iniciativa'),
    (RegExp(r'\bDouble strike\b', caseSensitive: false), 'Golpe duplo'),
    (RegExp(r'\bDeathtouch\b', caseSensitive: false), 'Toque mortífero'),
    (RegExp(r'\bLifelink\b', caseSensitive: false), 'Vínculo com a vida'),
    (RegExp(r'\bVigilance\b', caseSensitive: false), 'Vigilância'),
    (RegExp(r'\bFlying\b', caseSensitive: false), 'Voar'),
    (RegExp(r'\bTrample\b', caseSensitive: false), 'Atropelar'),
    (RegExp(r'\bHaste\b', caseSensitive: false), 'Ímpeto'),
    (RegExp(r'\bAdd\b', caseSensitive: false), 'Adicione'),
    (RegExp(r'\bUntap\b', caseSensitive: false), 'Desvire'),
    (RegExp(r'\bTap\b', caseSensitive: false), 'Vire'),
    (RegExp(r'\buntil end of turn\b', caseSensitive: false), 'até o final do turno'),
  ];
}
