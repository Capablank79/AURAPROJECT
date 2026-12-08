// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AuraDeck';

  @override
  String get welcomeTitle => 'Your collection deserves its own aura';

  @override
  String get welcomeSubtitle =>
      'Organize, showcase, and share cards and collectibles in a display built for you.';

  @override
  String get selectLanguage => 'CHOOSE YOUR LANGUAGE';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageJapanese => '日本語';

  @override
  String get beginButton => 'Get started';

  @override
  String get continueButton => 'Continue';

  @override
  String get backButton => 'Back';

  @override
  String get chooseCollectionTitle => 'What will you collect?';

  @override
  String get chooseCollectionSubtitle =>
      'Choose a collection to prepare your first free showcase.';

  @override
  String get chooseFamilySubtitle =>
      'Pick a family first. You can create more showcases later.';

  @override
  String get familyCardsTitle => 'Trading cards';

  @override
  String get familyCardsSubtitle =>
      'Magic, Pokémon, Yu-Gi-Oh!, One Piece, Lorcana, Naruto, and any card game.';

  @override
  String get familyObjectsTitle => 'Object collection';

  @override
  String get familyObjectsSubtitle =>
      'Figures, comics, retro video games, statues, and physical items.';

  @override
  String get chooseCardGameTitle => 'Which card game?';

  @override
  String get chooseCardGameSubtitle =>
      'Catalog search and card scanning activate automatically when an official API is available.';

  @override
  String get chooseObjectTypeTitle => 'Which type of objects?';

  @override
  String get chooseObjectTypeSubtitle =>
      'Register your pieces with optimized WebP photography.';

  @override
  String get selectCardGameLabel => 'Card game';

  @override
  String get selectObjectTypeLabel => 'Collection type';

  @override
  String get filterGamesHint => 'Find game…';

  @override
  String get gameMagic => 'Magic: The Gathering';

  @override
  String get gamePokemon => 'Pokémon TCG';

  @override
  String get gameYugioh => 'Yu-Gi-Oh!';

  @override
  String get gameOnePiece => 'One Piece Card Game';

  @override
  String get gameLorcana => 'Disney Lorcana';

  @override
  String get gameDigimon => 'Digimon Card Game';

  @override
  String get gameDragonBall => 'Dragon Ball Super Card Game';

  @override
  String get gameStarWars => 'Star Wars: Unlimited';

  @override
  String get gameFleshAndBlood => 'Flesh and Blood';

  @override
  String get gameNaruto => 'Naruto (Kayou / CCG)';

  @override
  String get gameOtherCard => 'Other card game…';

  @override
  String get objectFigures => 'Figures & statues';

  @override
  String get objectComics => 'Comics & manga';

  @override
  String get objectRetroGames => 'Retro games & consoles';

  @override
  String get objectOther => 'Other collection…';

  @override
  String get customCollectionNameLabel => 'Collection name';

  @override
  String get customCollectionNameHint => 'e.g. Sports cards, regional TCG…';

  @override
  String get capabilitySearchBadge => 'Search';

  @override
  String get capabilityScannerBadge => 'Scanner';

  @override
  String get capabilityManualOnlyBadge => 'Manual only';

  @override
  String get nameYourShowcaseTitle => 'Name your showcase';

  @override
  String get changeSelectionButton => 'Change';

  @override
  String get showcaseIncludesTitle => 'THIS SHOWCASE INCLUDES';

  @override
  String includesCatalogSearch(String collection) {
    return 'Official $collection catalog search';
  }

  @override
  String get includesCameraScanner =>
      'Camera card scanner with on-device reading';

  @override
  String get includesManualWebp =>
      'Optimized WebP photo capture + local title reading';

  @override
  String includesSingleCollectionRule(String collection) {
    return 'Exclusive to $collection items (no mixing)';
  }

  @override
  String namedCollectionSuggestion(String collection) {
    return 'My $collection showcase';
  }

  @override
  String get firstBinderNameLabel => 'Showcase name';

  @override
  String get firstBinderNameHint => 'e.g. My favorite Commanders';

  @override
  String get pokemonBinderSuggestion => 'My Pokémon collection';

  @override
  String get magicBinderSuggestion => 'My favorite Commanders';

  @override
  String get customBinderSuggestion => 'My personal showcase';

  @override
  String get createFreeBinderButton => 'Create my free showcase';

  @override
  String get freeBinderCapacityHint => '360 slots · 2×2 grid · free';

  @override
  String get categoryPokemonDescription => 'Pokémon TCG cards and expansions.';

  @override
  String get categoryMagicDescription => 'Magic: The Gathering cards and sets.';

  @override
  String get categoryCustomDescription =>
      'Figures, comics, video games, retro items, and more.';

  @override
  String selectCategorySemantic(String category) {
    return 'Select $category';
  }

  @override
  String get auraLogoDescription => 'AuraDeck golden sigil and chromatic halo';

  @override
  String get navShowcases => 'My showcases';

  @override
  String get navSearchCollection => 'Search my showcases';

  @override
  String get navSettings => 'Settings';

  @override
  String get auraProBannerTitle => 'Aura Pro';

  @override
  String get auraProBannerSubtitle =>
      'Unlimited showcases and Master Set XL format';

  @override
  String get searchMyShowcasesLabel => 'Search your showcases';

  @override
  String get searchMyShowcasesHint =>
      'Filter by stored card or collectible name';

  @override
  String get noStoredItemsFound => 'No stored items match yet.';

  @override
  String get yourCollection => 'Your showcases';

  @override
  String get collectionSubtitle => 'Every piece has a story. Give it a place.';

  @override
  String binderSummary(String grid, int slots) {
    return '$grid · $slots slots';
  }

  @override
  String emptySlot(int number) {
    return 'Empty slot $number';
  }

  @override
  String get addBinderButton => 'New showcase';

  @override
  String get chooseFirstCollectionButton => 'Create my first collection';

  @override
  String get emptyCollectionTitle => 'Your showcase starts here';

  @override
  String get emptyCollectionMessage =>
      'Choose what to collect and create your first 360-slot showcase for free.';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get createBinderTitle => 'Create a new showcase';

  @override
  String get binderTitleLabel => 'Showcase name';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryPokemon => 'Pokémon';

  @override
  String get categoryMagic => 'Magic';

  @override
  String get categoryCustom => 'Physical objects';

  @override
  String get publicBinderLabel => 'Public showcase';

  @override
  String get publicBinderHint =>
      'Allow read-only viewing through a shared link.';

  @override
  String get createButton => 'Create showcase';

  @override
  String get createBinderError =>
      'Could not create the showcase. Check the details and try again.';

  @override
  String get freeTierLimitTitle => 'Your free showcase is already in use';

  @override
  String get freeTierLimitMessage =>
      'The free plan includes one 360-slot showcase. An additional showcase requires Aura Pro or a binder credit.';

  @override
  String get notNowButton => 'Not now';

  @override
  String get viewAuraProButton => 'View Aura Pro options';

  @override
  String occupiedCount(int occupied, int total) {
    return '$occupied / $total';
  }

  @override
  String estimatedValue(String value) {
    return 'Estimated value: $value';
  }

  @override
  String get visibilityPublic => 'Public';

  @override
  String get visibilityPrivate => 'Private';

  @override
  String get loading => 'Loading';

  @override
  String get unavailableBinder => 'Showcase unavailable';

  @override
  String get shareBinder => 'Share showcase';

  @override
  String shareBinderMessage(String url) {
    return 'View my AuraDeck showcase: https://$url';
  }

  @override
  String pageIndicator(int current, int total) {
    return 'Page $current / $total';
  }

  @override
  String get jumpToPage => 'Jump to a page';

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String get jumpButton => 'Jump';

  @override
  String get addItemButton => 'Add card';

  @override
  String get binderFullButton => 'Showcase full';

  @override
  String get emptyBinderMessage =>
      'This showcase is empty. Tap a pocket to add your first item.';

  @override
  String get publicRestrictedTitle => 'Private or unavailable showcase';

  @override
  String get publicRestrictedMessage =>
      'The owner has not made this showcase public.';

  @override
  String get foilBadge => 'FOIL';

  @override
  String openItem(String name) {
    return 'Open $name';
  }

  @override
  String get itemUnavailable => 'Item unavailable';

  @override
  String conditionValue(String value) {
    return 'Condition: $value';
  }

  @override
  String priceValue(String value) {
    return 'Price: $value';
  }

  @override
  String get sourceTcgdex => 'Pokémon catalog · TCGdex';

  @override
  String get sourceScryfall => 'Magic catalog · Scryfall';

  @override
  String get sourceYgoprodeck => 'Yu-Gi-Oh! catalog · YGOPRODeck';

  @override
  String get sourceUpload => 'Photo entry';

  @override
  String get foilLabel => 'Foil effect';

  @override
  String get foilHint =>
      'Enable the holographic reflection and chromatic lighting.';

  @override
  String get notesLabel => 'Notes';

  @override
  String get saveChangesButton => 'Save changes';

  @override
  String get deleteItemButton => 'Remove from showcase';

  @override
  String get saved => 'Changes saved';

  @override
  String get deleteItemTitle => 'Remove item';

  @override
  String deleteItemMessage(String name) {
    return 'Remove «$name» from this showcase?';
  }

  @override
  String get cancelButton => 'Cancel';

  @override
  String get deleteButton => 'Remove';

  @override
  String get reportItemButton => 'Report item';

  @override
  String get reportReasonTitle => 'Why are you reporting this item?';

  @override
  String get reasonInappropriate => 'Inappropriate content';

  @override
  String get reasonCopyright => 'Copyright infringement';

  @override
  String get reasonSpam => 'Spam or deception';

  @override
  String get reasonOther => 'Other reason';

  @override
  String get reportSubmitted => 'Report submitted for moderation.';

  @override
  String get gyroscopeActive => 'Gyroscopic lighting active. Tilt your device.';

  @override
  String get gyroscopeFallback => 'Static view. No sensor is available.';

  @override
  String itemImageDescription(String name) {
    return 'Image of $name';
  }

  @override
  String get staticViewButton => 'Return to static view';

  @override
  String get previewShineButton => 'Preview shine without a sensor';

  @override
  String addToShowcaseTitle(String name) {
    return 'Add to showcase: $name';
  }

  @override
  String targetPocketBadge(int number) {
    return 'Pocket #$number';
  }

  @override
  String get modeSearchLabel => 'Search';

  @override
  String get modeScanLabel => 'Scan';

  @override
  String get modePhotoLabel => 'Photo';

  @override
  String get lockedCollectionBadge => 'locked';

  @override
  String noCatalogApiNotice(String collection) {
    return 'ⓘ No public catalog is connected for $collection yet. Add your items by photo.';
  }

  @override
  String searchInCollectionHint(String collection) {
    return 'Search $collection…';
  }

  @override
  String onlyCollectionResultsNotice(String collection) {
    return 'Only $collection cards are shown in this showcase.';
  }

  @override
  String collectionMismatchError(String collection) {
    return 'This showcase only accepts $collection items.';
  }

  @override
  String get pocketOccupiedError =>
      'This pocket is already occupied. Choose another slot.';

  @override
  String scannerHeadline(String collection) {
    return 'Scan card · $collection';
  }

  @override
  String get scannerSubtitle =>
      'Capture the card to read its title and look it up in the official catalog.';

  @override
  String get ocrNoTextDetected =>
      'No clear title was detected. You can search by name or upload the photo.';

  @override
  String get searchCardTab => 'Find card';

  @override
  String get physicalObjectTab => 'Physical object';

  @override
  String get searchCardLabel => 'Card name';

  @override
  String get searchCardHint => 'Type to search the catalog';

  @override
  String get catalogOffline => 'Offline. Check your network and try again.';

  @override
  String get catalogRateLimited =>
      'The catalog reached its temporary limit. Try again later.';

  @override
  String get catalogUnavailable => 'The catalog is currently unavailable.';

  @override
  String get searchInstructions => 'Search for a card in the catalog.';

  @override
  String get noResults => 'No cards found with that name.';

  @override
  String get itemNameLabel => 'Item name';

  @override
  String get conditionLabel => 'Condition';

  @override
  String get conditionNm => 'Near mint (NM)';

  @override
  String get conditionLp => 'Lightly played (LP)';

  @override
  String get conditionMp => 'Moderately played (MP)';

  @override
  String get conditionHp => 'Heavily played (HP)';

  @override
  String get estimatedPriceLabel => 'Estimated price';

  @override
  String get imageReady => 'Ready to compress as WebP';

  @override
  String get removeImageButton => 'Remove image';

  @override
  String get galleryButton => 'Gallery';

  @override
  String get cameraButton => 'Camera';

  @override
  String get saveItemButton => 'Save item';

  @override
  String get imagePermissionError =>
      'The image could not be selected. Check permissions.';

  @override
  String get physicalFormRequired => 'Add a name and select an image.';

  @override
  String get imageCompressionError =>
      'We could not compress or store the image.';

  @override
  String get genericError =>
      'We could not load your collection. Please try again.';

  @override
  String get retryButton => 'Retry';

  @override
  String get authSubtitle =>
      'Sign in to save your showcases and access them from any device.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get signInWithEmail => 'Sign in with Email';

  @override
  String get emailLabel => 'Email address';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get emailPasswordRequired =>
      'Enter a valid email address and password.';

  @override
  String get signOutButton => 'Sign out';

  @override
  String get freePlanLabel => 'Free Plan';

  @override
  String get proPlanLabel => 'Aura Pro';

  @override
  String get technicalSheetTitle => 'Technical sheet';

  @override
  String get expansionLabel => 'Expansion';

  @override
  String get cardTypeLabel => 'Type';

  @override
  String get rarityLabel => 'Rarity';

  @override
  String get cardNumberLabel => 'Number';

  @override
  String get manaCostLabel => 'Mana cost';

  @override
  String get statsLabel => 'Power / Toughness';

  @override
  String get loyaltyLabel => 'Loyalty';

  @override
  String get artistLabel => 'Artist';

  @override
  String get rulesTextLabel => 'Rules / abilities text';

  @override
  String get flavorTextLabel => 'Flavor text';

  @override
  String get conditionSealed => 'Sealed';

  @override
  String get itemTypeLabel => 'Category or type (optional)';

  @override
  String get itemTypeHint => 'e.g. Figure, Comic, Graded card';

  @override
  String get confirmAddCardTitle => 'Confirm item';

  @override
  String get isFoilQuestion => 'Foil / Holographic version?';

  @override
  String webpSavingsSummary(String original, String compressed) {
    return 'Optimized WebP: $original → $compressed';
  }

  @override
  String get translateOfflineButton => 'Translate effect offline';

  @override
  String get showOriginalTextButton => 'Show original text';

  @override
  String get tabSheetLabel => 'Details';

  @override
  String get tabAuraAiLabel => 'Aura AI';

  @override
  String get tabShowcaseLabel => 'My Showcase';

  @override
  String get auraAiTitle => 'Aura AI: Combos & Decks';

  @override
  String auraAiRemaining(int remaining, int total) {
    return '$remaining / $total today';
  }

  @override
  String get analyzeSynergiesButton => '✨ Analyze Synergies & Combos';

  @override
  String get auraAiLimitReached =>
      'You reached the 3 daily free analyses. Upgrade to Aura Pro for unlimited insights.';

  @override
  String get auraAiArchetypesTitle => 'Recommended archetypes';

  @override
  String get auraAiCombosTitle => '3 key synergy cards';

  @override
  String get auraAiTacticalTipTitle => 'Tactical tip';

  @override
  String get addToDeckButton => 'Add to a Deck';

  @override
  String get deckBuilderComingSoon =>
      'Deckbuilder will be available in the next update.';

  @override
  String get scannerCameraFallback =>
      'Camera unavailable on this device. Use Gallery to test the scanner.';

  @override
  String get scannerGuideHint =>
      'Align the card title and artwork inside the golden frame.';

  @override
  String get captureCardButton => 'Capture & search';

  @override
  String get publicPreviewButton => 'Public Preview';

  @override
  String get valuationPanelTitle => 'Portfolio Valuation';

  @override
  String get totalPiecesLabel => 'Registered items';

  @override
  String get totalValuationLabel => 'Estimated total value';

  @override
  String get spaceStoreTitle => 'Space Store';

  @override
  String binderCreditsCount(int count) {
    return '$count credits';
  }

  @override
  String get buyExtraBinderButton => 'Get Extra Binder (360 slots)';

  @override
  String get upgradeToProButton => 'Upgrade to Aura Pro';

  @override
  String get purchaseCompletedMessage =>
      'Simulated purchase applied to your account.';

  @override
  String get adminModeLabel => 'Admin audit mode';

  @override
  String get moderationPanelTitle => 'Moderation Panel';

  @override
  String get moderationEmptyMessage => 'No reports pending review.';

  @override
  String get dismissReportButton => 'Dismiss';

  @override
  String get markReviewedButton => 'Mark reviewed';

  @override
  String get countryCurrencyTitle => 'Country & Currency';

  @override
  String get countryLabel => 'Country';

  @override
  String get selectCountryPrompt => 'Select your country';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get searchCountryHint => 'Search country...';

  @override
  String get searchCurrencyHint => 'Search currency (e.g. USD, CLP, EUR)...';

  @override
  String get currencyAutoUpdatedHint =>
      'Picking your country sets its default currency, and you can switch to USD, CLP, or any currency anytime.';

  @override
  String get spaceBankTitle => 'Space Bank';

  @override
  String get allocatedSlotsLabel => 'In active showcases';

  @override
  String get availableSlotsLabel => 'Available spaces';

  @override
  String get spaceBankHint =>
      'You choose which showcase to assign your available spaces to.';

  @override
  String get buySingleSheetButton => 'Add +1 Sheet (9 spaces)';

  @override
  String get buyTenSheetsButton => 'Pack +10 Sheets (90 spaces)';

  @override
  String get upgradeToProAnnualButton => 'Aura Pro Annual (Unlimited)';

  @override
  String remainingSlotsBanner(int count) {
    return '$count spaces remaining';
  }

  @override
  String get collectionCompleteBadge => 'Complete Collection';

  @override
  String get completeCollectionButton => 'Collection complete?';

  @override
  String completeCollectionConfirm(int used, int released) {
    return 'This showcase will resize to its $used occupied spaces and the remaining $released spaces will return to your Space Bank.';
  }

  @override
  String get yesCompleteButton => 'Yes, complete';

  @override
  String get editBinderTitle => 'Edit showcase';

  @override
  String get manageSpacesTitle => 'Manage spaces (max 900)';

  @override
  String get addSheetFromBankButton => '+1 Sheet (+9)';

  @override
  String get releaseEmptySheetButton => '-1 Sheet (-9)';

  @override
  String get deleteBinderButton => 'Delete showcase';

  @override
  String deleteBinderConfirm(String title, int slots) {
    return '\"$title\" will be deleted and all $slots spaces will return to your Space Bank.';
  }

  @override
  String get notEnoughBankSpaces =>
      'Not enough spaces in your Space Bank. Get sheets in Settings.';

  @override
  String get navDecks => 'Decks';

  @override
  String get apiPolicyBannerTitle => 'Physical Authenticity Policy';

  @override
  String get apiPolicyBannerBody =>
      'This showcase certifies camera-scanned cards. Adding from API search (mockup/reference mode) publicly marks the card as \'API · Unverified\'.';

  @override
  String get apiConfirmWarningTitle => 'API insert without physical scan';

  @override
  String get apiConfirmWarningBody =>
      'This card will carry the public \'API · NO PHYSICAL\' badge so visitors know it has not been camera-scanned. It cannot be listed for sale or trade.';

  @override
  String get apiUnverifiedBadge => 'API · NO PHYSICAL';

  @override
  String get apiReferenceWatermark => 'API REFERENCE · UNVERIFIED';

  @override
  String get physicalVerifiedBadge => 'PHYSICAL';

  @override
  String get physicalVerifiedBanner =>
      'Physical ownership verified via optical scanner or photo.';

  @override
  String get apiUnverifiedBannerTitle =>
      'Public notice: No verified physical copy';

  @override
  String get apiUnverifiedBannerBody =>
      'Added from API search as a reference. Excluded from verified valuation and cannot be traded or sold.';

  @override
  String get verifyWithScannerButton => '📷 I own it now: Verify with scanner';

  @override
  String get verifiedSuccessMessage =>
      'Item verified as a scanned physical copy!';

  @override
  String get trustBadgeFullPhysical => '🛡️ 100% Scanned Physical';

  @override
  String trustBadgeHasApi(int count) {
    return '☁️ $count unverified via API';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterPhysicalOnly => '📸 Physical Only';

  @override
  String get filterForTrade => '🔄 For Trade';

  @override
  String get filterForSale => '💲 For Sale';

  @override
  String get tradeStatusLabel => 'Tradelist status';

  @override
  String get tradeStatusNone => 'Collection only';

  @override
  String get tradeStatusForTrade => 'Available for trade';

  @override
  String get tradeStatusForSale => 'For sale';

  @override
  String get tradeStatusWishlistApi => 'API Reference (No physical)';

  @override
  String get tradeBadgeShort => 'TRADE';

  @override
  String get saleBadgeShort => 'SALE';

  @override
  String get apiCannotTradeMessage =>
      'Unscanned API references cannot be listed for trade or sale.';

  @override
  String get slabGraderLabel => 'Grading company (Slab)';

  @override
  String get slabNoneOption => 'Ungraded (Raw)';

  @override
  String get slabScoreLabel => 'Grade';

  @override
  String get slabCertLabel => 'Cert #';

  @override
  String get purchaseCostLabel => 'Purchase cost';

  @override
  String get roiLabel => 'Net gain (ROI)';

  @override
  String get slabsCountLabel => 'Certified Slabs';

  @override
  String get tradelistCountLabel => 'In Tradelist';

  @override
  String get apiReferencesCountLabel => 'API references (unverified)';

  @override
  String get gridFormatLabel => 'Grid format';

  @override
  String get grid2x2Option => '2×2 Compact (4 per sheet)';

  @override
  String get grid3x3Option => '3×3 Standard (9 per sheet)';

  @override
  String get grid4x3ProOption => '4×3 Master XL (12 per sheet · Pro)';

  @override
  String get gridProRequiredMessage =>
      'The panoramic 4×3 grid (12 per sheet) requires Aura Pro.';

  @override
  String pocketRangeIndicator(int start, int end) {
    return 'Pockets #$start – #$end';
  }

  @override
  String get dragSwapHint => 'Long-press any item to drag and swap pockets';

  @override
  String get positionsSwappedMessage => 'Pocket positions updated.';

  @override
  String get qrPosterButton => 'Tournament QR Poster';

  @override
  String get qrPosterTitle => 'Showcase QR Card';

  @override
  String get qrPosterTopGems => 'TOP VERIFIED PHYSICAL PIECES';

  @override
  String get shareQrLinkButton => 'Share QR link';

  @override
  String get decksTitle => 'Deck Builder';

  @override
  String get decksSubtitle =>
      'Cross-check your lists against your verified physical showcases.';

  @override
  String get newDeckButton => 'New deck';

  @override
  String get createDeckTitle => 'Create new deck';

  @override
  String get deckNameLabel => 'Deck name';

  @override
  String get deckFormatLabel => 'Format (e.g. Commander, Standard)';

  @override
  String get importExportDeckButton => 'Import / Export';

  @override
  String get deckIoHint =>
      'One card per line (e.g. 1 Sol Ring or 4 Lightning Bolt)';

  @override
  String get applyDecklistButton => 'Apply list';

  @override
  String get copyDecklistButton => 'Copy list';

  @override
  String get deckCopiedMessage => 'Decklist copied to clipboard.';

  @override
  String ownedInShowcaseBadge(int count, String location) {
    return '✓ Owned ($count): $location';
  }

  @override
  String missingFromShowcasesBadge(String price) {
    return '✗ Missing in showcases · Est. $price';
  }

  @override
  String get ownedVsTotalLabel => 'Owned in showcases';

  @override
  String get missingCostLabel => 'Missing cost';

  @override
  String get manaCurveTitle => 'Cost curve';

  @override
  String get addCardToDeckHint => 'Add card to deck…';

  @override
  String addedToDeckMessage(String name, String deck) {
    return 'Added \"$name\" to \"$deck\".';
  }

  @override
  String get selectDeckTitle => 'Select target deck';

  @override
  String get noDecksYetMessage =>
      'No decks created yet. Create your first deck to link your cards.';

  @override
  String get scannerZoneTitleLabel => 'TITLE';

  @override
  String get scannerZoneSetLabel => 'SET · NO.';

  @override
  String get scannerStreamActiveBadge => '⚡ LIVE OPTICAL STREAM';

  @override
  String scannerVariantSelectorLabel(int count) {
    return 'Detected printings ($count)';
  }

  @override
  String scannerCenteringLabel(String ratio, String grade) {
    return 'Pre-Grading · Centering $ratio ($grade)';
  }

  @override
  String get proofSnapshotSavedBadge => '📸 Physical proof captured';

  @override
  String get viewOfficialArtToggle => 'Official Art';

  @override
  String get viewProofPhotoToggle => 'Scanned Photo';

  @override
  String get trashBinTitle => 'Trash Bin';

  @override
  String get trashBinSubtitle =>
      'Deleted items are kept here safely. Restore them to their pocket or empty permanently.';

  @override
  String get trashBinEmptyMessage => 'Trash bin is empty.';

  @override
  String trashBinCountBadge(int count) {
    return 'Trash ($count)';
  }

  @override
  String get moveToTrashButton => 'Move to trash';

  @override
  String moveToTrashConfirm(String name) {
    return '\"$name\" will leave its pocket and move to the Trash Bin (you can restore it anytime).';
  }

  @override
  String movedToTrashMessage(String name) {
    return '\"$name\" moved to trash.';
  }

  @override
  String get undoButton => 'Undo';

  @override
  String get restoreFromTrashButton => 'Restore';

  @override
  String restoredFromTrashMessage(String name, int pocket) {
    return '\"$name\" restored to pocket #$pocket.';
  }

  @override
  String get permanentDeleteButton => 'Delete forever';

  @override
  String get emptyTrashButton => 'Empty trash';

  @override
  String emptyTrashConfirm(int count) {
    return 'Permanently delete all $count items in the trash? This cannot be undone.';
  }

  @override
  String get trashDropZoneHint => '🗑️ Drop here to send to Trash';

  @override
  String trashOriginLabel(String binder, int pocket) {
    return 'From: $binder · Pocket #$pocket';
  }

  @override
  String get deckGameTypeLabel => 'Deck game';

  @override
  String get deleteDeckButton => 'Delete deck';

  @override
  String get deckFilterAll => 'All';

  @override
  String get deckFilterOwned => '✓ In Showcases';

  @override
  String get deckFilterMissing => '✗ Missing';

  @override
  String get pullListButton => 'Pull List';

  @override
  String get pullListTitle => 'Physical Locator · Pull List';

  @override
  String get pullListSubtitle =>
      'Exact binder & pocket location for every owned physical card in this deck:';

  @override
  String get pullListEmpty =>
      'No physical cards from this deck are located in your showcases yet.';

  @override
  String get openInShowcaseTooltip => 'Open item in showcase';

  @override
  String get editProfileButton => 'Edit profile';

  @override
  String get displayNameLabel => 'Display name';

  @override
  String get tradeContactLabel => 'Tradelist contact (e.g. @handle / Discord)';

  @override
  String get tradeContactHint =>
      'Shown on your public showcases to coordinate trades or sales';

  @override
  String contactSellerButton(String handle) {
    return 'Contact ($handle)';
  }

  @override
  String contactCopiedMessage(String handle) {
    return 'Contact \"$handle\" copied to clipboard.';
  }

  @override
  String get costBasisLabel => 'Cost basis';

  @override
  String get preGraderTitle => 'PSA / BGS Pre-Grader';

  @override
  String get preGraderSubtitle =>
      'Measure your card centering with precision guides before submitting for grading.';

  @override
  String get preGraderOpenButton => 'Measure Centering (PSA / BGS)';

  @override
  String graderQuotaRemaining(int remaining, int total) {
    return '$remaining / $total free checks today';
  }

  @override
  String get graderQuotaUnlimited => 'Unlimited checks (Pro)';

  @override
  String get graderQuotaExhaustedTitle => 'Daily limit reached';

  @override
  String get graderQuotaExhaustedMessage =>
      'You used your 2 free pre-grades today. Upgrade to Aura Pro Annual for unlimited centering checks.';

  @override
  String get graderSampleButton => 'Sample Card';

  @override
  String get graderCalibrateHint =>
      'Align the cyan frame (card edges) and gold frame (printed border).';

  @override
  String get graderModeCalibrate => 'Calibrate';

  @override
  String get graderModeZoom => 'Zoom / Loupe';

  @override
  String get graderOuterBorder => 'Outer Frame';

  @override
  String get graderInnerBorder => 'Inner Frame';

  @override
  String get graderEvaluateButton => 'Calculate Centering';

  @override
  String get graderHorizontalAxis => 'Horizontal Axis (Left / Right)';

  @override
  String get graderVerticalAxis => 'Vertical Axis (Top / Bottom)';

  @override
  String get graderPsa10 => 'PSA 10 Gem Mint Candidate';

  @override
  String get graderPsa9 => 'PSA 9 Mint Candidate';

  @override
  String get graderPsa8 => 'PSA 8 NM-MT Candidate';

  @override
  String get graderPsa7 => 'PSA 7 or lower';

  @override
  String get graderBgs10Black => 'BGS 10 Black Label';

  @override
  String get graderBgs10Pristine => 'BGS 10 Pristine';

  @override
  String get graderBgs95 => 'BGS 9.5 Gem Mint';

  @override
  String get graderBgs9 => 'BGS 9 Mint';

  @override
  String get graderBgs85 => 'BGS 8.5 or lower';

  @override
  String get graderShareResultButton => 'Share Result';

  @override
  String graderShareMessage(String psa, String bgs, String h, String v) {
    return 'AuraDeck Pre-Grade: $psa · $bgs (H: $h, V: $v)';
  }

  @override
  String get graderDisclaimer =>
      'Orientative geometric centering estimate only. Does not replace official PSA or Beckett (BGS) grading.';

  @override
  String get graderEdgeLeft => 'Left';

  @override
  String get graderEdgeTop => 'Top';

  @override
  String get graderEdgeRight => 'Right';

  @override
  String get graderEdgeBottom => 'Bot';

  @override
  String get goldfishButton => 'Test Hand (Goldfish)';

  @override
  String get goldfishTitle => 'Ghost Deck Playtester';

  @override
  String goldfishTurnLabel(int turn) {
    return 'Turn $turn';
  }

  @override
  String goldfishMulliganCount(int count) {
    return 'Mulligan #$count';
  }

  @override
  String goldfishLibraryCount(int count) {
    return 'Deck: $count';
  }

  @override
  String goldfishHandTitle(int count) {
    return 'Hand ($count)';
  }

  @override
  String goldfishFieldTitle(int count) {
    return 'Battlefield ($count)';
  }

  @override
  String get goldfishNextTurnButton => 'Next turn (+1)';

  @override
  String get goldfishMulliganButton => 'Mulligan (7)';

  @override
  String get goldfishNewHandButton => 'Reset';

  @override
  String get goldfishKeyCardLabel => 'Key card (probability)';

  @override
  String goldfishNextDrawChance(String next, String three) {
    return 'Next draw: $next% · Next 3 turns: $three%';
  }

  @override
  String get goldfishTapToPlayHint =>
      'Tap a card in your hand to play it to the field.';

  @override
  String get goldfishEmptyDeck =>
      'Add cards to this deck to test opening hands.';

  @override
  String get liveAutoScanActive => 'Live auto-scan active — point at card';

  @override
  String get sendToShowcaseTooltip => 'Send to showcase';

  @override
  String sentToShowcaseMessage(String card, String binder) {
    return '$card sent to $binder';
  }

  @override
  String get tryScannerGuestButton => 'Try Scanner & Build Deck (No account)';

  @override
  String get provisionalDeckTitle => 'Provisional Deck';

  @override
  String get provisionalDeckWarning =>
      'Temporary deck: if you leave without saving & signing in, it will be lost.';

  @override
  String get saveDeckToAccountButton => 'Save Deck to My Account';

  @override
  String get discardProvisionalDeckButton => 'Don\'t save';

  @override
  String get scanHistoryTitle => 'Scan History';

  @override
  String get scanHistoryEmpty =>
      'Scan cards to check prices and translations without using binder slots.';

  @override
  String get translateEffectButton => 'Translate effect offline';

  @override
  String scanQueueReadyLabel(int count) {
    return '$count ready';
  }

  @override
  String get scanMoreCardsButton => 'Open camera to scan';

  @override
  String get foilDetectedBadge => '✨ FOIL';

  @override
  String get scanAnotherButton => 'Scan another';

  @override
  String cardsCountLabel(int count) {
    return '$count cards';
  }

  @override
  String discardDeckConfirm(int count) {
    return 'Discard these $count scanned cards? They will be lost if you leave without saving.';
  }

  @override
  String get clearHistoryConfirm => 'Clear the entire scan history?';

  @override
  String get clearHistoryTooltip => 'Clear history';

  @override
  String get saveDeckLoggedInButton => 'Save to my account';

  @override
  String mvpPieceLabel(String name) {
    return 'Top piece: $name';
  }

  @override
  String get onlineSearchHint => 'Sol Ring, Pikachu, Blue-Eyes...';

  @override
  String get orExploreFirstLabel => 'or explore first';

  @override
  String get sourceApiPill => 'API';

  @override
  String get sourcePhysicalPill => 'Physical';

  @override
  String get optionalDetailsLabel => 'Optional details';

  @override
  String get addToShowcaseButton => 'Add to showcase';

  @override
  String get navProfile => 'Profile';

  @override
  String get searchByTextButton => 'Text search';

  @override
  String importPendingScansButton(int count) {
    return 'Add $count scanned cards to your showcase';
  }

  @override
  String get addToListTooltip => 'Add to list';

  @override
  String get scannerCardLangLabel => 'Card language';

  @override
  String get scannerRateLimitCooldown => 'Rate limit reached — cooling down...';

  @override
  String get scannerOfflineError => 'No connection — check your network';

  @override
  String get scannerNoMatchHint =>
      'No match found — adjust framing or search manually';

  @override
  String get scannerManualCapture => 'Capture';

  @override
  String get scannerManualSearch => 'Manual search';

  @override
  String get scannerFinishNormal => 'Normal';

  @override
  String get scannerFinishFoil => 'Foil';

  @override
  String get scannerPriceUnavailable => 'N/A';

  @override
  String scannerEditionFallback(int index) {
    return 'Ed. $index';
  }

  @override
  String get tabCollection => 'Collection';

  @override
  String get tabDecks => 'Decks';

  @override
  String get comingSoonBadge => 'Coming soon';

  @override
  String get scanListTitle => 'Scan List';

  @override
  String get sendToBinderButton => 'Send to Showcase';

  @override
  String get sendToDeckButton => 'Send to Deck';

  @override
  String get selectTargetBinderTitle => 'Select Target Showcase';

  @override
  String get noCompatibleBinderHint =>
      'No compatible showcase yet. Create a new one to store these cards.';

  @override
  String binderCapacityError(String binder, int remaining) {
    return 'Not enough free slots in \"$binder\" ($remaining remaining).';
  }

  @override
  String get searchInBindersLabel => 'In my showcases';

  @override
  String get searchOnlineCatalogLabel => 'Online catalog';

  @override
  String scanListPendingBanner(int count) {
    return 'You have $count cards in Scan List';
  }

  @override
  String get openScanListButton => 'Open Scan List';

  @override
  String get chooseScannerGameTitle => 'Which game are you scanning?';

  @override
  String get preGraderProTeaserTitle => 'Optical PreGrader (Aura Pro)';

  @override
  String get preGraderProTeaserBody =>
      'Calibrate outer and inner borders with precision guides to estimate PSA 10 and BGS Black Label centering before submitting cards for grading. Coming soon to Aura Pro.';

  @override
  String get decksComingSoonTitle => 'Decks & Playtesting (Coming Soon)';

  @override
  String get decksComingSoonBody =>
      'Soon you will be able to build competitive deck lists, generate physical pull lists from your Showcases, and test opening hands with Goldfish Playtester without mixing your collection.';

  @override
  String get scanHeroTitle => 'Live Scan Vault';

  @override
  String get scanHeroSubtitle =>
      'Point your camera at Magic cards to appraise them instantly and bring your Scan List to life.';

  @override
  String get scanLootBannerTitle => 'Valued loot ready to save!';

  @override
  String scanLootBannerSubtitle(int count, String value) {
    return 'You have $count cards ($value) ready to secure in your free Showcase.';
  }

  @override
  String scanMvpLabel(String name) {
    return 'MVP: $name';
  }

  @override
  String get radarTitle => 'AuraDeck Radar';

  @override
  String get radarFeaturedTag => 'Featured Cards';

  @override
  String get radarTrendLabel => 'Trending ↑';

  @override
  String get radarNewsTag => 'What\'s New';

  @override
  String get radarNewsTitle => 'Optical PreGrader & Goldfish Decks';

  @override
  String get radarNewsBody =>
      'Soon you can measure PSA/BGS centering and playtest your decks right from your vault.';

  @override
  String get radarEventTag => 'Event / Partner';

  @override
  String get radarEventTitle => 'Regional Commander Tournament';

  @override
  String get radarEventBody =>
      'Scan your cards in-store and enter to win exclusive foil packs.';

  @override
  String get bgmOnLabel => 'BGM ON';

  @override
  String get bgmMutedLabel => 'MUTED';

  @override
  String avgCostLabel(String avg) {
    return 'Avg: $avg';
  }

  @override
  String get testDeckButton => 'Playtest Deck';

  @override
  String get tapToEquipHint => 'Your Collection (Tap to equip)';

  @override
  String get selectTargetDeckTitle => 'Select Target Deck';

  @override
  String get createNewDeckButton => 'Create new deck';

  @override
  String get noDecksEmptyHint =>
      'Create your first deck or send cards from Scan List.';

  @override
  String get deckSubBuilder => 'Builder';

  @override
  String get deckSubHealth => 'Health';

  @override
  String get deckSubPlay => 'Playtest';

  @override
  String get deckFormatCommander => 'Commander 100';

  @override
  String get deckFormatClassic => 'Classic 60+15';

  @override
  String get deckFormatPokemon => 'Pokémon 60';

  @override
  String get deckFormatYugioh => 'Yu-Gi-Oh! 40+15';

  @override
  String get deckArchetypeLabel => 'Theme / Archetype';

  @override
  String get deckCommanderLabel => 'Commander or Ace Card (optional)';

  @override
  String deckMissingCount(int count) {
    return 'Need $count';
  }

  @override
  String get deckImportButton => 'Import';

  @override
  String get deckImportHint =>
      'Paste your decklist (Moxfield / Text, e.g. 1 Sol Ring)';

  @override
  String get deckCopyLimitReached => 'Copy limit reached for this format.';

  @override
  String get deckZoneFull => 'This deck zone has reached its capacity.';

  @override
  String get deckVaultCoverageTitle => 'Showcase Coverage';

  @override
  String deckMissingCostLabel(String amount) {
    return 'Missing: $amount';
  }

  @override
  String get deckManaCurveTitle => 'Cost Curve (0 to 6+)';

  @override
  String get deckBalanceTitle => 'Resources / Spells';

  @override
  String deckOwnedVsTotal(int owned, int total) {
    return '$owned / $total in Vault';
  }

  @override
  String get deckPlayOpenTable => 'Open Goldfish Table';

  @override
  String deckGoldfishManaPool(int amount) {
    return 'Mana: $amount';
  }

  @override
  String get deckGoldfishSpendMana => 'Spend mana';

  @override
  String get roleCommander => 'Commander';

  @override
  String get roleLand => 'Lands';

  @override
  String get roleRamp => 'Ramp';

  @override
  String get roleDraw => 'Draw';

  @override
  String get roleRemoval => 'Interaction';

  @override
  String get roleSynergy => 'Synergy';

  @override
  String get roleSideboard => 'Sideboard';

  @override
  String get rolePokemon => 'Pokémon';

  @override
  String get roleTrainer => 'Trainers';

  @override
  String get roleEnergy => 'Energy';

  @override
  String get roleMonster => 'Monsters';

  @override
  String get roleSpell => 'Spells';

  @override
  String get roleTrap => 'Traps';

  @override
  String deckOwnedInBinderTag(String location) {
    return 'In Showcase: $location';
  }

  @override
  String get deckCatalogSearchHint => 'Search card for this role...';

  @override
  String get deckStaplesTitle => 'Suggested for this role';

  @override
  String get deckSubGuides => 'Guides';

  @override
  String get deckGuideWinconTitle => 'Win Condition';

  @override
  String get deckGuideMulliganTitle => 'Opening Hand (Mulligan)';

  @override
  String get deckGuideCombosTitle => 'Key Combos';

  @override
  String get deckGuideInDeckBadge => 'In deck';

  @override
  String get deckGuideUpgradesTitle => 'Suggested Upgrades';

  @override
  String get deckGuideAnalyzeProButton => '✨ Analyze combos (Aura AI)';

  @override
  String get filterFoil => 'Foil';

  @override
  String get filterUnverified => 'Unverified';

  @override
  String get quickActionsTitle => 'Quick actions';

  @override
  String get toggleFoilAction => 'Toggle Foil';

  @override
  String get moveCardAction => 'Move to page / slot';

  @override
  String get openDetailsAction => 'Open details / Edit';

  @override
  String get scanToBinderButton => 'Scan';

  @override
  String get searchInBinderHint => 'Search in showcase...';

  @override
  String get targetSlotFree => 'Free';

  @override
  String get targetSlotOccupied => 'Occupied';

  @override
  String get previousCardTooltip => 'Previous card';

  @override
  String get nextCardTooltip => 'Next card';

  @override
  String get itemEditTabLabel => 'Edit';

  @override
  String get burstScanCardTitle => 'Burst Scanner (Batch)';

  @override
  String burstScanCardHint(int count, String name) {
    return 'Scan multiple cards in a row without leaving the camera. Confirm each card\'s exact edition and build your Scan List ($count) to send together to \"$name\" or a deck.';
  }

  @override
  String get burstScanStartButton => 'Start burst';

  @override
  String viewScanListButton(int count) {
    return 'View Scan List ($count)';
  }

  @override
  String get galleryScanHint => 'Gallery (OCR)';

  @override
  String scannerDoneButton(int count) {
    return 'Done ($count)';
  }

  @override
  String get scanCarouselHint =>
      'Tap a card in the carousel to enlarge, edit, or save it to your showcase';
}
