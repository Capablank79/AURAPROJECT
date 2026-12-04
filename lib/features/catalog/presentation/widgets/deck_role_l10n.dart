import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/deck_blueprint.dart';

String localizedDeckRole(AppLocalizations l10n, String role) {
  switch (role) {
    case 'commander':
      return l10n.roleCommander;
    case 'land':
      return l10n.roleLand;
    case 'ramp':
      return l10n.roleRamp;
    case 'draw':
      return l10n.roleDraw;
    case 'removal':
      return l10n.roleRemoval;
    case 'synergy':
      return l10n.roleSynergy;
    case 'sideboard':
      return l10n.roleSideboard;
    case 'pokemon':
      return l10n.rolePokemon;
    case 'trainer':
      return l10n.roleTrainer;
    case 'energy':
      return l10n.roleEnergy;
    case 'monster':
      return l10n.roleMonster;
    case 'spell':
      return l10n.roleSpell;
    case 'trap':
      return l10n.roleTrap;
    default:
      return role;
  }
}

String localizedDeckFormat(AppLocalizations l10n, DeckFormatKind kind) {
  switch (kind) {
    case DeckFormatKind.commander100:
      return l10n.deckFormatCommander;
    case DeckFormatKind.classic60:
      return l10n.deckFormatClassic;
    case DeckFormatKind.pokemon60:
      return l10n.deckFormatPokemon;
    case DeckFormatKind.yugioh40:
      return l10n.deckFormatYugioh;
  }
}
