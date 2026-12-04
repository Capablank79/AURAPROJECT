import '../../../core/collections/collection_registry.dart';
import '../../../core/models/deck_model.dart';

enum DeckFormatKind {
  commander100,
  classic60,
  pokemon60,
  yugioh40,
}

class DeckRoleTarget {
  const DeckRoleTarget({required this.role, required this.goal});

  final String role;
  final int goal;
}

class DeckValidationResult {
  const DeckValidationResult.ok() : allowed = true, reasonKey = null;
  const DeckValidationResult.rejected(this.reasonKey) : allowed = false;

  final bool allowed;
  final String? reasonKey;
}

class DeckFormatProfile {
  const DeckFormatProfile({
    required this.kind,
    required this.gameType,
    required this.catalogProvider,
    required this.mainTarget,
    required this.auxTarget,
    required this.copyLimit,
    required this.usesManaCurve,
    required this.usesManaPool,
    required this.roleTargets,
    required this.staplesByRole,
  });

  final DeckFormatKind kind;
  final String gameType;
  final CatalogProvider catalogProvider;
  final int mainTarget;
  final int auxTarget;
  final int copyLimit;
  final bool usesManaCurve;
  final bool usesManaPool;
  final List<DeckRoleTarget> roleTargets;
  final Map<String, List<String>> staplesByRole;
}

abstract final class DeckBlueprintRegistry {
  static const Set<String> _basicLandNames = {
    'plains', 'island', 'swamp', 'mountain', 'forest', 'wastes',
    'llanura', 'isla', 'pantano', 'montana', 'montaña', 'bosque', 'yermos',
    'planicie', 'ilha', 'pântano', 'floresta',
    '平地', '島', '沼', '山', '森', '荒地',
  };

  static const Set<String> _basicEnergyNames = {
    'basic fire energy', 'basic water energy', 'basic grass energy',
    'basic lightning energy', 'basic psychic energy', 'basic fighting energy',
    'basic darkness energy', 'basic metal energy',
    'fire energy', 'water energy', 'grass energy', 'lightning energy',
    'psychic energy', 'fighting energy', 'darkness energy', 'metal energy',
    'energía fuego básica', 'energía agua básica', 'energía planta básica',
    'energía rayo básica', 'energía psíquica básica', 'energía lucha básica',
    'energía oscura básica', 'energía metálica básica',
    'energía fuego', 'energía agua', 'energia fogo', 'energia água',
  };

  static const Set<String> _rampKeywords = {
    'sol ring', 'arcane signet', 'signet', 'talisman', 'fellwar stone',
    'cultivate', 'kodama', 'rampant growth', 'farseek', 'nature\'s lore',
    'birds of paradise', 'llanowar elves', 'elvish mystic', 'mana crypt',
  };

  static const Set<String> _drawKeywords = {
    'rhystic study', 'mystic remora', 'phyrexian arena', 'ponder', 'preordain',
    'brainstorm', 'opt', 'expressive iteration', 'night\'s whisper',
    'professor\'s research', 'iono', 'pot of', 'upstart goblin',
  };

  static const Set<String> _removalKeywords = {
    'swords to plowshares', 'path to exile', 'counterspell', 'negate',
    'fatal push', 'thoughtseize', 'lightning bolt', 'cyclonic rift',
    'beast within', 'generous gift', 'wrath of god', 'farewell',
    'ash blossom', 'infinite impermanence', 'boss\'s orders',
  };

  static DeckFormatKind resolveFormat(String gameType, String? format) {
    final normalized = (format ?? '').trim().toLowerCase();
    if (gameType == 'pokemon' || normalized.contains('pokemon')) {
      return DeckFormatKind.pokemon60;
    }
    if (gameType == 'yugioh' || normalized.contains('yugioh')) {
      return DeckFormatKind.yugioh40;
    }
    if (normalized == 'classic60' ||
        normalized.contains('standard') ||
        normalized.contains('modern') ||
        normalized.contains('pioneer') ||
        normalized.contains('pauper') ||
        normalized.contains('legacy')) {
      return DeckFormatKind.classic60;
    }
    return DeckFormatKind.commander100;
  }

  static DeckFormatProfile profileFor(
    DeckFormatKind kind, {
    String? archetype,
  }) {
    return switch (kind) {
      DeckFormatKind.commander100 => const DeckFormatProfile(
        kind: DeckFormatKind.commander100,
        gameType: 'magic',
        catalogProvider: CatalogProvider.scryfall,
        mainTarget: 100,
        auxTarget: 0,
        copyLimit: 1,
        usesManaCurve: true,
        usesManaPool: true,
        roleTargets: [
          DeckRoleTarget(role: 'commander', goal: 1),
          DeckRoleTarget(role: 'land', goal: 37),
          DeckRoleTarget(role: 'ramp', goal: 10),
          DeckRoleTarget(role: 'draw', goal: 10),
          DeckRoleTarget(role: 'removal', goal: 10),
          DeckRoleTarget(role: 'synergy', goal: 32),
        ],
        staplesByRole: {
          'land': ['Command Tower', 'Exotic Orchard', 'Arcane Lighthouse'],
          'ramp': ['Sol Ring', 'Arcane Signet', 'Fellwar Stone', 'Cultivate'],
          'draw': ['Rhystic Study', 'Mystic Remora', 'Night\'s Whisper'],
          'removal': ['Swords to Plowshares', 'Counterspell', 'Beast Within'],
          'synergy': ['Lightning Greaves', 'Swiftfoot Boots'],
        },
      ),
      DeckFormatKind.classic60 => DeckFormatProfile(
        kind: DeckFormatKind.classic60,
        gameType: 'magic',
        catalogProvider: CatalogProvider.scryfall,
        mainTarget: 60,
        auxTarget: 15,
        copyLimit: 4,
        usesManaCurve: true,
        usesManaPool: true,
        roleTargets: _classicRolesForArchetype(archetype),
        staplesByRole: const {
          'land': ['Mountain', 'Island', 'Plains', 'Swamp', 'Forest'],
          'synergy': ['Monastery Swiftspear', 'Ragavan, Nimble Pilferer'],
          'removal': ['Lightning Bolt', 'Fatal Push', 'Thoughtseize', 'Negate'],
          'draw': ['Consider', 'Expressive Iteration', 'Opt'],
        },
      ),
      DeckFormatKind.pokemon60 => const DeckFormatProfile(
        kind: DeckFormatKind.pokemon60,
        gameType: 'pokemon',
        catalogProvider: CatalogProvider.tcgdex,
        mainTarget: 60,
        auxTarget: 0,
        copyLimit: 4,
        usesManaCurve: false,
        usesManaPool: false,
        roleTargets: [
          DeckRoleTarget(role: 'pokemon', goal: 16),
          DeckRoleTarget(role: 'trainer', goal: 32),
          DeckRoleTarget(role: 'energy', goal: 12),
        ],
        staplesByRole: {
          'pokemon': ['Charizard ex', 'Pidgeot ex', 'Lumineon V'],
          'trainer': ['Rare Candy', 'Ultra Ball', 'Professor\'s Research', 'Iono'],
          'energy': ['Basic Fire Energy', 'Basic Water Energy'],
        },
      ),
      DeckFormatKind.yugioh40 => const DeckFormatProfile(
        kind: DeckFormatKind.yugioh40,
        gameType: 'yugioh',
        catalogProvider: CatalogProvider.ygoprodeck,
        mainTarget: 40,
        auxTarget: 15,
        copyLimit: 3,
        usesManaCurve: false,
        usesManaPool: false,
        roleTargets: [
          DeckRoleTarget(role: 'monster', goal: 20),
          DeckRoleTarget(role: 'spell', goal: 12),
          DeckRoleTarget(role: 'trap', goal: 8),
        ],
        staplesByRole: {
          'monster': ['Ash Blossom & Joyous Spring', 'Effect Veiler'],
          'spell': ['Called by the Grave', 'Pot of Prosperity'],
          'trap': ['Infinite Impermanence', 'Solemn Judgment'],
        },
      ),
    };
  }

  static List<DeckRoleTarget> _classicRolesForArchetype(String? archetype) {
    final arch = (archetype ?? '').trim().toLowerCase();
    if (arch.contains('aggro')) {
      return const [
        DeckRoleTarget(role: 'land', goal: 20),
        DeckRoleTarget(role: 'synergy', goal: 24),
        DeckRoleTarget(role: 'removal', goal: 16),
      ];
    }
    if (arch.contains('control')) {
      return const [
        DeckRoleTarget(role: 'land', goal: 26),
        DeckRoleTarget(role: 'removal', goal: 24),
        DeckRoleTarget(role: 'draw', goal: 10),
      ];
    }
    if (arch.contains('combo')) {
      return const [
        DeckRoleTarget(role: 'land', goal: 22),
        DeckRoleTarget(role: 'synergy', goal: 16),
        DeckRoleTarget(role: 'draw', goal: 14),
        DeckRoleTarget(role: 'removal', goal: 8),
      ];
    }
    // Midrange default
    return const [
      DeckRoleTarget(role: 'land', goal: 24),
      DeckRoleTarget(role: 'synergy', goal: 20),
      DeckRoleTarget(role: 'removal', goal: 16),
    ];
  }

  static bool isBasicResource(String cardName, DeckFormatKind format) {
    if (format == DeckFormatKind.yugioh40) {
      return false;
    }
    final normalized = cardName.trim().toLowerCase();
    return _basicLandNames.contains(normalized) ||
        _basicEnergyNames.contains(normalized);
  }

  static String inferRole(String cardName, DeckFormatKind format) {
    final lower = cardName.trim().toLowerCase();
    if (format == DeckFormatKind.pokemon60) {
      if (_basicEnergyNames.contains(lower) || lower.contains('energy') || lower.contains('energía') || lower.contains('energia')) {
        return 'energy';
      }
      if (lower.contains('ball') || lower.contains('candy') || lower.contains('research') || lower.contains('iono') || lower.contains('orders')) {
        return 'trainer';
      }
      return 'pokemon';
    }
    if (format == DeckFormatKind.yugioh40) {
      if (lower.contains('impermanence') || lower.contains('solemn') || lower.contains('trap')) {
        return 'trap';
      }
      if (lower.contains('pot of') || lower.contains('fusion') || lower.contains('called by')) {
        return 'spell';
      }
      return 'monster';
    }
    if (_basicLandNames.contains(lower) ||
        lower.contains('command tower') ||
        lower.contains('torre de mando') ||
        lower.contains('land')) {
      return 'land';
    }
    for (final kw in _rampKeywords) {
      if (lower.contains(kw)) return 'ramp';
    }
    for (final kw in _drawKeywords) {
      if (lower.contains(kw)) return 'draw';
    }
    for (final kw in _removalKeywords) {
      if (lower.contains(kw)) return 'removal';
    }
    return 'synergy';
  }

  static DeckValidationResult canAddCard(
    DeckModel deck,
    String cardName, {
    bool isSideboard = false,
    String? role,
  }) {
    final format = resolveFormat(deck.gameType, deck.format);
    final profile = profileFor(format, archetype: deck.theme);

    if (isSideboard) {
      if (profile.auxTarget <= 0 || deck.sideboardCount >= profile.auxTarget) {
        return const DeckValidationResult.rejected('deckZoneFull');
      }
    } else if (deck.mainboardCount >= profile.mainTarget) {
      return const DeckValidationResult.rejected('deckZoneFull');
    }

    if (!isBasicResource(cardName, format)) {
      final normalized = cardName.trim().toLowerCase();
      final totalCopies = deck.entries
          .where((e) => e.name.trim().toLowerCase() == normalized)
          .fold<int>(0, (sum, e) => sum + e.quantity);
      if (totalCopies >= profile.copyLimit) {
        return const DeckValidationResult.rejected('deckCopyLimitReached');
      }
    }
    return const DeckValidationResult.ok();
  }
}
