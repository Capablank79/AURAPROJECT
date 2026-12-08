import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('ja'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'AuraDeck'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu colección merece su propio aura'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza, exhibe y comparte cartas y objetos de colección en una vitrina diseñada para ti.'**
  String get welcomeSubtitle;

  /// No description provided for @selectLanguage.
  ///
  /// In es, this message translates to:
  /// **'ELIGE TU IDIOMA'**
  String get selectLanguage;

  /// No description provided for @languageSpanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageEnglish.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePortuguese.
  ///
  /// In es, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// No description provided for @languageJapanese.
  ///
  /// In es, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @beginButton.
  ///
  /// In es, this message translates to:
  /// **'Comenzar'**
  String get beginButton;

  /// No description provided for @continueButton.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get continueButton;

  /// No description provided for @backButton.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get backButton;

  /// No description provided for @chooseCollectionTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué vas a coleccionar?'**
  String get chooseCollectionTitle;

  /// No description provided for @chooseCollectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una colección para preparar tu primera vitrina gratuita.'**
  String get chooseCollectionSubtitle;

  /// No description provided for @chooseFamilySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige primero la familia. Podrás crear más vitrinas después.'**
  String get chooseFamilySubtitle;

  /// No description provided for @familyCardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Cartas coleccionables'**
  String get familyCardsTitle;

  /// No description provided for @familyCardsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Magic, Pokémon, Yu-Gi-Oh!, One Piece, Lorcana, Naruto y cualquier juego de cartas.'**
  String get familyCardsSubtitle;

  /// No description provided for @familyObjectsTitle.
  ///
  /// In es, this message translates to:
  /// **'Colección de objetos'**
  String get familyObjectsTitle;

  /// No description provided for @familyObjectsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Figuras, cómics, videojuegos retro, estatuas y piezas físicas.'**
  String get familyObjectsSubtitle;

  /// No description provided for @chooseCardGameTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué juego de cartas?'**
  String get chooseCardGameTitle;

  /// No description provided for @chooseCardGameSubtitle.
  ///
  /// In es, this message translates to:
  /// **'La búsqueda y el escáner se activan automáticamente en los juegos con catálogo disponible.'**
  String get chooseCardGameSubtitle;

  /// No description provided for @chooseObjectTypeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tipo de objetos?'**
  String get chooseObjectTypeTitle;

  /// No description provided for @chooseObjectTypeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda fotos ligeras y nítidas de tus piezas sin ocupar de más en tu teléfono.'**
  String get chooseObjectTypeSubtitle;

  /// No description provided for @selectCardGameLabel.
  ///
  /// In es, this message translates to:
  /// **'Juego de cartas'**
  String get selectCardGameLabel;

  /// No description provided for @selectObjectTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de colección'**
  String get selectObjectTypeLabel;

  /// No description provided for @filterGamesHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar juego…'**
  String get filterGamesHint;

  /// No description provided for @gameMagic.
  ///
  /// In es, this message translates to:
  /// **'Magic: The Gathering'**
  String get gameMagic;

  /// No description provided for @gamePokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon TCG'**
  String get gamePokemon;

  /// No description provided for @gameYugioh.
  ///
  /// In es, this message translates to:
  /// **'Yu-Gi-Oh!'**
  String get gameYugioh;

  /// No description provided for @gameOnePiece.
  ///
  /// In es, this message translates to:
  /// **'One Piece Card Game'**
  String get gameOnePiece;

  /// No description provided for @gameLorcana.
  ///
  /// In es, this message translates to:
  /// **'Disney Lorcana'**
  String get gameLorcana;

  /// No description provided for @gameDigimon.
  ///
  /// In es, this message translates to:
  /// **'Digimon Card Game'**
  String get gameDigimon;

  /// No description provided for @gameDragonBall.
  ///
  /// In es, this message translates to:
  /// **'Dragon Ball Super Card Game'**
  String get gameDragonBall;

  /// No description provided for @gameStarWars.
  ///
  /// In es, this message translates to:
  /// **'Star Wars: Unlimited'**
  String get gameStarWars;

  /// No description provided for @gameFleshAndBlood.
  ///
  /// In es, this message translates to:
  /// **'Flesh and Blood'**
  String get gameFleshAndBlood;

  /// No description provided for @gameNaruto.
  ///
  /// In es, this message translates to:
  /// **'Naruto (Kayou / CCG)'**
  String get gameNaruto;

  /// No description provided for @gameOtherCard.
  ///
  /// In es, this message translates to:
  /// **'Otro juego de cartas…'**
  String get gameOtherCard;

  /// No description provided for @objectFigures.
  ///
  /// In es, this message translates to:
  /// **'Figuras y estatuas'**
  String get objectFigures;

  /// No description provided for @objectComics.
  ///
  /// In es, this message translates to:
  /// **'Cómics y manga'**
  String get objectComics;

  /// No description provided for @objectRetroGames.
  ///
  /// In es, this message translates to:
  /// **'Videojuegos y consolas'**
  String get objectRetroGames;

  /// No description provided for @objectOther.
  ///
  /// In es, this message translates to:
  /// **'Otro tipo de colección…'**
  String get objectOther;

  /// No description provided for @customCollectionNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la colección'**
  String get customCollectionNameLabel;

  /// No description provided for @customCollectionNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Mitos y Leyendas, cartas deportivas…'**
  String get customCollectionNameHint;

  /// No description provided for @capabilitySearchBadge.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda'**
  String get capabilitySearchBadge;

  /// No description provided for @capabilityScannerBadge.
  ///
  /// In es, this message translates to:
  /// **'Escáner'**
  String get capabilityScannerBadge;

  /// No description provided for @capabilityManualOnlyBadge.
  ///
  /// In es, this message translates to:
  /// **'Solo manual'**
  String get capabilityManualOnlyBadge;

  /// No description provided for @nameYourShowcaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Dale nombre a tu vitrina'**
  String get nameYourShowcaseTitle;

  /// No description provided for @changeSelectionButton.
  ///
  /// In es, this message translates to:
  /// **'Cambiar'**
  String get changeSelectionButton;

  /// No description provided for @showcaseIncludesTitle.
  ///
  /// In es, this message translates to:
  /// **'ESTA VITRINA INCLUYE'**
  String get showcaseIncludesTitle;

  /// No description provided for @includesCatalogSearch.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda en catálogo oficial de {collection}'**
  String includesCatalogSearch(String collection);

  /// No description provided for @includesCameraScanner.
  ///
  /// In es, this message translates to:
  /// **'Escáner de cartas con cámara y lectura local'**
  String get includesCameraScanner;

  /// No description provided for @includesManualWebp.
  ///
  /// In es, this message translates to:
  /// **'Fotos optimizadas + lectura automática del título desde tu cámara'**
  String get includesManualWebp;

  /// No description provided for @includesSingleCollectionRule.
  ///
  /// In es, this message translates to:
  /// **'Exclusiva para piezas de {collection} (sin mezclas)'**
  String includesSingleCollectionRule(String collection);

  /// No description provided for @namedCollectionSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Mi vitrina de {collection}'**
  String namedCollectionSuggestion(String collection);

  /// No description provided for @firstBinderNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de tu vitrina'**
  String get firstBinderNameLabel;

  /// No description provided for @firstBinderNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Mi colección principal'**
  String get firstBinderNameHint;

  /// No description provided for @pokemonBinderSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Mi colección Pokémon'**
  String get pokemonBinderSuggestion;

  /// No description provided for @magicBinderSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Mi colección de Magic'**
  String get magicBinderSuggestion;

  /// No description provided for @customBinderSuggestion.
  ///
  /// In es, this message translates to:
  /// **'Mi vitrina personal'**
  String get customBinderSuggestion;

  /// No description provided for @createFreeBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Crear mi vitrina gratis'**
  String get createFreeBinderButton;

  /// No description provided for @freeBinderCapacityHint.
  ///
  /// In es, this message translates to:
  /// **'360 espacios · cuadrícula 2×2 · gratis'**
  String get freeBinderCapacityHint;

  /// No description provided for @categoryPokemonDescription.
  ///
  /// In es, this message translates to:
  /// **'Cartas y expansiones de Pokémon TCG.'**
  String get categoryPokemonDescription;

  /// No description provided for @categoryMagicDescription.
  ///
  /// In es, this message translates to:
  /// **'Cartas y ediciones de Magic: The Gathering.'**
  String get categoryMagicDescription;

  /// No description provided for @categoryCustomDescription.
  ///
  /// In es, this message translates to:
  /// **'Figuras, cómics, videojuegos, piezas retro y más.'**
  String get categoryCustomDescription;

  /// No description provided for @selectCategorySemantic.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar {category}'**
  String selectCategorySemantic(String category);

  /// No description provided for @auraLogoDescription.
  ///
  /// In es, this message translates to:
  /// **'Isotipo dorado y halo cromático de AuraDeck'**
  String get auraLogoDescription;

  /// No description provided for @navShowcases.
  ///
  /// In es, this message translates to:
  /// **'Mis vitrinas'**
  String get navShowcases;

  /// No description provided for @navSearchCollection.
  ///
  /// In es, this message translates to:
  /// **'Buscar en mis vitrinas'**
  String get navSearchCollection;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @auraProBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Aura Pro'**
  String get auraProBannerTitle;

  /// No description provided for @auraProBannerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Vitrinas ilimitadas y formato Master Set XL'**
  String get auraProBannerSubtitle;

  /// No description provided for @searchMyShowcasesLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar en tus vitrinas'**
  String get searchMyShowcasesLabel;

  /// No description provided for @searchMyShowcasesHint.
  ///
  /// In es, this message translates to:
  /// **'Filtra por nombre de carta u objeto guardado'**
  String get searchMyShowcasesHint;

  /// No description provided for @noStoredItemsFound.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay piezas guardadas que coincidan.'**
  String get noStoredItemsFound;

  /// No description provided for @yourCollection.
  ///
  /// In es, this message translates to:
  /// **'Tus vitrinas'**
  String get yourCollection;

  /// No description provided for @collectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cada pieza tiene una historia. Dale su lugar.'**
  String get collectionSubtitle;

  /// No description provided for @binderSummary.
  ///
  /// In es, this message translates to:
  /// **'{grid} · {slots} espacios'**
  String binderSummary(String grid, int slots);

  /// No description provided for @emptySlot.
  ///
  /// In es, this message translates to:
  /// **'Espacio vacío {number}'**
  String emptySlot(int number);

  /// No description provided for @addBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Nueva vitrina'**
  String get addBinderButton;

  /// No description provided for @chooseFirstCollectionButton.
  ///
  /// In es, this message translates to:
  /// **'Crear mi primera colección'**
  String get chooseFirstCollectionButton;

  /// No description provided for @emptyCollectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu vitrina comienza aquí'**
  String get emptyCollectionTitle;

  /// No description provided for @emptyCollectionMessage.
  ///
  /// In es, this message translates to:
  /// **'Elige qué coleccionar y crea gratis tu primera vitrina de 360 espacios.'**
  String get emptyCollectionMessage;

  /// No description provided for @changeLanguage.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get changeLanguage;

  /// No description provided for @createBinderTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear nueva vitrina'**
  String get createBinderTitle;

  /// No description provided for @binderTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la vitrina'**
  String get binderTitleLabel;

  /// No description provided for @categoryLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get categoryLabel;

  /// No description provided for @categoryPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get categoryPokemon;

  /// No description provided for @categoryMagic.
  ///
  /// In es, this message translates to:
  /// **'Magic'**
  String get categoryMagic;

  /// No description provided for @categoryCustom.
  ///
  /// In es, this message translates to:
  /// **'Objetos físicos'**
  String get categoryCustom;

  /// No description provided for @publicBinderLabel.
  ///
  /// In es, this message translates to:
  /// **'Vitrina pública'**
  String get publicBinderLabel;

  /// No description provided for @publicBinderHint.
  ///
  /// In es, this message translates to:
  /// **'Permite verla mediante un enlace de solo lectura.'**
  String get publicBinderHint;

  /// No description provided for @createButton.
  ///
  /// In es, this message translates to:
  /// **'Crear vitrina'**
  String get createButton;

  /// No description provided for @createBinderError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos crear la vitrina. Revisa los datos e inténtalo de nuevo.'**
  String get createBinderError;

  /// No description provided for @freeTierLimitTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu vitrina gratuita ya está en uso'**
  String get freeTierLimitTitle;

  /// No description provided for @freeTierLimitMessage.
  ///
  /// In es, this message translates to:
  /// **'El plan gratuito incluye una vitrina de 360 espacios. Una vitrina adicional requiere Aura Pro o un crédito de carpeta.'**
  String get freeTierLimitMessage;

  /// No description provided for @notNowButton.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get notNowButton;

  /// No description provided for @viewAuraProButton.
  ///
  /// In es, this message translates to:
  /// **'Ver opciones Aura Pro'**
  String get viewAuraProButton;

  /// No description provided for @occupiedCount.
  ///
  /// In es, this message translates to:
  /// **'{occupied} / {total}'**
  String occupiedCount(int occupied, int total);

  /// No description provided for @estimatedValue.
  ///
  /// In es, this message translates to:
  /// **'Valor estimado: {value}'**
  String estimatedValue(String value);

  /// No description provided for @visibilityPublic.
  ///
  /// In es, this message translates to:
  /// **'Pública'**
  String get visibilityPublic;

  /// No description provided for @visibilityPrivate.
  ///
  /// In es, this message translates to:
  /// **'Privada'**
  String get visibilityPrivate;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get loading;

  /// No description provided for @unavailableBinder.
  ///
  /// In es, this message translates to:
  /// **'Vitrina no disponible'**
  String get unavailableBinder;

  /// No description provided for @shareBinder.
  ///
  /// In es, this message translates to:
  /// **'Compartir vitrina'**
  String get shareBinder;

  /// No description provided for @shareBinderMessage.
  ///
  /// In es, this message translates to:
  /// **'Mira mi vitrina en AuraDeck: https://{url}'**
  String shareBinderMessage(String url);

  /// No description provided for @pageIndicator.
  ///
  /// In es, this message translates to:
  /// **'Página {current} / {total}'**
  String pageIndicator(int current, int total);

  /// No description provided for @jumpToPage.
  ///
  /// In es, this message translates to:
  /// **'Saltar a una página'**
  String get jumpToPage;

  /// No description provided for @pageNumber.
  ///
  /// In es, this message translates to:
  /// **'Página {number}'**
  String pageNumber(int number);

  /// No description provided for @jumpButton.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get jumpButton;

  /// No description provided for @addItemButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar carta'**
  String get addItemButton;

  /// No description provided for @binderFullButton.
  ///
  /// In es, this message translates to:
  /// **'Vitrina llena'**
  String get binderFullButton;

  /// No description provided for @emptyBinderMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta vitrina aún está vacía. Toca un bolsillo para agregar la primera pieza.'**
  String get emptyBinderMessage;

  /// No description provided for @publicRestrictedTitle.
  ///
  /// In es, this message translates to:
  /// **'Vitrina privada o no disponible'**
  String get publicRestrictedTitle;

  /// No description provided for @publicRestrictedMessage.
  ///
  /// In es, this message translates to:
  /// **'El propietario no ha autorizado que esta vitrina sea pública.'**
  String get publicRestrictedMessage;

  /// No description provided for @foilBadge.
  ///
  /// In es, this message translates to:
  /// **'FOIL'**
  String get foilBadge;

  /// No description provided for @openItem.
  ///
  /// In es, this message translates to:
  /// **'Abrir {name}'**
  String openItem(String name);

  /// No description provided for @itemUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Artículo no disponible'**
  String get itemUnavailable;

  /// No description provided for @conditionValue.
  ///
  /// In es, this message translates to:
  /// **'Condición: {value}'**
  String conditionValue(String value);

  /// No description provided for @priceValue.
  ///
  /// In es, this message translates to:
  /// **'Precio: {value}'**
  String priceValue(String value);

  /// No description provided for @sourceTcgdex.
  ///
  /// In es, this message translates to:
  /// **'Catálogo Pokémon · TCGdex'**
  String get sourceTcgdex;

  /// No description provided for @sourceScryfall.
  ///
  /// In es, this message translates to:
  /// **'Catálogo Magic · Scryfall'**
  String get sourceScryfall;

  /// No description provided for @sourceYgoprodeck.
  ///
  /// In es, this message translates to:
  /// **'Catálogo Yu-Gi-Oh! · YGOPRODeck'**
  String get sourceYgoprodeck;

  /// No description provided for @sourceUpload.
  ///
  /// In es, this message translates to:
  /// **'Registro fotográfico'**
  String get sourceUpload;

  /// No description provided for @foilLabel.
  ///
  /// In es, this message translates to:
  /// **'Efecto foil'**
  String get foilLabel;

  /// No description provided for @foilHint.
  ///
  /// In es, this message translates to:
  /// **'Activa el reflejo holográfico y la iluminación cromática.'**
  String get foilHint;

  /// No description provided for @notesLabel.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notesLabel;

  /// No description provided for @saveChangesButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saveChangesButton;

  /// No description provided for @deleteItemButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar de la vitrina'**
  String get deleteItemButton;

  /// No description provided for @saved.
  ///
  /// In es, this message translates to:
  /// **'Cambios guardados'**
  String get saved;

  /// No description provided for @deleteItemTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar pieza'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres eliminar «{name}» de esta vitrina?'**
  String deleteItemMessage(String name);

  /// No description provided for @cancelButton.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelButton;

  /// No description provided for @deleteButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get deleteButton;

  /// No description provided for @reportItemButton.
  ///
  /// In es, this message translates to:
  /// **'Reportar artículo'**
  String get reportItemButton;

  /// No description provided for @reportReasonTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué deseas reportar este artículo?'**
  String get reportReasonTitle;

  /// No description provided for @reasonInappropriate.
  ///
  /// In es, this message translates to:
  /// **'Contenido inapropiado'**
  String get reasonInappropriate;

  /// No description provided for @reasonCopyright.
  ///
  /// In es, this message translates to:
  /// **'Infracción de derechos de autor'**
  String get reasonCopyright;

  /// No description provided for @reasonSpam.
  ///
  /// In es, this message translates to:
  /// **'Spam o engaño'**
  String get reasonSpam;

  /// No description provided for @reasonOther.
  ///
  /// In es, this message translates to:
  /// **'Otro motivo'**
  String get reasonOther;

  /// No description provided for @reportSubmitted.
  ///
  /// In es, this message translates to:
  /// **'Reporte enviado para moderación.'**
  String get reportSubmitted;

  /// No description provided for @gyroscopeActive.
  ///
  /// In es, this message translates to:
  /// **'Iluminación giroscópica activa. Inclina el dispositivo.'**
  String get gyroscopeActive;

  /// No description provided for @gyroscopeFallback.
  ///
  /// In es, this message translates to:
  /// **'Vista estática. El sensor no está disponible.'**
  String get gyroscopeFallback;

  /// No description provided for @itemImageDescription.
  ///
  /// In es, this message translates to:
  /// **'Imagen de {name}'**
  String itemImageDescription(String name);

  /// No description provided for @staticViewButton.
  ///
  /// In es, this message translates to:
  /// **'Volver a vista estática'**
  String get staticViewButton;

  /// No description provided for @previewShineButton.
  ///
  /// In es, this message translates to:
  /// **'Probar brillo sin sensor'**
  String get previewShineButton;

  /// No description provided for @addToShowcaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar a vitrina: {name}'**
  String addToShowcaseTitle(String name);

  /// No description provided for @targetPocketBadge.
  ///
  /// In es, this message translates to:
  /// **'Bolsillo #{number}'**
  String targetPocketBadge(int number);

  /// No description provided for @modeSearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get modeSearchLabel;

  /// No description provided for @modeScanLabel.
  ///
  /// In es, this message translates to:
  /// **'Escanear'**
  String get modeScanLabel;

  /// No description provided for @modePhotoLabel.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get modePhotoLabel;

  /// No description provided for @lockedCollectionBadge.
  ///
  /// In es, this message translates to:
  /// **'fijo'**
  String get lockedCollectionBadge;

  /// No description provided for @noCatalogApiNotice.
  ///
  /// In es, this message translates to:
  /// **'ⓘ Aún no hay catálogo público conectado para {collection}. Registra tus piezas con foto.'**
  String noCatalogApiNotice(String collection);

  /// No description provided for @searchInCollectionHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en {collection}…'**
  String searchInCollectionHint(String collection);

  /// No description provided for @onlyCollectionResultsNotice.
  ///
  /// In es, this message translates to:
  /// **'Solo se muestran cartas de {collection} en esta vitrina.'**
  String onlyCollectionResultsNotice(String collection);

  /// No description provided for @collectionMismatchError.
  ///
  /// In es, this message translates to:
  /// **'Esta vitrina solo admite piezas de {collection}.'**
  String collectionMismatchError(String collection);

  /// No description provided for @pocketOccupiedError.
  ///
  /// In es, this message translates to:
  /// **'Este bolsillo ya está ocupado. Elige otro espacio.'**
  String get pocketOccupiedError;

  /// No description provided for @scannerHeadline.
  ///
  /// In es, this message translates to:
  /// **'Escanear carta · {collection}'**
  String scannerHeadline(String collection);

  /// No description provided for @scannerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Captura la carta para leer su nombre y buscarla en el catálogo oficial.'**
  String get scannerSubtitle;

  /// No description provided for @ocrNoTextDetected.
  ///
  /// In es, this message translates to:
  /// **'No se detectó un título claro en la imagen. Puedes buscar por nombre o subir la foto.'**
  String get ocrNoTextDetected;

  /// No description provided for @searchCardTab.
  ///
  /// In es, this message translates to:
  /// **'Buscar carta'**
  String get searchCardTab;

  /// No description provided for @physicalObjectTab.
  ///
  /// In es, this message translates to:
  /// **'Objeto físico'**
  String get physicalObjectTab;

  /// No description provided for @searchCardLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la carta'**
  String get searchCardLabel;

  /// No description provided for @searchCardHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe para buscar en el catálogo'**
  String get searchCardHint;

  /// No description provided for @catalogOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión. Revisa tu red y vuelve a intentarlo.'**
  String get catalogOffline;

  /// No description provided for @catalogRateLimited.
  ///
  /// In es, this message translates to:
  /// **'El catálogo alcanzó su límite temporal. Inténtalo más tarde.'**
  String get catalogRateLimited;

  /// No description provided for @catalogUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El catálogo no está disponible en este momento.'**
  String get catalogUnavailable;

  /// No description provided for @searchInstructions.
  ///
  /// In es, this message translates to:
  /// **'Busca una carta en el catálogo.'**
  String get searchInstructions;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'No encontramos cartas con ese nombre.'**
  String get noResults;

  /// No description provided for @itemNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la pieza'**
  String get itemNameLabel;

  /// No description provided for @conditionLabel.
  ///
  /// In es, this message translates to:
  /// **'Condición'**
  String get conditionLabel;

  /// No description provided for @conditionNm.
  ///
  /// In es, this message translates to:
  /// **'Casi nueva (NM)'**
  String get conditionNm;

  /// No description provided for @conditionLp.
  ///
  /// In es, this message translates to:
  /// **'Ligeramente jugada (LP)'**
  String get conditionLp;

  /// No description provided for @conditionMp.
  ///
  /// In es, this message translates to:
  /// **'Moderadamente jugada (MP)'**
  String get conditionMp;

  /// No description provided for @conditionHp.
  ///
  /// In es, this message translates to:
  /// **'Muy jugada (HP)'**
  String get conditionHp;

  /// No description provided for @estimatedPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio estimado'**
  String get estimatedPriceLabel;

  /// No description provided for @imageReady.
  ///
  /// In es, this message translates to:
  /// **'Lista para comprimir a WebP'**
  String get imageReady;

  /// No description provided for @removeImageButton.
  ///
  /// In es, this message translates to:
  /// **'Quitar imagen'**
  String get removeImageButton;

  /// No description provided for @galleryButton.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get galleryButton;

  /// No description provided for @cameraButton.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get cameraButton;

  /// No description provided for @saveItemButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar pieza'**
  String get saveItemButton;

  /// No description provided for @imagePermissionError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo seleccionar la imagen. Revisa los permisos.'**
  String get imagePermissionError;

  /// No description provided for @physicalFormRequired.
  ///
  /// In es, this message translates to:
  /// **'Añade un nombre y selecciona una imagen.'**
  String get physicalFormRequired;

  /// No description provided for @imageCompressionError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos comprimir o guardar la imagen.'**
  String get imageCompressionError;

  /// No description provided for @genericError.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar tu colección. Inténtalo de nuevo.'**
  String get genericError;

  /// No description provided for @retryButton.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retryButton;

  /// No description provided for @authSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para guardar tus vitrinas y acceder desde cualquier dispositivo.'**
  String get authSubtitle;

  /// No description provided for @continueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Apple'**
  String get continueWithApple;

  /// No description provided for @signInWithEmail.
  ///
  /// In es, this message translates to:
  /// **'Ingresar con Correo'**
  String get signInWithEmail;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo electrónico'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @signInButton.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get signInButton;

  /// No description provided for @emailPasswordRequired.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido y tu contraseña.'**
  String get emailPasswordRequired;

  /// No description provided for @signOutButton.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get signOutButton;

  /// No description provided for @freePlanLabel.
  ///
  /// In es, this message translates to:
  /// **'Plan Gratuito'**
  String get freePlanLabel;

  /// No description provided for @proPlanLabel.
  ///
  /// In es, this message translates to:
  /// **'Aura Pro'**
  String get proPlanLabel;

  /// No description provided for @technicalSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Ficha técnica'**
  String get technicalSheetTitle;

  /// No description provided for @expansionLabel.
  ///
  /// In es, this message translates to:
  /// **'Expansión'**
  String get expansionLabel;

  /// No description provided for @cardTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get cardTypeLabel;

  /// No description provided for @rarityLabel.
  ///
  /// In es, this message translates to:
  /// **'Rareza'**
  String get rarityLabel;

  /// No description provided for @cardNumberLabel.
  ///
  /// In es, this message translates to:
  /// **'Número'**
  String get cardNumberLabel;

  /// No description provided for @manaCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Coste de maná'**
  String get manaCostLabel;

  /// No description provided for @statsLabel.
  ///
  /// In es, this message translates to:
  /// **'Fuerza / Resistencia'**
  String get statsLabel;

  /// No description provided for @loyaltyLabel.
  ///
  /// In es, this message translates to:
  /// **'Lealtad'**
  String get loyaltyLabel;

  /// No description provided for @artistLabel.
  ///
  /// In es, this message translates to:
  /// **'Ilustrador'**
  String get artistLabel;

  /// No description provided for @rulesTextLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto de reglas / habilidades'**
  String get rulesTextLabel;

  /// No description provided for @flavorTextLabel.
  ///
  /// In es, this message translates to:
  /// **'Texto de ambientación'**
  String get flavorTextLabel;

  /// No description provided for @conditionSealed.
  ///
  /// In es, this message translates to:
  /// **'Sellado (Sealed)'**
  String get conditionSealed;

  /// No description provided for @itemTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Categoría o tipo (opcional)'**
  String get itemTypeLabel;

  /// No description provided for @itemTypeHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Figura, Cómic, Carta gradeada'**
  String get itemTypeHint;

  /// No description provided for @confirmAddCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar pieza'**
  String get confirmAddCardTitle;

  /// No description provided for @isFoilQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Es versión Foil / Holográfica?'**
  String get isFoilQuestion;

  /// No description provided for @webpSavingsSummary.
  ///
  /// In es, this message translates to:
  /// **'WebP optimizado: {original} → {compressed}'**
  String webpSavingsSummary(String original, String compressed);

  /// No description provided for @translateOfflineButton.
  ///
  /// In es, this message translates to:
  /// **'Traducir efecto offline'**
  String get translateOfflineButton;

  /// No description provided for @showOriginalTextButton.
  ///
  /// In es, this message translates to:
  /// **'Ver texto original'**
  String get showOriginalTextButton;

  /// No description provided for @tabSheetLabel.
  ///
  /// In es, this message translates to:
  /// **'Ficha'**
  String get tabSheetLabel;

  /// No description provided for @tabAuraAiLabel.
  ///
  /// In es, this message translates to:
  /// **'Aura AI'**
  String get tabAuraAiLabel;

  /// No description provided for @tabShowcaseLabel.
  ///
  /// In es, this message translates to:
  /// **'Mi Vitrina'**
  String get tabShowcaseLabel;

  /// No description provided for @auraAiTitle.
  ///
  /// In es, this message translates to:
  /// **'Aura AI: Combos y Mazos'**
  String get auraAiTitle;

  /// No description provided for @auraAiRemaining.
  ///
  /// In es, this message translates to:
  /// **'{remaining} / {total} hoy'**
  String auraAiRemaining(int remaining, int total);

  /// No description provided for @analyzeSynergiesButton.
  ///
  /// In es, this message translates to:
  /// **'✨ Analizar Sinergias y Combos'**
  String get analyzeSynergiesButton;

  /// No description provided for @auraAiLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Alcanzaste los 3 análisis diarios gratuitos. Mejora a Aura Pro para análisis ilimitados.'**
  String get auraAiLimitReached;

  /// No description provided for @auraAiArchetypesTitle.
  ///
  /// In es, this message translates to:
  /// **'Arquetipos recomendados'**
  String get auraAiArchetypesTitle;

  /// No description provided for @auraAiCombosTitle.
  ///
  /// In es, this message translates to:
  /// **'3 cartas con sinergia clave'**
  String get auraAiCombosTitle;

  /// No description provided for @auraAiTacticalTipTitle.
  ///
  /// In es, this message translates to:
  /// **'Consejo táctico'**
  String get auraAiTacticalTipTitle;

  /// No description provided for @addToDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar a un Mazo'**
  String get addToDeckButton;

  /// No description provided for @deckBuilderComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Constructor de Mazos disponible en la siguiente actualización.'**
  String get deckBuilderComingSoon;

  /// No description provided for @scannerCameraFallback.
  ///
  /// In es, this message translates to:
  /// **'Cámara no disponible en este dispositivo.'**
  String get scannerCameraFallback;

  /// No description provided for @scannerGuideHint.
  ///
  /// In es, this message translates to:
  /// **'Encuadra el nombre y arte de la carta dentro del marco dorado.'**
  String get scannerGuideHint;

  /// No description provided for @captureCardButton.
  ///
  /// In es, this message translates to:
  /// **'Capturar y buscar'**
  String get captureCardButton;

  /// No description provided for @publicPreviewButton.
  ///
  /// In es, this message translates to:
  /// **'Entrar rápido con Google'**
  String get publicPreviewButton;

  /// No description provided for @valuationPanelTitle.
  ///
  /// In es, this message translates to:
  /// **'Panel de Valorización'**
  String get valuationPanelTitle;

  /// No description provided for @totalPiecesLabel.
  ///
  /// In es, this message translates to:
  /// **'Piezas registradas'**
  String get totalPiecesLabel;

  /// No description provided for @totalValuationLabel.
  ///
  /// In es, this message translates to:
  /// **'Valor total estimado'**
  String get totalValuationLabel;

  /// No description provided for @spaceStoreTitle.
  ///
  /// In es, this message translates to:
  /// **'Tienda de Espacios'**
  String get spaceStoreTitle;

  /// No description provided for @binderCreditsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} créditos'**
  String binderCreditsCount(int count);

  /// No description provided for @buyExtraBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Adquirir Carpeta Extra (360 espacios)'**
  String get buyExtraBinderButton;

  /// No description provided for @upgradeToProButton.
  ///
  /// In es, this message translates to:
  /// **'Mejorar a Aura Pro'**
  String get upgradeToProButton;

  /// No description provided for @purchaseCompletedMessage.
  ///
  /// In es, this message translates to:
  /// **'Compra simulada aplicada a tu cuenta.'**
  String get purchaseCompletedMessage;

  /// No description provided for @adminModeLabel.
  ///
  /// In es, this message translates to:
  /// **'Modo auditoría Admin'**
  String get adminModeLabel;

  /// No description provided for @moderationPanelTitle.
  ///
  /// In es, this message translates to:
  /// **'Panel de Moderación'**
  String get moderationPanelTitle;

  /// No description provided for @moderationEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'No hay reportes pendientes de revisión.'**
  String get moderationEmptyMessage;

  /// No description provided for @dismissReportButton.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get dismissReportButton;

  /// No description provided for @markReviewedButton.
  ///
  /// In es, this message translates to:
  /// **'Marcar revisado'**
  String get markReviewedButton;

  /// No description provided for @countryCurrencyTitle.
  ///
  /// In es, this message translates to:
  /// **'País y moneda'**
  String get countryCurrencyTitle;

  /// No description provided for @countryLabel.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get countryLabel;

  /// No description provided for @selectCountryPrompt.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu país'**
  String get selectCountryPrompt;

  /// No description provided for @currencyLabel.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get currencyLabel;

  /// No description provided for @searchCountryHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar país...'**
  String get searchCountryHint;

  /// No description provided for @searchCurrencyHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar moneda (ej. USD, CLP, EUR)...'**
  String get searchCurrencyHint;

  /// No description provided for @currencyAutoUpdatedHint.
  ///
  /// In es, this message translates to:
  /// **'Al elegir tu país se asigna su moneda por defecto, pero puedes cambiarla a USD, CLP o la que prefieras.'**
  String get currencyAutoUpdatedHint;

  /// No description provided for @spaceBankTitle.
  ///
  /// In es, this message translates to:
  /// **'Banco de Espacios'**
  String get spaceBankTitle;

  /// No description provided for @allocatedSlotsLabel.
  ///
  /// In es, this message translates to:
  /// **'En uso en vitrinas'**
  String get allocatedSlotsLabel;

  /// No description provided for @availableSlotsLabel.
  ///
  /// In es, this message translates to:
  /// **'Espacios disponibles'**
  String get availableSlotsLabel;

  /// No description provided for @spaceBankHint.
  ///
  /// In es, this message translates to:
  /// **'Tú decides en qué carpeta usar tus espacios disponibles.'**
  String get spaceBankHint;

  /// No description provided for @buySingleSheetButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar +1 Hoja (9 espacios)'**
  String get buySingleSheetButton;

  /// No description provided for @buyTenSheetsButton.
  ///
  /// In es, this message translates to:
  /// **'Pack +10 Hojas (90 espacios)'**
  String get buyTenSheetsButton;

  /// No description provided for @upgradeToProAnnualButton.
  ///
  /// In es, this message translates to:
  /// **'Aura Pro Anual (Ilimitado)'**
  String get upgradeToProAnnualButton;

  /// No description provided for @remainingSlotsBanner.
  ///
  /// In es, this message translates to:
  /// **'Te quedan {count} espacios disponibles'**
  String remainingSlotsBanner(int count);

  /// No description provided for @collectionCompleteBadge.
  ///
  /// In es, this message translates to:
  /// **'Colección Completa'**
  String get collectionCompleteBadge;

  /// No description provided for @completeCollectionButton.
  ///
  /// In es, this message translates to:
  /// **'¿Colección completa?'**
  String get completeCollectionButton;

  /// No description provided for @completeCollectionConfirm.
  ///
  /// In es, this message translates to:
  /// **'Esta vitrina se ajustará a sus {used} espacios ocupados y los {released} espacios sobrantes volverán a tu Banco de Espacios.'**
  String completeCollectionConfirm(int used, int released);

  /// No description provided for @yesCompleteButton.
  ///
  /// In es, this message translates to:
  /// **'Sí, completar'**
  String get yesCompleteButton;

  /// No description provided for @editBinderTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar vitrina'**
  String get editBinderTitle;

  /// No description provided for @manageSpacesTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestionar espacios (máx. 900)'**
  String get manageSpacesTitle;

  /// No description provided for @addSheetFromBankButton.
  ///
  /// In es, this message translates to:
  /// **'+1 Hoja (+9)'**
  String get addSheetFromBankButton;

  /// No description provided for @releaseEmptySheetButton.
  ///
  /// In es, this message translates to:
  /// **'-1 Hoja (-9)'**
  String get releaseEmptySheetButton;

  /// No description provided for @deleteBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar vitrina'**
  String get deleteBinderButton;

  /// No description provided for @deleteBinderConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará \"{title}\" y todos sus {slots} espacios volverán a tu Banco de Espacios.'**
  String deleteBinderConfirm(String title, int slots);

  /// No description provided for @notEnoughBankSpaces.
  ///
  /// In es, this message translates to:
  /// **'No tienes suficientes espacios en tu Banco. Adquiere hojas en Ajustes.'**
  String get notEnoughBankSpaces;

  /// No description provided for @navDecks.
  ///
  /// In es, this message translates to:
  /// **'Mazos'**
  String get navDecks;

  /// No description provided for @apiPolicyBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Política de Autenticidad Física'**
  String get apiPolicyBannerTitle;

  /// No description provided for @apiPolicyBannerBody.
  ///
  /// In es, this message translates to:
  /// **'Esta vitrina certifica cartas escaneadas con cámara. Si agregas desde el buscador API (modo prueba/referencia), quedará marcada públicamente como «API · Sin físico».'**
  String get apiPolicyBannerBody;

  /// No description provided for @apiConfirmWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Inserción desde API sin escaneo físico'**
  String get apiConfirmWarningTitle;

  /// No description provided for @apiConfirmWarningBody.
  ///
  /// In es, this message translates to:
  /// **'Llevará el sello público «API · SIN FÍSICO» para indicar a quien vea tu vitrina que aún no ha sido escaneada físicamente. No podrá ponerse en venta ni cambio.'**
  String get apiConfirmWarningBody;

  /// No description provided for @apiUnverifiedBadge.
  ///
  /// In es, this message translates to:
  /// **'API · SIN FÍSICO'**
  String get apiUnverifiedBadge;

  /// No description provided for @apiReferenceWatermark.
  ///
  /// In es, this message translates to:
  /// **'REFERENCIA API · NO FÍSICA'**
  String get apiReferenceWatermark;

  /// No description provided for @physicalVerifiedBadge.
  ///
  /// In es, this message translates to:
  /// **'FÍSICA'**
  String get physicalVerifiedBadge;

  /// No description provided for @physicalVerifiedBanner.
  ///
  /// In es, this message translates to:
  /// **'Posesión física verificada por escáner o fotografía.'**
  String get physicalVerifiedBanner;

  /// No description provided for @apiUnverifiedBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Aviso público: Sin ejemplar físico verificado'**
  String get apiUnverifiedBannerTitle;

  /// No description provided for @apiUnverifiedBannerBody.
  ///
  /// In es, this message translates to:
  /// **'Agregada desde buscador API como referencia. No suma al patrimonio físico ni puede ofrecerse en cambio o venta.'**
  String get apiUnverifiedBannerBody;

  /// No description provided for @verifyWithScannerButton.
  ///
  /// In es, this message translates to:
  /// **'📷 Ya la tengo: Verificar con escáner'**
  String get verifyWithScannerButton;

  /// No description provided for @verifiedSuccessMessage.
  ///
  /// In es, this message translates to:
  /// **'¡Pieza verificada como ejemplar físico escaneado!'**
  String get verifiedSuccessMessage;

  /// No description provided for @trustBadgeFullPhysical.
  ///
  /// In es, this message translates to:
  /// **'🛡️ 100% Física Escaneada'**
  String get trustBadgeFullPhysical;

  /// No description provided for @trustBadgeHasApi.
  ///
  /// In es, this message translates to:
  /// **'☁️ {count} vía API sin verificar'**
  String trustBadgeHasApi(int count);

  /// No description provided for @filterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get filterAll;

  /// No description provided for @filterPhysicalOnly.
  ///
  /// In es, this message translates to:
  /// **'📸 Solo Físicas'**
  String get filterPhysicalOnly;

  /// No description provided for @filterForTrade.
  ///
  /// In es, this message translates to:
  /// **'🔄 Cambio'**
  String get filterForTrade;

  /// No description provided for @filterForSale.
  ///
  /// In es, this message translates to:
  /// **'💲 Venta'**
  String get filterForSale;

  /// No description provided for @tradeStatusLabel.
  ///
  /// In es, this message translates to:
  /// **'Estado comercial (Tradelist)'**
  String get tradeStatusLabel;

  /// No description provided for @tradeStatusNone.
  ///
  /// In es, this message translates to:
  /// **'Solo colección'**
  String get tradeStatusNone;

  /// No description provided for @tradeStatusForTrade.
  ///
  /// In es, this message translates to:
  /// **'Disponible para cambio'**
  String get tradeStatusForTrade;

  /// No description provided for @tradeStatusForSale.
  ///
  /// In es, this message translates to:
  /// **'En venta'**
  String get tradeStatusForSale;

  /// No description provided for @tradeStatusWishlistApi.
  ///
  /// In es, this message translates to:
  /// **'Referencia API (Sin físico)'**
  String get tradeStatusWishlistApi;

  /// No description provided for @tradeBadgeShort.
  ///
  /// In es, this message translates to:
  /// **'CAMBIO'**
  String get tradeBadgeShort;

  /// No description provided for @saleBadgeShort.
  ///
  /// In es, this message translates to:
  /// **'VENTA'**
  String get saleBadgeShort;

  /// No description provided for @apiCannotTradeMessage.
  ///
  /// In es, this message translates to:
  /// **'Las referencias API sin escanear no pueden ponerse en venta ni cambio.'**
  String get apiCannotTradeMessage;

  /// No description provided for @slabGraderLabel.
  ///
  /// In es, this message translates to:
  /// **'Certificadora (Slab)'**
  String get slabGraderLabel;

  /// No description provided for @slabNoneOption.
  ///
  /// In es, this message translates to:
  /// **'Sin gradear (Raw)'**
  String get slabNoneOption;

  /// No description provided for @slabScoreLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get slabScoreLabel;

  /// No description provided for @slabCertLabel.
  ///
  /// In es, this message translates to:
  /// **'N.º Cert.'**
  String get slabCertLabel;

  /// No description provided for @purchaseCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo de compra'**
  String get purchaseCostLabel;

  /// No description provided for @roiLabel.
  ///
  /// In es, this message translates to:
  /// **'Plusvalía (ROI)'**
  String get roiLabel;

  /// No description provided for @slabsCountLabel.
  ///
  /// In es, this message translates to:
  /// **'Slabs certificados'**
  String get slabsCountLabel;

  /// No description provided for @tradelistCountLabel.
  ///
  /// In es, this message translates to:
  /// **'En Tradelist'**
  String get tradelistCountLabel;

  /// No description provided for @apiReferencesCountLabel.
  ///
  /// In es, this message translates to:
  /// **'Referencias API (no físicas)'**
  String get apiReferencesCountLabel;

  /// No description provided for @gridFormatLabel.
  ///
  /// In es, this message translates to:
  /// **'Formato de cuadrícula'**
  String get gridFormatLabel;

  /// No description provided for @grid2x2Option.
  ///
  /// In es, this message translates to:
  /// **'2×2 Compacta (4 por hoja)'**
  String get grid2x2Option;

  /// No description provided for @grid3x3Option.
  ///
  /// In es, this message translates to:
  /// **'3×3 Estándar (9 por hoja)'**
  String get grid3x3Option;

  /// No description provided for @grid4x3ProOption.
  ///
  /// In es, this message translates to:
  /// **'4×3 Master XL (12 por hoja · Pro)'**
  String get grid4x3ProOption;

  /// No description provided for @gridProRequiredMessage.
  ///
  /// In es, this message translates to:
  /// **'El formato panorámico 4×3 (12 por hoja) requiere Aura Pro.'**
  String get gridProRequiredMessage;

  /// No description provided for @pocketRangeIndicator.
  ///
  /// In es, this message translates to:
  /// **'Bolsillos #{start} – #{end}'**
  String pocketRangeIndicator(int start, int end);

  /// No description provided for @dragSwapHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionada una pieza para arrastrarla a otro bolsillo'**
  String get dragSwapHint;

  /// No description provided for @positionsSwappedMessage.
  ///
  /// In es, this message translates to:
  /// **'Posiciones actualizadas en la hoja.'**
  String get positionsSwappedMessage;

  /// No description provided for @qrPosterButton.
  ///
  /// In es, this message translates to:
  /// **'Póster QR Torneo'**
  String get qrPosterButton;

  /// No description provided for @qrPosterTitle.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta QR de Vitrina'**
  String get qrPosterTitle;

  /// No description provided for @qrPosterTopGems.
  ///
  /// In es, this message translates to:
  /// **'TOP PIEZAS FÍSICAS VERIFICADAS'**
  String get qrPosterTopGems;

  /// No description provided for @shareQrLinkButton.
  ///
  /// In es, this message translates to:
  /// **'Compartir enlace QR'**
  String get shareQrLinkButton;

  /// No description provided for @decksTitle.
  ///
  /// In es, this message translates to:
  /// **'Constructor de Mazos'**
  String get decksTitle;

  /// No description provided for @decksSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cruza tus listas con tus vitrinas físicas verificadas.'**
  String get decksSubtitle;

  /// No description provided for @newDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo mazo'**
  String get newDeckButton;

  /// No description provided for @createDeckTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo mazo'**
  String get createDeckTitle;

  /// No description provided for @deckNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del mazo'**
  String get deckNameLabel;

  /// No description provided for @deckFormatLabel.
  ///
  /// In es, this message translates to:
  /// **'Formato (ej. Commander, Standard)'**
  String get deckFormatLabel;

  /// No description provided for @importExportDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Importar / Exportar'**
  String get importExportDeckButton;

  /// No description provided for @deckIoHint.
  ///
  /// In es, this message translates to:
  /// **'Una carta por línea (ej. 1 Sol Ring o 4 Lightning Bolt)'**
  String get deckIoHint;

  /// No description provided for @applyDecklistButton.
  ///
  /// In es, this message translates to:
  /// **'Aplicar lista'**
  String get applyDecklistButton;

  /// No description provided for @copyDecklistButton.
  ///
  /// In es, this message translates to:
  /// **'Copiar lista'**
  String get copyDecklistButton;

  /// No description provided for @deckCopiedMessage.
  ///
  /// In es, this message translates to:
  /// **'Lista de mazo copiada al portapapeles.'**
  String get deckCopiedMessage;

  /// No description provided for @ownedInShowcaseBadge.
  ///
  /// In es, this message translates to:
  /// **'✓ Físicas ({count}): {location}'**
  String ownedInShowcaseBadge(int count, String location);

  /// No description provided for @missingFromShowcasesBadge.
  ///
  /// In es, this message translates to:
  /// **'✗ Faltante en vitrinas · Est. {price}'**
  String missingFromShowcasesBadge(String price);

  /// No description provided for @ownedVsTotalLabel.
  ///
  /// In es, this message translates to:
  /// **'Físicas en vitrinas'**
  String get ownedVsTotalLabel;

  /// No description provided for @missingCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo faltantes'**
  String get missingCostLabel;

  /// No description provided for @manaCurveTitle.
  ///
  /// In es, this message translates to:
  /// **'Curva de coste'**
  String get manaCurveTitle;

  /// No description provided for @addCardToDeckHint.
  ///
  /// In es, this message translates to:
  /// **'Añadir carta al mazo…'**
  String get addCardToDeckHint;

  /// No description provided for @addedToDeckMessage.
  ///
  /// In es, this message translates to:
  /// **'«{name}» añadida a «{deck}».'**
  String addedToDeckMessage(String name, String deck);

  /// No description provided for @selectDeckTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegir mazo destino'**
  String get selectDeckTitle;

  /// No description provided for @noDecksYetMessage.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes mazos creados. Crea el primero para vincular tus cartas.'**
  String get noDecksYetMessage;

  /// No description provided for @scannerZoneTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'NOMBRE'**
  String get scannerZoneTitleLabel;

  /// No description provided for @scannerZoneSetLabel.
  ///
  /// In es, this message translates to:
  /// **'EDICIÓN · N.º'**
  String get scannerZoneSetLabel;

  /// No description provided for @scannerStreamActiveBadge.
  ///
  /// In es, this message translates to:
  /// **'⚡ DETECCIÓN AUTOMÁTICA ACTIVA'**
  String get scannerStreamActiveBadge;

  /// No description provided for @scannerVariantSelectorLabel.
  ///
  /// In es, this message translates to:
  /// **'Elige la edición correcta ({count})'**
  String scannerVariantSelectorLabel(int count);

  /// No description provided for @scannerCenteringLabel.
  ///
  /// In es, this message translates to:
  /// **'Estado estimado · Centrado {ratio} ({grade})'**
  String scannerCenteringLabel(String ratio, String grade);

  /// No description provided for @proofSnapshotSavedBadge.
  ///
  /// In es, this message translates to:
  /// **'📸 Foto real guardada'**
  String get proofSnapshotSavedBadge;

  /// No description provided for @viewOfficialArtToggle.
  ///
  /// In es, this message translates to:
  /// **'Arte Oficial'**
  String get viewOfficialArtToggle;

  /// No description provided for @viewProofPhotoToggle.
  ///
  /// In es, this message translates to:
  /// **'Foto Escaneada'**
  String get viewProofPhotoToggle;

  /// No description provided for @trashBinTitle.
  ///
  /// In es, this message translates to:
  /// **'Papelera de Eliminación'**
  String get trashBinTitle;

  /// No description provided for @trashBinSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Las piezas eliminadas se guardan aquí por seguridad. Puedes restaurarlas a su bolsillo o vaciarlas definitivamente.'**
  String get trashBinSubtitle;

  /// No description provided for @trashBinEmptyMessage.
  ///
  /// In es, this message translates to:
  /// **'La papelera está vacía.'**
  String get trashBinEmptyMessage;

  /// No description provided for @trashBinCountBadge.
  ///
  /// In es, this message translates to:
  /// **'Papelera ({count})'**
  String trashBinCountBadge(int count);

  /// No description provided for @moveToTrashButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar a la papelera'**
  String get moveToTrashButton;

  /// No description provided for @moveToTrashConfirm.
  ///
  /// In es, this message translates to:
  /// **'«{name}» saldrá del bolsillo y pasará a la Papelera de Eliminación (podrás restaurarla cuando quieras).'**
  String moveToTrashConfirm(String name);

  /// No description provided for @movedToTrashMessage.
  ///
  /// In es, this message translates to:
  /// **'«{name}» enviada a la papelera.'**
  String movedToTrashMessage(String name);

  /// No description provided for @undoButton.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get undoButton;

  /// No description provided for @restoreFromTrashButton.
  ///
  /// In es, this message translates to:
  /// **'Restaurar'**
  String get restoreFromTrashButton;

  /// No description provided for @restoredFromTrashMessage.
  ///
  /// In es, this message translates to:
  /// **'«{name}» restaurada al bolsillo #{pocket}.'**
  String restoredFromTrashMessage(String name, int pocket);

  /// No description provided for @permanentDeleteButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar definitivo'**
  String get permanentDeleteButton;

  /// No description provided for @emptyTrashButton.
  ///
  /// In es, this message translates to:
  /// **'Vaciar papelera'**
  String get emptyTrashButton;

  /// No description provided for @emptyTrashConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar definitivamente las {count} piezas de la papelera? Esta acción no se puede deshacer.'**
  String emptyTrashConfirm(int count);

  /// No description provided for @trashDropZoneHint.
  ///
  /// In es, this message translates to:
  /// **'🗑️ Suelta aquí para enviar a la Papelera'**
  String get trashDropZoneHint;

  /// No description provided for @trashOriginLabel.
  ///
  /// In es, this message translates to:
  /// **'De: {binder} · Bolsillo #{pocket}'**
  String trashOriginLabel(String binder, int pocket);

  /// No description provided for @deckGameTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Juego del mazo'**
  String get deckGameTypeLabel;

  /// No description provided for @deleteDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar mazo'**
  String get deleteDeckButton;

  /// No description provided for @deckFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get deckFilterAll;

  /// No description provided for @deckFilterOwned.
  ///
  /// In es, this message translates to:
  /// **'✓ En Vitrinas'**
  String get deckFilterOwned;

  /// No description provided for @deckFilterMissing.
  ///
  /// In es, this message translates to:
  /// **'✗ Faltantes'**
  String get deckFilterMissing;

  /// No description provided for @pullListButton.
  ///
  /// In es, this message translates to:
  /// **'Lista de Extracción'**
  String get pullListButton;

  /// No description provided for @pullListTitle.
  ///
  /// In es, this message translates to:
  /// **'Localizador Físico · Lista de Extracción'**
  String get pullListTitle;

  /// No description provided for @pullListSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ubicación exacta de cada carta física que debes sacar de tus vitrinas para armar este mazo:'**
  String get pullListSubtitle;

  /// No description provided for @pullListEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes cartas físicas de este mazo localizadas en tus vitrinas.'**
  String get pullListEmpty;

  /// No description provided for @openInShowcaseTooltip.
  ///
  /// In es, this message translates to:
  /// **'Ir a la pieza en vitrina'**
  String get openInShowcaseTooltip;

  /// No description provided for @editProfileButton.
  ///
  /// In es, this message translates to:
  /// **'Editar perfil'**
  String get editProfileButton;

  /// No description provided for @displayNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre visible'**
  String get displayNameLabel;

  /// No description provided for @tradeContactLabel.
  ///
  /// In es, this message translates to:
  /// **'Contacto Tradelist (ej. @usuario / Discord)'**
  String get tradeContactLabel;

  /// No description provided for @tradeContactHint.
  ///
  /// In es, this message translates to:
  /// **'Visible en tus vitrinas públicas para acordar cambios o ventas'**
  String get tradeContactHint;

  /// No description provided for @contactSellerButton.
  ///
  /// In es, this message translates to:
  /// **'Contactar ({handle})'**
  String contactSellerButton(String handle);

  /// No description provided for @contactCopiedMessage.
  ///
  /// In es, this message translates to:
  /// **'Contacto «{handle}» copiado al portapapeles.'**
  String contactCopiedMessage(String handle);

  /// No description provided for @costBasisLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo adquisición'**
  String get costBasisLabel;

  /// No description provided for @preGraderTitle.
  ///
  /// In es, this message translates to:
  /// **'Pre-Grader PSA / BGS'**
  String get preGraderTitle;

  /// No description provided for @preGraderSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Mide el centrado de tu carta con guías de precisión antes de enviarla a gradear.'**
  String get preGraderSubtitle;

  /// No description provided for @preGraderOpenButton.
  ///
  /// In es, this message translates to:
  /// **'Medir centrado (PSA / BGS)'**
  String get preGraderOpenButton;

  /// No description provided for @graderQuotaRemaining.
  ///
  /// In es, this message translates to:
  /// **'{remaining} / {total} análisis gratis hoy'**
  String graderQuotaRemaining(int remaining, int total);

  /// No description provided for @graderQuotaUnlimited.
  ///
  /// In es, this message translates to:
  /// **'Análisis ilimitados (Pro)'**
  String get graderQuotaUnlimited;

  /// No description provided for @graderQuotaExhaustedTitle.
  ///
  /// In es, this message translates to:
  /// **'Límite diario alcanzado'**
  String get graderQuotaExhaustedTitle;

  /// No description provided for @graderQuotaExhaustedMessage.
  ///
  /// In es, this message translates to:
  /// **'Usaste tus 2 pre-gradeos gratuitos de hoy. Activa Aura Pro Anual para análisis ilimitados.'**
  String get graderQuotaExhaustedMessage;

  /// No description provided for @graderSampleButton.
  ///
  /// In es, this message translates to:
  /// **'Foto de Muestra'**
  String get graderSampleButton;

  /// No description provided for @graderCalibrateHint.
  ///
  /// In es, this message translates to:
  /// **'Alinea el marco cian (borde físico) y el dorado (marco impreso).'**
  String get graderCalibrateHint;

  /// No description provided for @graderModeCalibrate.
  ///
  /// In es, this message translates to:
  /// **'Calibrar'**
  String get graderModeCalibrate;

  /// No description provided for @graderModeZoom.
  ///
  /// In es, this message translates to:
  /// **'Lupa / Zoom'**
  String get graderModeZoom;

  /// No description provided for @graderOuterBorder.
  ///
  /// In es, this message translates to:
  /// **'Marco Exterior'**
  String get graderOuterBorder;

  /// No description provided for @graderInnerBorder.
  ///
  /// In es, this message translates to:
  /// **'Marco Interior'**
  String get graderInnerBorder;

  /// No description provided for @graderEvaluateButton.
  ///
  /// In es, this message translates to:
  /// **'Calcular Centrado'**
  String get graderEvaluateButton;

  /// No description provided for @graderHorizontalAxis.
  ///
  /// In es, this message translates to:
  /// **'Eje Horizontal (Izq / Der)'**
  String get graderHorizontalAxis;

  /// No description provided for @graderVerticalAxis.
  ///
  /// In es, this message translates to:
  /// **'Eje Vertical (Sup / Inf)'**
  String get graderVerticalAxis;

  /// No description provided for @graderPsa10.
  ///
  /// In es, this message translates to:
  /// **'PSA 10 Gem Mint Candidate'**
  String get graderPsa10;

  /// No description provided for @graderPsa9.
  ///
  /// In es, this message translates to:
  /// **'PSA 9 Mint Candidate'**
  String get graderPsa9;

  /// No description provided for @graderPsa8.
  ///
  /// In es, this message translates to:
  /// **'PSA 8 NM-MT Candidate'**
  String get graderPsa8;

  /// No description provided for @graderPsa7.
  ///
  /// In es, this message translates to:
  /// **'PSA 7 o menor'**
  String get graderPsa7;

  /// No description provided for @graderBgs10Black.
  ///
  /// In es, this message translates to:
  /// **'BGS 10 Black Label'**
  String get graderBgs10Black;

  /// No description provided for @graderBgs10Pristine.
  ///
  /// In es, this message translates to:
  /// **'BGS 10 Pristine'**
  String get graderBgs10Pristine;

  /// No description provided for @graderBgs95.
  ///
  /// In es, this message translates to:
  /// **'BGS 9.5 Gem Mint'**
  String get graderBgs95;

  /// No description provided for @graderBgs9.
  ///
  /// In es, this message translates to:
  /// **'BGS 9 Mint'**
  String get graderBgs9;

  /// No description provided for @graderBgs85.
  ///
  /// In es, this message translates to:
  /// **'BGS 8.5 o menor'**
  String get graderBgs85;

  /// No description provided for @graderShareResultButton.
  ///
  /// In es, this message translates to:
  /// **'Compartir Resultado'**
  String get graderShareResultButton;

  /// No description provided for @graderShareMessage.
  ///
  /// In es, this message translates to:
  /// **'Pre-Gradeo AuraDeck: {psa} · {bgs} (H: {h}, V: {v})'**
  String graderShareMessage(String psa, String bgs, String h, String v);

  /// No description provided for @graderDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Medición geométrica orientativa de centrado. No sustituye una calificación oficial de PSA o Beckett (BGS).'**
  String get graderDisclaimer;

  /// No description provided for @graderEdgeLeft.
  ///
  /// In es, this message translates to:
  /// **'Izq'**
  String get graderEdgeLeft;

  /// No description provided for @graderEdgeTop.
  ///
  /// In es, this message translates to:
  /// **'Sup'**
  String get graderEdgeTop;

  /// No description provided for @graderEdgeRight.
  ///
  /// In es, this message translates to:
  /// **'Der'**
  String get graderEdgeRight;

  /// No description provided for @graderEdgeBottom.
  ///
  /// In es, this message translates to:
  /// **'Inf'**
  String get graderEdgeBottom;

  /// No description provided for @goldfishButton.
  ///
  /// In es, this message translates to:
  /// **'Probar Mano (Goldfish)'**
  String get goldfishButton;

  /// No description provided for @goldfishTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo Mazo Fantasma'**
  String get goldfishTitle;

  /// No description provided for @goldfishTurnLabel.
  ///
  /// In es, this message translates to:
  /// **'Turno {turn}'**
  String goldfishTurnLabel(int turn);

  /// No description provided for @goldfishMulliganCount.
  ///
  /// In es, this message translates to:
  /// **'Mulligan #{count}'**
  String goldfishMulliganCount(int count);

  /// No description provided for @goldfishLibraryCount.
  ///
  /// In es, this message translates to:
  /// **'Mazo: {count}'**
  String goldfishLibraryCount(int count);

  /// No description provided for @goldfishHandTitle.
  ///
  /// In es, this message translates to:
  /// **'Mano ({count})'**
  String goldfishHandTitle(int count);

  /// No description provided for @goldfishFieldTitle.
  ///
  /// In es, this message translates to:
  /// **'Campo ({count})'**
  String goldfishFieldTitle(int count);

  /// No description provided for @goldfishNextTurnButton.
  ///
  /// In es, this message translates to:
  /// **'Siguiente turno (+1)'**
  String get goldfishNextTurnButton;

  /// No description provided for @goldfishMulliganButton.
  ///
  /// In es, this message translates to:
  /// **'Mulligan (7)'**
  String get goldfishMulliganButton;

  /// No description provided for @goldfishNewHandButton.
  ///
  /// In es, this message translates to:
  /// **'Reiniciar'**
  String get goldfishNewHandButton;

  /// No description provided for @goldfishKeyCardLabel.
  ///
  /// In es, this message translates to:
  /// **'Carta clave (probabilidad)'**
  String get goldfishKeyCardLabel;

  /// No description provided for @goldfishNextDrawChance.
  ///
  /// In es, this message translates to:
  /// **'Próximo robo: {next}% · Próx. 3 turnos: {three}%'**
  String goldfishNextDrawChance(String next, String three);

  /// No description provided for @goldfishTapToPlayHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una carta de tu mano para bajarla al campo.'**
  String get goldfishTapToPlayHint;

  /// No description provided for @goldfishEmptyDeck.
  ///
  /// In es, this message translates to:
  /// **'Agrega cartas a este mazo para probar manos iniciales.'**
  String get goldfishEmptyDeck;

  /// No description provided for @liveAutoScanActive.
  ///
  /// In es, this message translates to:
  /// **'Detección automática activa: mantén la carta firme dentro del marco'**
  String get liveAutoScanActive;

  /// No description provided for @sendToShowcaseTooltip.
  ///
  /// In es, this message translates to:
  /// **'Enviar a vitrina'**
  String get sendToShowcaseTooltip;

  /// No description provided for @sentToShowcaseMessage.
  ///
  /// In es, this message translates to:
  /// **'{card} enviada a {binder}'**
  String sentToShowcaseMessage(String card, String binder);

  /// No description provided for @tryScannerGuestButton.
  ///
  /// In es, this message translates to:
  /// **'Probar escáner de cartas (Sin cuenta)'**
  String get tryScannerGuestButton;

  /// No description provided for @provisionalDeckTitle.
  ///
  /// In es, this message translates to:
  /// **'Mazo temporal'**
  String get provisionalDeckTitle;

  /// No description provided for @provisionalDeckWarning.
  ///
  /// In es, this message translates to:
  /// **'Modo prueba: estas cartas se borrarán al salir si no las guardas en una cuenta.'**
  String get provisionalDeckWarning;

  /// No description provided for @saveDeckToAccountButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión y guardar'**
  String get saveDeckToAccountButton;

  /// No description provided for @discardProvisionalDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Descartar y salir'**
  String get discardProvisionalDeckButton;

  /// No description provided for @scanHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Escaneos'**
  String get scanHistoryTitle;

  /// No description provided for @scanHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás el precio y la traducción de cada carta que escanees, sin ocupar lugar en tus vitrinas.'**
  String get scanHistoryEmpty;

  /// No description provided for @translateEffectButton.
  ///
  /// In es, this message translates to:
  /// **'Traducir texto (sin internet)'**
  String get translateEffectButton;

  /// No description provided for @scanQueueReadyLabel.
  ///
  /// In es, this message translates to:
  /// **'{count} listas'**
  String scanQueueReadyLabel(int count);

  /// No description provided for @scanMoreCardsButton.
  ///
  /// In es, this message translates to:
  /// **'Abrir cámara para escanear'**
  String get scanMoreCardsButton;

  /// No description provided for @foilDetectedBadge.
  ///
  /// In es, this message translates to:
  /// **'✨ BRILLANTE (FOIL)'**
  String get foilDetectedBadge;

  /// No description provided for @scanAnotherButton.
  ///
  /// In es, this message translates to:
  /// **'Escanear otra'**
  String get scanAnotherButton;

  /// No description provided for @cardsCountLabel.
  ///
  /// In es, this message translates to:
  /// **'{count} cartas'**
  String cardsCountLabel(int count);

  /// No description provided for @discardDeckConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar estas {count} cartas escaneadas? Se perderán si sales sin guardar.'**
  String discardDeckConfirm(int count);

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Vaciar todo el historial de escaneos?'**
  String get clearHistoryConfirm;

  /// No description provided for @clearHistoryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Vaciar historial'**
  String get clearHistoryTooltip;

  /// No description provided for @saveDeckLoggedInButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar en mi cuenta'**
  String get saveDeckLoggedInButton;

  /// No description provided for @mvpPieceLabel.
  ///
  /// In es, this message translates to:
  /// **'Pieza top: {name}'**
  String mvpPieceLabel(String name);

  /// No description provided for @onlineSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Sol Ring, Pikachu, Blue-Eyes...'**
  String get onlineSearchHint;

  /// No description provided for @orExploreFirstLabel.
  ///
  /// In es, this message translates to:
  /// **'o explora primero'**
  String get orExploreFirstLabel;

  /// No description provided for @sourceApiPill.
  ///
  /// In es, this message translates to:
  /// **'API'**
  String get sourceApiPill;

  /// No description provided for @sourcePhysicalPill.
  ///
  /// In es, this message translates to:
  /// **'Física'**
  String get sourcePhysicalPill;

  /// No description provided for @optionalDetailsLabel.
  ///
  /// In es, this message translates to:
  /// **'Detalles opcionales'**
  String get optionalDetailsLabel;

  /// No description provided for @addToShowcaseButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar a vitrina'**
  String get addToShowcaseButton;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @searchByTextButton.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda por texto'**
  String get searchByTextButton;

  /// No description provided for @importPendingScansButton.
  ///
  /// In es, this message translates to:
  /// **'Agregar {count} cartas escaneadas a tu vitrina'**
  String importPendingScansButton(int count);

  /// No description provided for @addToListTooltip.
  ///
  /// In es, this message translates to:
  /// **'Agregar a la lista'**
  String get addToListTooltip;

  /// No description provided for @scannerCardLangLabel.
  ///
  /// In es, this message translates to:
  /// **'Idioma de la carta'**
  String get scannerCardLangLabel;

  /// No description provided for @scannerRateLimitCooldown.
  ///
  /// In es, this message translates to:
  /// **'Límite de consultas — esperando...'**
  String get scannerRateLimitCooldown;

  /// No description provided for @scannerOfflineError.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión — revisa tu red'**
  String get scannerOfflineError;

  /// No description provided for @scannerNoMatchHint.
  ///
  /// In es, this message translates to:
  /// **'Sin coincidencia — ajusta el encuadre o busca manual'**
  String get scannerNoMatchHint;

  /// No description provided for @scannerManualCapture.
  ///
  /// In es, this message translates to:
  /// **'Capturar'**
  String get scannerManualCapture;

  /// No description provided for @scannerManualSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar manual'**
  String get scannerManualSearch;

  /// No description provided for @scannerFinishNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get scannerFinishNormal;

  /// No description provided for @scannerFinishFoil.
  ///
  /// In es, this message translates to:
  /// **'Foil'**
  String get scannerFinishFoil;

  /// No description provided for @scannerPriceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'N/D'**
  String get scannerPriceUnavailable;

  /// No description provided for @scannerEditionFallback.
  ///
  /// In es, this message translates to:
  /// **'Ed. {index}'**
  String scannerEditionFallback(int index);

  /// No description provided for @tabCollection.
  ///
  /// In es, this message translates to:
  /// **'Colección'**
  String get tabCollection;

  /// No description provided for @tabDecks.
  ///
  /// In es, this message translates to:
  /// **'Mazos'**
  String get tabDecks;

  /// No description provided for @comingSoonBadge.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get comingSoonBadge;

  /// No description provided for @scanListTitle.
  ///
  /// In es, this message translates to:
  /// **'Lista de Escaneo'**
  String get scanListTitle;

  /// No description provided for @sendToBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar a Vitrina'**
  String get sendToBinderButton;

  /// No description provided for @sendToDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Enviar a Mazo'**
  String get sendToDeckButton;

  /// No description provided for @selectTargetBinderTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegir Vitrina destino'**
  String get selectTargetBinderTitle;

  /// No description provided for @noCompatibleBinderHint.
  ///
  /// In es, this message translates to:
  /// **'No tienes una vitrina compatible. Crea una nueva para guardar estas cartas.'**
  String get noCompatibleBinderHint;

  /// No description provided for @binderCapacityError.
  ///
  /// In es, this message translates to:
  /// **'No hay suficientes espacios libres en «{binder}» (quedan {remaining}).'**
  String binderCapacityError(String binder, int remaining);

  /// No description provided for @searchInBindersLabel.
  ///
  /// In es, this message translates to:
  /// **'En mis vitrinas'**
  String get searchInBindersLabel;

  /// No description provided for @searchOnlineCatalogLabel.
  ///
  /// In es, this message translates to:
  /// **'Catálogo online'**
  String get searchOnlineCatalogLabel;

  /// No description provided for @scanListPendingBanner.
  ///
  /// In es, this message translates to:
  /// **'Tienes {count} cartas en Lista de Escaneo'**
  String scanListPendingBanner(int count);

  /// No description provided for @openScanListButton.
  ///
  /// In es, this message translates to:
  /// **'Abrir Lista de Escaneo'**
  String get openScanListButton;

  /// No description provided for @chooseScannerGameTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué juego vas a escanear?'**
  String get chooseScannerGameTitle;

  /// No description provided for @preGraderProTeaserTitle.
  ///
  /// In es, this message translates to:
  /// **'PreGrader Óptico (Aura Pro)'**
  String get preGraderProTeaserTitle;

  /// No description provided for @preGraderProTeaserBody.
  ///
  /// In es, this message translates to:
  /// **'Calibra bordes exteriores e interiores con guías de precisión para estimar el centrado PSA 10 y BGS Black Label antes de enviar tus cartas a certificar. Disponible próximamente en Aura Pro.'**
  String get preGraderProTeaserBody;

  /// No description provided for @decksComingSoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Mazos y Playtesting (Próximamente)'**
  String get decksComingSoonTitle;

  /// No description provided for @decksComingSoonBody.
  ///
  /// In es, this message translates to:
  /// **'Muy pronto podrás armar listas competitivas, generar listas de extracción física desde tus Vitrinas y probar manos iniciales con Goldfish Playtester sin mezclar tu colección.'**
  String get decksComingSoonBody;

  /// No description provided for @scanHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Bóveda de Escaneo en Vivo'**
  String get scanHeroTitle;

  /// No description provided for @scanHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Apunta a tus cartas Magic para valuarlas al instante y verlas cobrar vida en tu Lista de Escaneo.'**
  String get scanHeroSubtitle;

  /// No description provided for @scanLootBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Botín valuado listo para guardar!'**
  String get scanLootBannerTitle;

  /// No description provided for @scanLootBannerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tienes {count} cartas ({value}) listas para asegurar en tu Vitrina gratis.'**
  String scanLootBannerSubtitle(int count, String value);

  /// No description provided for @scanMvpLabel.
  ///
  /// In es, this message translates to:
  /// **'MVP: {name}'**
  String scanMvpLabel(String name);

  /// No description provided for @radarTitle.
  ///
  /// In es, this message translates to:
  /// **'Radar AuraDeck'**
  String get radarTitle;

  /// No description provided for @radarFeaturedTag.
  ///
  /// In es, this message translates to:
  /// **'Cartas Destacadas'**
  String get radarFeaturedTag;

  /// No description provided for @radarTrendLabel.
  ///
  /// In es, this message translates to:
  /// **'Tendencia ↑'**
  String get radarTrendLabel;

  /// No description provided for @radarNewsTag.
  ///
  /// In es, this message translates to:
  /// **'Novedades'**
  String get radarNewsTag;

  /// No description provided for @radarNewsTitle.
  ///
  /// In es, this message translates to:
  /// **'PreGrader Óptico & Mazos Goldfish'**
  String get radarNewsTitle;

  /// No description provided for @radarNewsBody.
  ///
  /// In es, this message translates to:
  /// **'Muy pronto mide centrado PSA/BGS y prueba tus mazos directo en tu bóveda.'**
  String get radarNewsBody;

  /// No description provided for @radarEventTag.
  ///
  /// In es, this message translates to:
  /// **'Evento / Partner'**
  String get radarEventTag;

  /// No description provided for @radarEventTitle.
  ///
  /// In es, this message translates to:
  /// **'Torneo Regional Commander'**
  String get radarEventTitle;

  /// No description provided for @radarEventBody.
  ///
  /// In es, this message translates to:
  /// **'Escanea tus cartas en tienda y participa por sobres foil exclusivos.'**
  String get radarEventBody;

  /// No description provided for @bgmOnLabel.
  ///
  /// In es, this message translates to:
  /// **'BGM ON'**
  String get bgmOnLabel;

  /// No description provided for @bgmMutedLabel.
  ///
  /// In es, this message translates to:
  /// **'MUTED'**
  String get bgmMutedLabel;

  /// No description provided for @avgCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Coste: {avg}'**
  String avgCostLabel(String avg);

  /// No description provided for @testDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Probar Mazo'**
  String get testDeckButton;

  /// No description provided for @tapToEquipHint.
  ///
  /// In es, this message translates to:
  /// **'Tu Colección (Toca para equipar)'**
  String get tapToEquipHint;

  /// No description provided for @selectTargetDeckTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegir Mazo destino'**
  String get selectTargetDeckTitle;

  /// No description provided for @createNewDeckButton.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo mazo'**
  String get createNewDeckButton;

  /// No description provided for @noDecksEmptyHint.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primer mazo o envía cartas desde Lista de Escaneo.'**
  String get noDecksEmptyHint;

  /// No description provided for @deckSubBuilder.
  ///
  /// In es, this message translates to:
  /// **'Constructor'**
  String get deckSubBuilder;

  /// No description provided for @deckSubHealth.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get deckSubHealth;

  /// No description provided for @deckSubPlay.
  ///
  /// In es, this message translates to:
  /// **'Jugar'**
  String get deckSubPlay;

  /// No description provided for @deckFormatCommander.
  ///
  /// In es, this message translates to:
  /// **'Commander 100'**
  String get deckFormatCommander;

  /// No description provided for @deckFormatClassic.
  ///
  /// In es, this message translates to:
  /// **'Torneo Clásico 60+15'**
  String get deckFormatClassic;

  /// No description provided for @deckFormatPokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon 60'**
  String get deckFormatPokemon;

  /// No description provided for @deckFormatYugioh.
  ///
  /// In es, this message translates to:
  /// **'Yu-Gi-Oh! 40+15'**
  String get deckFormatYugioh;

  /// No description provided for @deckArchetypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tema / Arquetipo'**
  String get deckArchetypeLabel;

  /// No description provided for @deckCommanderLabel.
  ///
  /// In es, this message translates to:
  /// **'Comandante o Carta Insignia (opcional)'**
  String get deckCommanderLabel;

  /// No description provided for @deckMissingCount.
  ///
  /// In es, this message translates to:
  /// **'Faltan {count}'**
  String deckMissingCount(int count);

  /// No description provided for @deckImportButton.
  ///
  /// In es, this message translates to:
  /// **'Importar'**
  String get deckImportButton;

  /// No description provided for @deckImportHint.
  ///
  /// In es, this message translates to:
  /// **'Pega tu lista (Moxfield / Texto, ej. 1 Sol Ring)'**
  String get deckImportHint;

  /// No description provided for @deckCopyLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Límite de copias alcanzado para este formato.'**
  String get deckCopyLimitReached;

  /// No description provided for @deckZoneFull.
  ///
  /// In es, this message translates to:
  /// **'Esta zona del mazo ya alcanzó su capacidad.'**
  String get deckZoneFull;

  /// No description provided for @deckVaultCoverageTitle.
  ///
  /// In es, this message translates to:
  /// **'Cobertura en tus Vitrinas'**
  String get deckVaultCoverageTitle;

  /// No description provided for @deckMissingCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Faltante: {amount}'**
  String deckMissingCostLabel(String amount);

  /// No description provided for @deckManaCurveTitle.
  ///
  /// In es, this message translates to:
  /// **'Curva de Coste (0 a 6+)'**
  String get deckManaCurveTitle;

  /// No description provided for @deckBalanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Recursos / Hechizos'**
  String get deckBalanceTitle;

  /// No description provided for @deckOwnedVsTotal.
  ///
  /// In es, this message translates to:
  /// **'{owned} / {total} en Bóveda'**
  String deckOwnedVsTotal(int owned, int total);

  /// No description provided for @deckPlayOpenTable.
  ///
  /// In es, this message translates to:
  /// **'Abrir Mesa Goldfish'**
  String get deckPlayOpenTable;

  /// No description provided for @deckGoldfishManaPool.
  ///
  /// In es, this message translates to:
  /// **'Maná: {amount}'**
  String deckGoldfishManaPool(int amount);

  /// No description provided for @deckGoldfishSpendMana.
  ///
  /// In es, this message translates to:
  /// **'Gastar maná'**
  String get deckGoldfishSpendMana;

  /// No description provided for @roleCommander.
  ///
  /// In es, this message translates to:
  /// **'Comandante'**
  String get roleCommander;

  /// No description provided for @roleLand.
  ///
  /// In es, this message translates to:
  /// **'Tierras'**
  String get roleLand;

  /// No description provided for @roleRamp.
  ///
  /// In es, this message translates to:
  /// **'Ramp'**
  String get roleRamp;

  /// No description provided for @roleDraw.
  ///
  /// In es, this message translates to:
  /// **'Robo'**
  String get roleDraw;

  /// No description provided for @roleRemoval.
  ///
  /// In es, this message translates to:
  /// **'Interacción'**
  String get roleRemoval;

  /// No description provided for @roleSynergy.
  ///
  /// In es, this message translates to:
  /// **'Sinergia'**
  String get roleSynergy;

  /// No description provided for @roleSideboard.
  ///
  /// In es, this message translates to:
  /// **'Sideboard'**
  String get roleSideboard;

  /// No description provided for @rolePokemon.
  ///
  /// In es, this message translates to:
  /// **'Pokémon'**
  String get rolePokemon;

  /// No description provided for @roleTrainer.
  ///
  /// In es, this message translates to:
  /// **'Entrenadores'**
  String get roleTrainer;

  /// No description provided for @roleEnergy.
  ///
  /// In es, this message translates to:
  /// **'Energías'**
  String get roleEnergy;

  /// No description provided for @roleMonster.
  ///
  /// In es, this message translates to:
  /// **'Monstruos'**
  String get roleMonster;

  /// No description provided for @roleSpell.
  ///
  /// In es, this message translates to:
  /// **'Mágicas'**
  String get roleSpell;

  /// No description provided for @roleTrap.
  ///
  /// In es, this message translates to:
  /// **'Trampas'**
  String get roleTrap;

  /// No description provided for @deckOwnedInBinderTag.
  ///
  /// In es, this message translates to:
  /// **'En Vitrina: {location}'**
  String deckOwnedInBinderTag(String location);

  /// No description provided for @deckCatalogSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar carta para este rol...'**
  String get deckCatalogSearchHint;

  /// No description provided for @deckStaplesTitle.
  ///
  /// In es, this message translates to:
  /// **'Sugerencias para este rol'**
  String get deckStaplesTitle;

  /// No description provided for @deckSubGuides.
  ///
  /// In es, this message translates to:
  /// **'Guías'**
  String get deckSubGuides;

  /// No description provided for @deckGuideWinconTitle.
  ///
  /// In es, this message translates to:
  /// **'Plan de victoria'**
  String get deckGuideWinconTitle;

  /// No description provided for @deckGuideMulliganTitle.
  ///
  /// In es, this message translates to:
  /// **'Mano inicial (Mulligan)'**
  String get deckGuideMulliganTitle;

  /// No description provided for @deckGuideCombosTitle.
  ///
  /// In es, this message translates to:
  /// **'Combos clave'**
  String get deckGuideCombosTitle;

  /// No description provided for @deckGuideInDeckBadge.
  ///
  /// In es, this message translates to:
  /// **'En tu mazo'**
  String get deckGuideInDeckBadge;

  /// No description provided for @deckGuideUpgradesTitle.
  ///
  /// In es, this message translates to:
  /// **'Mejoras sugeridas'**
  String get deckGuideUpgradesTitle;

  /// No description provided for @deckGuideAnalyzeProButton.
  ///
  /// In es, this message translates to:
  /// **'✨ Analizar combos (Aura AI)'**
  String get deckGuideAnalyzeProButton;

  /// No description provided for @filterFoil.
  ///
  /// In es, this message translates to:
  /// **'Foil'**
  String get filterFoil;

  /// No description provided for @filterUnverified.
  ///
  /// In es, this message translates to:
  /// **'Sin verificar'**
  String get filterUnverified;

  /// No description provided for @quickActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Acciones rápidas'**
  String get quickActionsTitle;

  /// No description provided for @toggleFoilAction.
  ///
  /// In es, this message translates to:
  /// **'Alternar Foil'**
  String get toggleFoilAction;

  /// No description provided for @moveCardAction.
  ///
  /// In es, this message translates to:
  /// **'Mover a página / espacio'**
  String get moveCardAction;

  /// No description provided for @openDetailsAction.
  ///
  /// In es, this message translates to:
  /// **'Abrir ficha / Editar'**
  String get openDetailsAction;

  /// No description provided for @scanToBinderButton.
  ///
  /// In es, this message translates to:
  /// **'Escanear'**
  String get scanToBinderButton;

  /// No description provided for @searchInBinderHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en esta vitrina...'**
  String get searchInBinderHint;

  /// No description provided for @targetSlotFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get targetSlotFree;

  /// No description provided for @targetSlotOccupied.
  ///
  /// In es, this message translates to:
  /// **'Ocupado'**
  String get targetSlotOccupied;

  /// No description provided for @previousCardTooltip.
  ///
  /// In es, this message translates to:
  /// **'Carta anterior'**
  String get previousCardTooltip;

  /// No description provided for @nextCardTooltip.
  ///
  /// In es, this message translates to:
  /// **'Siguiente carta'**
  String get nextCardTooltip;

  /// No description provided for @itemEditTabLabel.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get itemEditTabLabel;

  /// No description provided for @burstScanCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Escáner en ráfaga (Lote)'**
  String get burstScanCardTitle;

  /// No description provided for @burstScanCardHint.
  ///
  /// In es, this message translates to:
  /// **'Escanea varias cartas seguidas sin salir de la cámara. Confirmas la edición exacta de cada una y se acumulan en tu Lista de Escaneo ({count}) para enviarlas juntas a «{name}» o a un mazo.'**
  String burstScanCardHint(int count, String name);

  /// No description provided for @burstScanStartButton.
  ///
  /// In es, this message translates to:
  /// **'Iniciar ráfaga'**
  String get burstScanStartButton;

  /// No description provided for @viewScanListButton.
  ///
  /// In es, this message translates to:
  /// **'Ver Lista de Escaneo ({count})'**
  String viewScanListButton(int count);

  /// No description provided for @galleryScanHint.
  ///
  /// In es, this message translates to:
  /// **'Galería (OCR)'**
  String get galleryScanHint;

  /// No description provided for @scannerDoneButton.
  ///
  /// In es, this message translates to:
  /// **'Listo ({count})'**
  String scannerDoneButton(int count);

  /// No description provided for @scanCarouselHint.
  ///
  /// In es, this message translates to:
  /// **'Toca una carta del carrusel para ampliarla, editarla o guardarla en tu vitrina'**
  String get scanCarouselHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'ja', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
