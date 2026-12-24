import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_catalog/src/store_catalog_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreCatalogCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the home screen renders the design: store name, offer, '
      'chips, flash, new arrivals', (tester) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The store's name is the app bar brand; the hero carries a product.
    expect(find.text('ستايل هب'), findsOneWidget);
    expect(find.byKey(const Key('store_home.hero')), findsOneWidget);
    expect(find.byKey(const Key('home.search')), findsOneWidget);
    expect(find.text('عروض الفلاش'), findsOneWidget);
    expect(find.text('وصل حديثًا'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.textContaining('١٬٤٩٩'), findsWidgets);
    // Category chips go through ContentImage (imageUrl with icon fallback).
    expect(
      find.byWidgetPredicate((w) => w is ContentImage && w.iconKey == 'shoes'),
      findsWidgets,
    );
  });

  testWidgets('a host that previews the store under another name shows it', (
    tester,
  ) async {
    StoreCatalogFeature.storeNameOverride = 'متجر يوسف';
    addTearDown(() => StoreCatalogFeature.storeNameOverride = null);
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('متجر يوسف'), findsOneWidget);
    expect(find.text('ستايل هب'), findsNothing);
  });

  testWidgets('a dashboard banner renders its title and button instead of the '
      'built-in offer', (tester) async {
    final withBanner = StoreCatalogCubit(
      repository: _BannerRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => withBanner.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: withBanner,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('عرض الجمعة'), findsOneWidget);
    expect(find.byKey(const Key('store.banner.cta')), findsOneWidget);
    expect(find.byKey(const Key('store_home.hero')), findsOneWidget);
  });

  testWidgets('an empty store shows a message, not blank sections', (
    tester,
  ) async {
    final empty = StoreCatalogCubit(
      repository: _EmptyHomeRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => empty.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: empty,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('عروض الفلاش'), findsNothing);
    // An empty store says what is happening and what to do, not one bare line.
    expect(find.text('لسه مفيش منتجات'), findsOneWidget);
    expect(find.text('المتجر لسه بيجهّز أول منتجاته.'), findsOneWidget);
    expect(find.text('ارجع تاني قريب، أو اتفرج على الأقسام فوق.'), findsOneWidget);
  });

  testWidgets('flash_sale_enabled: no hides the flash section', (tester) async {
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(
            config: StoreCatalogConfig(flashSaleEnabled: false),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('عروض الفلاش'), findsNothing);
    expect(find.text('وصل حديثًا'), findsOneWidget);
  });

  testWidgets('the search bar is a named button, not bare text', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live: the search bar was plain text inside the header group,
    // with no role, so a reader could not tell it opens the search.
    expect(find.bySemanticsLabel(RegExp('ابحث في المتجر')), findsWidgets);
    handle.dispose();
  });

  testWidgets('the product heart says what it does and its state', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live: nothing on the product page mentioned المفضلة at all, so
    // the heart on the photo was invisible to a reader.
    final heart = tester.getSemantics(
      find.byKey(const Key('store_product.heart')),
    );
    // The flip itself is covered by the test above; here the point is that the
    // heart has a name and a state at all.
    expect(heart.label, contains('المفضلة'));
    expect(heart.label, isNot(contains('ضيف')));
    expect(heart.label, isNot(contains('شيل')));
    handle.dispose();
  });

  testWidgets('each colour swatch says which colour it is', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live: the swatches are bare circles in gestures, so the colour
    // row reached the tree as one nameless button.
    expect(find.bySemanticsLabel(RegExp('اللون ')), findsWidgets);
    handle.dispose();
  });

  testWidgets('the quantity steps say what they do', (tester) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live: the two steps are bare icons, and the minus one (disabled
    // at quantity 1) was not in the accessibility tree at all.
    expect(find.bySemanticsLabel('زوّد الكمية'), findsOneWidget);
    expect(find.bySemanticsLabel('قلّل الكمية'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the product screen selects size and adds to cart, emitting '
      'the bus event', (tester) async {
    // A tall phone: the product body is a lazy list, so the color section only
    // builds when it fits in the viewport.
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    final added = expectLater(
      eventBus.on<StoreProductAddedToCart>(),
      emits(isA<StoreProductAddedToCart>()),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('تفاصيل المنتج'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.textContaining('١٬٢٤٠ تقييم'), findsOneWidget);
    expect(find.text('المقاس EU — اختر مقاسك'), findsOneWidget);
    expect(find.text('بنفسجي ليلي'), findsOneWidget);

    await tester.tap(find.text('٤٣'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.textContaining('أضف للسلة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('أضف للسلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await added;
    // No answering hook here, so the screen claims nothing: the old toast
    // said «اتضاف للسلة» even when the add was dropped.
    expect(find.text('اتضاف للسلة'), findsNothing);
  });

  testWidgets('a refused add says so instead of claiming success', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit.addRequest =
        (
          product, {
          required String sizeLabel,
          required String colorLabel,
          required int quantity,
        }) async => false;
    addTearDown(() => cubit.addRequest = null);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.scrollUntilVisible(
      find.textContaining('أضف للسلة'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('أضف للسلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('مقدرناش نضيف للسلة، جرّب تاني'), findsOneWidget);
    expect(find.text('اتضاف للسلة'), findsNothing);
  });

  testWidgets('a landed add says so above the buy bar, not behind it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    cubit.addRequest =
        (
          product, {
          required String sizeLabel,
          required String colorLabel,
          required int quantity,
        }) async => true;
    addTearDown(() => cubit.addRequest = null);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.textContaining('أضف للسلة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('اتضاف للسلة'), findsOneWidget);
    final toast = tester.widget<SnackBar>(find.byType(SnackBar));
    // Floating, with room under it for the bar: pinned to the bottom the
    // sentence was drawn behind the bar and read as a black strip.
    expect(toast.behavior, SnackBarBehavior.floating);
    final margin = toast.margin;
    expect(margin, isA<EdgeInsets>());
    expect((margin! as EdgeInsets).bottom, greaterThanOrEqualTo(72));
  });

  testWidgets('the search screen shows trends, then matching results', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSearchScreen(),
        ),
      ),
    );
    await tester.runAsync(() => cubit.openSearch());
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.text('البحث'), findsOneWidget);
    expect(find.text('ترند دلوقتي'), findsOneWidget);
    // The chips come from this app's own catalog, so the first one is a
    // brand the catalog really has.
    expect(cubit.state.searchTrends, isNotEmpty);
    expect(find.text(cubit.state.searchTrends.first), findsOneWidget);

    await tester.runAsync(() => cubit.search('سنيكرز'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreSearchScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('نتائج البحث'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('سنيكرز تريل برو'), findsOneWidget);
  });

  testWidgets('the search bar opens the search screen; no dead bell', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    expect(find.byIcon(Icons.notifications_outlined), findsNothing);
    await tester.tap(find.byKey(const Key('home.search')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(StoreSearchScreen), findsOneWidget);
  });

  Future<void> pumpProduct(WidgetTester tester, StoreCatalogCubit c) async {
    await tester.runAsync(() => c.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        routes: {'/store-cart': (_) => const Scaffold(body: Text('CART'))},
        home: BlocProvider.value(value: c, child: const StoreProductScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the cart icon is hidden when the host gives no cart route', (
    tester,
  ) async {
    await pumpProduct(tester, cubit);
    expect(find.byKey(const Key('store_product.cart')), findsNothing);
  });

  testWidgets('the cart icon opens the host-supplied cart route', (
    tester,
  ) async {
    final c = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
      cartRoute: '/store-cart',
    );
    await pumpProduct(tester, c);
    await tester.tap(find.byKey(const Key('store_product.cart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('CART'), findsOneWidget);
  });

  testWidgets('the product bag carries the host cart count and moves the '
      'moment the host changes it', (tester) async {
    final count = ValueNotifier<int>(1);
    addTearDown(count.dispose);
    final c = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
      cartRoute: '/store-cart',
    )..cartCount = count;
    await pumpProduct(tester, c);
    expect(
      find.descendant(
        of: find.byKey(const Key('store_product.cart')),
        matching: find.text(arabicDigits('1')),
      ),
      findsOneWidget,
    );

    count.value = 2;
    await tester.pump();

    expect(
      find.descendant(
        of: find.byKey(const Key('store_product.cart')),
        matching: find.text(arabicDigits('2')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the product heart flips at once and asks the host to persist '
      'it; the host can push the real set back', (tester) async {
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    final events = <StoreFavoriteToggleRequested>[];
    final sub = eventBus.on<StoreFavoriteToggleRequested>().listen(events.add);
    addTearDown(sub.cancel);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    await tester.tap(find.byKey(const Key('store_product.heart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(events.single.productId, 'sp-air-runner');
    expect(events.single.favorite, isTrue);

    // The host reports the server refused: the heart goes back.
    cubit.setFavoriteIds({});
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });
  testWidgets('a heart tapped with nobody signed in says why instead of '
      'flipping and reverting', (tester) async {
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    final events = <StoreFavoriteToggleRequested>[];
    final sub = eventBus.on<StoreFavoriteToggleRequested>().listen(events.add);
    addTearDown(sub.cancel);
    cubit.setSignedIn(false);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('store_product.heart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('سجّل دخولك الأول عشان تضيف للمفضلة'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(events, isEmpty);
    expect(cubit.state.favoriteIds, isEmpty);
  });

  testWidgets('every category is in the strip, not only the first four', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The strip scrolls, so a store with more than four sections keeps them.
    for (final name in [
      'أحذية',
      'ملابس رجالي',
      'إكسسوارات',
      'شنط',
      'إلكترونيات',
      'موبايلات',
    ]) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
  });

  testWidgets('the categories screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app. The catalog used to answer in
    // Arabic whatever that choice said.
    addTearDown(AppMoney.reset);
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCategoriesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('الأقسام'), findsWidgets);

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreCategoriesScreen(strings: StoreCatalogStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Categories'), findsWidgets);
    expect(find.text('الأقسام'), findsNothing);
  });

  testWidgets('the season strip counts the products the store really has', (
    tester,
  ) async {
    late int maxDiscount;
    await tester.runAsync(() async {
      await cubit.load();
      final home = await FakeStoreCatalogRepository().home();
      final offers = <StoreProduct>[
        ...home.flashProducts,
        ...home.newProducts,
        ...home.featuredProducts,
      ];
      maxDiscount = offers
          .map((p) => p.discountPercent ?? 0)
          .fold<int>(0, (a, b) => a > b ? a : b);
    });
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCategoriesScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The strip's numbers come from the data: 713 products across the six
    // categories, and the highest discount among the offers the home carries.
    expect(find.textContaining('٧١٣ منتج'), findsOneWidget);
    expect(
      find.textContaining('خصومات لحد ${formatCount(maxDiscount)}٪'),
      findsOneWidget,
    );
    expect(find.textContaining('٢٤٠'), findsNothing);
    expect(find.textContaining('٥٠٪'), findsNothing);
  });

  testWidgets('a card + on a product with sizes opens the page instead of '
      'adding a line with no size', (tester) async {
    await tester.runAsync(() => cubit.load());
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final added = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreHomeScreen(
            config: StoreCatalogConfig(),
            onAddToCart: (p) => added.add(p.id),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // A colour is not a blocker: the watch has colours and no sizes, so its
    // + adds straight away.
    final coloured = find.byKey(const Key('store_card.add.sp-luna-watch'));
    expect(coloured, findsOneWidget);
    await tester.tap(coloured);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(added, ['sp-luna-watch']);

    // The sneakers have sizes: their card + must not drop a line the shop
    // cannot fulfil. Tapped last, so the toast above cannot swallow the tap.
    final sized = find.byKey(const Key('store_card.add.sp-cloud-walk'));
    expect(sized, findsOneWidget);
    await tester.tap(sized);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(added, ['sp-luna-watch']);
    expect(find.text('اختار المقاس واللون'), findsWidgets);
  });

  testWidgets('the rating line opens the reviews when the host has a route', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? loaded;
    final withRoute = StoreCatalogCubit(
      repository: FakeStoreCatalogRepository(),
      eventBus: eventBus,
      reviewsRoute: '/store-reviews',
    )..reviewsLoader = (id) async => loaded = id;
    await tester.runAsync(() => withRoute.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: withRoute,
          child: const StoreProductScreen(),
        ),
        routes: {
          '/store-reviews': (_) => const Scaffold(body: Text('مراجعات')),
        },
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Measured live: the count «(٥١٠ تقييم)» was plain text, so a customer who
    // wanted the reviews had nowhere to tap.
    expect(find.bySemanticsLabel(RegExp('التقييمات')), findsWidgets);
    await tester.tap(find.bySemanticsLabel(RegExp('التقييمات')).first);
    await tester.pumpAndSettle();
    expect(loaded, 'sp-air-runner');
    expect(find.text('مراجعات'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('no reviews route keeps the rating line plain text', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.openProduct('sp-air-runner'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreProductScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel(RegExp('التقييمات')), findsNothing);
    handle.dispose();
  });

}


class _EmptyHomeRepository implements StoreCatalogRepository {
  final _fake = FakeStoreCatalogRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => Function.apply(
    // ignore: avoid_dynamic_calls
    (_fake as dynamic).noSuchMethod,
    [invocation],
  );

  @override
  Future<StoreHome> home() async {
    final h = await _fake.home();
    return StoreHome(
      storeName: h.storeName,
      categories: h.categories,
      flashProducts: const [],
      flashEndsAt: h.flashEndsAt,
      newProducts: const [],
    );
  }
}

class _BannerRepository implements StoreCatalogRepository {
  final _fake = FakeStoreCatalogRepository();

  @override
  dynamic noSuchMethod(Invocation invocation) => Function.apply(
    // Everything but home() is the fake's (a final class, so no subclass).
    // ignore: avoid_dynamic_calls
    (_fake as dynamic).noSuchMethod,
    [invocation],
  );

  @override
  Future<StoreHome> home() async {
    final h = await _fake.home();
    return StoreHome(
      storeName: h.storeName,
      categories: h.categories,
      flashProducts: h.flashProducts,
      flashEndsAt: h.flashEndsAt,
      newProducts: h.newProducts,
      banner: const StoreBanner(
        imageUrl: '',
        title: 'عرض الجمعة',
        ctaLabel: 'تسوّق دلوقتي',
      ),
    );
  }



}
