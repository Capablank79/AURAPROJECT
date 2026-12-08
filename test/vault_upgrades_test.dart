import 'package:aura_deck/core/collections/collection_registry.dart';
import 'package:aura_deck/core/models/binder_model.dart';
import 'package:aura_deck/core/models/item_model.dart';
import 'package:aura_deck/core/providers/app_providers.dart';
import 'package:aura_deck/core/services/ml_kit_service.dart';
import 'package:aura_deck/core/theme/aura_theme.dart';
import 'package:aura_deck/core/utils/tcg_text_translator.dart';
import 'package:aura_deck/features/catalog/domain/scan_card_parser.dart';
import 'package:aura_deck/features/binder/data/mock_binder_repository.dart';
import 'package:aura_deck/features/binder/presentation/widgets/holo_foil_card_widget.dart';
import 'package:aura_deck/features/binder/presentation/widgets/trash_bin_sheet.dart';
import 'package:aura_deck/features/binder/providers/binder_providers.dart';
import 'package:aura_deck/features/catalog/data/catalog_repository.dart';
import 'package:aura_deck/features/catalog/presentation/card_preview_screen.dart';
import 'package:aura_deck/features/catalog/presentation/card_scanner_screen.dart';
import 'package:aura_deck/features/catalog/presentation/catalog_screen.dart';
import 'package:aura_deck/features/catalog/presentation/decks_screen.dart';
import 'package:aura_deck/features/catalog/presentation/provisional_deck_screen.dart';
import 'package:aura_deck/features/catalog/presentation/widgets/scan_list_carousel_tile.dart';
import 'package:aura_deck/features/catalog/presentation/widgets/scan_list_showcase_carousel.dart';
import 'package:aura_deck/features/catalog/presentation/widgets/scanner_ar_hud.dart';
import 'package:aura_deck/features/catalog/providers/catalog_providers.dart';
import 'package:aura_deck/features/catalog/providers/provisional_deck_provider.dart';
import 'package:aura_deck/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('dynamic grid helpers return expected slots and columns', () {
    expect(slotsPerSheetForFormat('2x2'), 4);
    expect(gridCrossAxisCountForFormat('2x2'), 2);

    expect(slotsPerSheetForFormat('3x3'), 9);
    expect(gridCrossAxisCountForFormat('3x3'), 3);

    expect(slotsPerSheetForFormat('4x3'), 12);
    expect(gridCrossAxisCountForFormat('4x3'), 4);
  });

  test('swapItemPositions swaps occupied pockets and moves to empty slot', () async {
    final binder = BinderModel(
      id: 'b-1',
      userId: 'u-1',
      title: 'Vault',
      family: 'cards',
      collectionCode: 'magic',
      gridFormat: '3x3',
      maxSlots: 36,
      isFreeTier: true,
      theme: 'obsidian_gold',
      isPublic: true,
      createdAt: DateTime.utc(2026),
    );
    final itemA = ItemModel(
      id: 'a',
      binderId: 'b-1',
      userId: 'u-1',
      collectionCode: 'magic',
      sourceType: 'api_scryfall',
      name: 'Sol Ring',
      imageUrl: 'mock://a.webp',
      isFoil: false,
      condition: 'NM',
      positionIndex: 0,
      metadata: const {'verification_origin': ItemVerificationOrigin.scanned},
      createdAt: DateTime.utc(2026),
    );
    final itemB = itemA.copyWith(name: 'Arcane Signet', positionIndex: 4);
    final itemBWithId = ItemModel(
      id: 'b',
      binderId: 'b-1',
      userId: 'u-1',
      collectionCode: 'magic',
      sourceType: 'api_scryfall',
      name: itemB.name,
      imageUrl: 'mock://b.webp',
      isFoil: true,
      condition: 'NM',
      positionIndex: 4,
      metadata: const {'verification_origin': ItemVerificationOrigin.scanned},
      createdAt: DateTime.utc(2026),
    );

    final repo = MockBinderRepository(
      binders: [binder],
      items: [itemA, itemBWithId],
    );

    await repo.swapItemPositions(
      binderId: 'b-1',
      fromPosition: 0,
      toPosition: 4,
    );
    var items = await repo.getItems('b-1');
    expect(items.firstWhere((i) => i.id == 'a').positionIndex, 4);
    expect(items.firstWhere((i) => i.id == 'b').positionIndex, 0);

    await repo.swapItemPositions(
      binderId: 'b-1',
      fromPosition: 4,
      toPosition: 8,
    );
    items = await repo.getItems('b-1');
    expect(items.firstWhere((i) => i.id == 'a').positionIndex, 8);
  });

  test('portfolioValuation excludes API unverified items and computes ROI & slabs', () async {
    SharedPreferences.setMockInitialValues({'locale': 'es'});
    final prefs = await SharedPreferences.getInstance();

    final binder = BinderModel(
      id: 'b-roi',
      userId: 'u-1',
      title: 'Vault',
      family: 'cards',
      collectionCode: 'pokemon',
      gridFormat: '3x3',
      maxSlots: 36,
      isFreeTier: true,
      theme: 'obsidian_gold',
      isPublic: true,
      createdAt: DateTime.utc(2026),
    );
    final physicalSlab = ItemModel(
      id: 'i-phys',
      binderId: 'b-roi',
      userId: 'u-1',
      collectionCode: 'pokemon',
      sourceType: 'user_upload',
      name: 'Charizard ex',
      imageUrl: 'mock://zard.webp',
      isFoil: true,
      condition: 'NM',
      estimatedPrice: 150.0,
      positionIndex: 0,
      metadata: const {
        'verification_origin': ItemVerificationOrigin.scanned,
        'purchase_cost': 100.0,
        'slab_grader': 'PSA',
        'slab_score': '10',
        'trade_status': ItemTradeStatus.forTrade,
      },
      createdAt: DateTime.utc(2026),
    );
    final apiRef = ItemModel(
      id: 'i-api',
      binderId: 'b-roi',
      userId: 'u-1',
      collectionCode: 'pokemon',
      sourceType: 'api_tcgdex',
      name: 'Umbreon VMAX',
      imageUrl: 'mock://umb.webp',
      isFoil: true,
      condition: 'NM',
      estimatedPrice: 900.0,
      positionIndex: 1,
      metadata: const {
        'verification_origin': ItemVerificationOrigin.apiUnverified,
        'trade_status': ItemTradeStatus.forSale,
      },
      createdAt: DateTime.utc(2026),
    );

    expect(apiRef.isPhysicallyVerified, isFalse);
    expect(apiRef.tradeStatus, ItemTradeStatus.wishlistApi);

    final repo = MockBinderRepository(
      binders: [binder],
      items: [physicalSlab, apiRef],
    );
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        binderRepositoryProvider.overrideWithValue(repo),
      ],
    );
    addTearDown(container.dispose);

    final valuation = await container.read(portfolioValuationProvider.future);
    expect(valuation.totalItems, 1);
    expect(valuation.unverifiedApiItems, 1);
    expect(valuation.totalValue, 150.0);
    expect(valuation.costBasis, 100.0);
    expect(valuation.netRoi, 50.0);
    expect(valuation.slabsCount, 1);
    expect(valuation.tradeCount, 1);
  });

  testWidgets('API search warns and stamps card as api_unverified', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      localePreferenceKey: 'es',
      onboardingCompleteKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final binder = BinderModel(
      id: 'b-magic',
      userId: '00000000-0000-0000-0000-000000000010',
      title: 'Magic Vault',
      family: 'cards',
      collectionCode: 'magic',
      gridFormat: '3x3',
      maxSlots: 36,
      isFreeTier: true,
      theme: 'obsidian_gold',
      isPublic: true,
      createdAt: DateTime.utc(2026),
    );
    final repo = MockBinderRepository(binders: [binder]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          binderRepositoryProvider.overrideWithValue(repo),
          catalogRepositoryProvider.overrideWithValue(_StubCatalog()),
          mlKitServiceProvider.overrideWithValue(const MockMlKitService()),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: CatalogScreen(binderId: 'b-magic', positionIndex: 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Sol Ring');
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pumpAndSettle();

    expect(find.text('API'), findsOneWidget);
    await tester.tap(find.text('Agregar a vitrina'));
    await tester.pumpAndSettle();

    final saved = await repo.getItems('b-magic');
    expect(saved.single.isPhysicallyVerified, isFalse);
    expect(saved.single.tradeStatus, ItemTradeStatus.wishlistApi);
  });

  testWidgets('DecksScreen locates verified binder cards and ignores API refs', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      localePreferenceKey: 'es',
      onboardingCompleteKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final demoRepo = MockBinderRepository.demo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          binderRepositoryProvider.overrideWithValue(demoRepo),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: DecksScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Constructor de Mazos'), findsOneWidget);
    expect(
      find.textContaining('✓ Físicas (1): Mis Commanders · P1 #1'),
      findsOneWidget,
    );
  });

  test('ScanCardParser candidate ranker prioritizes exact set and collector number', () {
    final candidates = [
      const CatalogResult(
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'sol-c21',
        name: 'Sol Ring',
        imageUrl: 'mock://c21.webp',
        metadata: {'expansion': 'Commander 2021', 'set_code': 'C21', 'number': '263'},
      ),
      const CatalogResult(
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'sol-cmm',
        name: 'Sol Ring',
        imageUrl: 'mock://cmm.webp',
        metadata: {'expansion': 'Commander Masters', 'set_code': 'CMM', 'number': '399'},
      ),
    ];
    final ranked = ScanCardParser.rankCandidates(
      candidates,
      const CardScanMatch(
        title: 'Sol Ring',
        setCode: 'CMM',
        collectorNumber: '0399',
      ),
    );
    expect(ranked.first.externalId, 'sol-cmm');
  });

  testWidgets('Scanner AR HUD switches printings and toggles Normal/Foil with real prices', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'es'});
    final prefs = await SharedPreferences.getInstance();
    CatalogResult? confirmed;
    bool? confirmedFoil;

    const candidates = [
      CatalogResult(
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'sol-1',
        name: 'Sol Ring',
        imageUrl: 'mock://1.webp',
        estimatedPrice: 10.0,
        metadata: {
          'expansion': 'Alpha',
          'number': '1',
          'priceNormal': 10.0,
          'priceFoil': 25.0,
          'foilOnly': false,
        },
      ),
      CatalogResult(
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        externalId: 'sol-2',
        name: 'Sol Ring',
        imageUrl: 'mock://2.webp',
        estimatedPrice: 20.0,
        metadata: {
          'expansion': 'Masterpiece',
          'number': '24',
          'priceFoil': 20.0,
          'foilOnly': true,
        },
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          locale: const Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: ListView(
              children: [
                ScannerDetectedArHud(
                  candidates: candidates,
                  scanMatch: const CardScanMatch(title: 'Sol Ring'),
                  onConfirm: (sel, foil) {
                    confirmed = sel;
                    confirmedFoil = foil;
                  },
                  onRescan: () {},
                ),
                HolographicItemCard(
                  item: ItemModel(
                    id: 'p1',
                    binderId: 'b1',
                    userId: 'u1',
                    collectionCode: 'magic',
                    sourceType: 'api_scryfall',
                    name: 'Sol Ring',
                    imageUrl: 'mock://official.webp',
                    isFoil: false,
                    condition: 'NM',
                    positionIndex: 0,
                    metadata: const {
                      'verification_origin': ItemVerificationOrigin.scanned,
                      'proof_image_url': 'mock://proof.webp',
                    },
                    createdAt: DateTime.utc(2026),
                  ),
                  isFoil: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Normal'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('Foil'), findsOneWidget);
    await tester.tap(find.text('Agregar carta'));
    await tester.pumpAndSettle();

    expect(confirmed?.externalId, 'sol-2');
    expect(confirmedFoil, isTrue);

    await tester.scrollUntilVisible(
      find.text('Foto Escaneada'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Foto Escaneada'), findsOneWidget);
  });

  test('Trash Bin moves items out of binder, restores to pocket, and empties', () async {
    final repo = MockBinderRepository.demo();
    var binderItems = await repo.getItems('main-binder');
    expect(binderItems, hasLength(1));

    final trashed = await repo.moveItemToTrash('magic-sol-ring');
    expect(trashed?.binderTitle, 'Mis Commanders');
    expect(await repo.getItems('main-binder'), isEmpty);
    expect(await repo.getTrashedItems(), hasLength(1));

    final restored = await repo.restoreItemFromTrash('magic-sol-ring');
    expect(restored.positionIndex, 0);
    expect(await repo.getItems('main-binder'), hasLength(1));
    expect(await repo.getTrashedItems(), isEmpty);

    await repo.moveItemToTrash('magic-sol-ring');
    await repo.emptyTrash();
    expect(await repo.getTrashedItems(), isEmpty);
  });

  testWidgets('showTrashBinSheet renders trashed items with AuraTheme without layout error', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'preferred_language': 'es'});
    final prefs = await SharedPreferences.getInstance();
    final repo = MockBinderRepository.demo();
    await repo.moveItemToTrash('magic-sol-ring');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          binderRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AuraTheme.dark,
          locale: const Locale('es'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showTrashBinSheet(context),
                child: const Text('Open Trash'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Trash'));
    await tester.pumpAndSettle();

    expect(find.text('Anillo solar (Sol Ring)'), findsOneWidget);
    expect(find.text('Restaurar'), findsOneWidget);
  });

  test('TcgTextTranslator masks symbols, normalizes TCG terms, and has offline fallback', () {
    final masked = TcgTextTranslator.maskTokens('{T}: Add {C}{C}.');
    expect(masked.tokens, ['{T}', '{C}', '{C}']);
    expect(masked.masked, '<<0>>: Add <<1>><<2>>.');
    expect(
      TcgTextTranslator.unmaskTokens('<< 0 >>: Agrega <<1>><<2>>.', masked.tokens),
      '{T}: Agrega {C}{C}.',
    );

    expect(
      TcgTextTranslator.postProcess('Busca en tu librería y deshacer.', 'es'),
      'Busca en tu biblioteca y enderezar.',
    );

    expect(
      TcgTextTranslator.fallbackTranslate('{T}: Add {C}{C}.\nDraw two cards.', 'es'),
      '{T}: Agrega {C}{C}.\nRoba dos cartas.',
    );
  });

  testWidgets('DecksScreen opens Pull List physical locator with exact binder slot', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      localePreferenceKey: 'es',
      onboardingCompleteKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final demoRepo = MockBinderRepository.demo();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          binderRepositoryProvider.overrideWithValue(demoRepo),
        ],
        child: const MaterialApp(
          locale: Locale('es'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: DecksScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Lista de Extracción'));
    await tester.pumpAndSettle();

    expect(find.text('Localizador Físico · Lista de Extracción'), findsOneWidget);
    expect(find.text('Mis Commanders · P1 #1'), findsOneWidget);
  });
  testWidgets(
    'CatalogScreen opens CardScannerScreen in 1 tap and BurstScanCard explains batch flow',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        localePreferenceKey: 'es',
        onboardingCompleteKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = MockBinderRepository.demo();
      final binder = (await repo.getBinders()).first;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            binderRepositoryProvider.overrideWithValue(repo),
            catalogRepositoryProvider.overrideWithValue(_StubCatalog()),
          ],
          child: MaterialApp(
            locale: const Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: CatalogScreen(binderId: binder.id, positionIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Agregar a vitrina: ${binder.title}'), findsOneWidget);
      expect(find.text('Bolsillo #1'), findsOneWidget);
      expect(find.text('Escáner en ráfaga (Lote)'), findsOneWidget);
      expect(find.textContaining('Lista de Escaneo (0)'), findsOneWidget);
      expect(find.text('Abrir cámara escáner'), findsNothing);

      // 1-tap direct scanner launch without intermediate confirmation screen.
      await tester.tap(find.text('Escanear').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(CardScannerScreen), findsOneWidget);
    },
  );

  testWidgets(
    'ProvisionalDeckScreen enlarges carousel card to CardPreviewScreen and fits guest footer at 360x640',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      SharedPreferences.setMockInitialValues({
        localePreferenceKey: 'es',
        onboardingCompleteKey: true,
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      // Empty state: no redundant bottom bar buttons.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('es'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ProvisionalDeckScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Descartar y salir'), findsNothing);
      expect(find.text('Iniciar sesión y guardar'), findsNothing);
      expect(find.text('Abrir cámara para escanear'), findsOneWidget);

      // Add 5 scanned cards -> carousel pinned, AppBar "Escanear" shown, list scrolls independently.
      for (var i = 1; i <= 5; i++) {
        container.read(provisionalDeckProvider.notifier).addScannedCard(
          CatalogResult(
            externalId: 'card-$i',
            name: 'Card $i',
            imageUrl: 'mock://card-$i.webp',
            collectionCode: 'magic',
            sourceType: 'api_scryfall',
            estimatedPrice: 2.5 + i,
            metadata: {
              'expansion': 'Commander Masters',
              'type': 'Instant',
              'rarity': 'rare',
              'oracleText': 'Draw $i cards.',
            },
          ),
        );
      }
      await tester.pumpAndSettle();

      expect(find.text('Escanear'), findsOneWidget);
      expect(find.text('Abrir cámara para escanear'), findsNothing);
      expect(find.text('Iniciar sesión y guardar'), findsOneWidget);
      expect(find.text('Descartar y salir'), findsOneWidget);
      expect(find.byType(ScanListShowcaseCarousel), findsOneWidget);

      final carouselTopBefore =
          tester.getTopLeft(find.byType(ScanListShowcaseCarousel)).dy;
      await tester.drag(find.byType(ListView), const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(ScanListShowcaseCarousel)).dy,
        carouselTopBefore,
      );

      // Tap card inside the carousel -> opens large CardPreviewScreen.
      final carouselTap = find.descendant(
        of: find.byType(ScanListCarouselTile),
        matching: find.byType(InkWell),
      ).first;
      await tester.ensureVisible(carouselTap);
      await tester.tap(carouselTap);
      await tester.pumpAndSettle();
      expect(find.byType(CardPreviewScreen), findsOneWidget);
      expect(find.text('Iniciar sesión y guardar'), findsOneWidget);
      expect(find.text('Guardar cambios'), findsOneWidget);
      expect(find.text('Instantáneo'), findsOneWidget);
      expect(find.textContaining('Roba '), findsOneWidget);

      // Navigate to next card with '>' and verify Slab field is removed in Editar.
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      expect(find.text('Certificadora (Slab)'), findsNothing);
    },
  );
}

class _StubCatalog implements CatalogRepository {
  @override
  Future<List<CatalogResult>> search({
    required CatalogProvider provider,
    required String query,
    required String languageCode,
  }) async {
    return const [
      CatalogResult(
        externalId: 'sol-1',
        name: 'Sol Ring',
        imageUrl: 'mock://sol.webp',
        collectionCode: 'magic',
        sourceType: 'api_scryfall',
        estimatedPrice: 2.5,
        metadata: {'expansion': 'Commander Masters'},
      ),
    ];
  }

  @override
  Future<List<CatalogResult>> resolveScanCandidate({
    required CatalogProvider provider,
    required String title,
    String? setCode,
    String? collectorNumber,
    bool isToken = false,
    String? artistName,
    String? powerToughness,
    String? rulesSnippet,
    String? copyrightYear,
    required String cardLanguage,
  }) => search(provider: provider, query: title, languageCode: cardLanguage);
}
