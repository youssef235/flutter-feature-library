import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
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

    // The store's name is the brand in the app bar and the headline of the
    // opener block, so it appears twice by design.
    expect(find.text('ستايل هب'), findsNWidgets(2));
    expect(find.byKey(const Key('store_home.opener')), findsOneWidget);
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
    // Brand in the app bar plus the headline of the opener block.
    expect(find.text('متجر يوسف'), findsNWidgets(2));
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
    expect(find.byKey(const Key('store_home.opener')), findsNothing);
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
    expect(find.text('اتضاف للسلة'), findsOneWidget);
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
    expect(find.text('نتائج مقترحة'), findsOneWidget);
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
  testWidgets('a flash sale whose end has passed says it is over instead of '
      'three 00:00:00 chips', (tester) async {
    final ended = StoreCatalogCubit(
      repository: _EndedFlashRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => ended.load());
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: ended,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('عروض الفلاش'), findsOneWidget);
    expect(find.byKey(const Key('flash.ended')), findsOneWidget);
    expect(find.text('انتهى العرض'), findsOneWidget);
    // The chips are gone, so no ٠٠ boxes are drawn.
    expect(find.text('٠٠'), findsNothing);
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
}

/// The store whose flash sale ended two hours ago.
class _EndedFlashRepository implements StoreCatalogRepository {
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
      flashProducts: h.flashProducts,
      flashEndsAt: DateTime.now().subtract(const Duration(hours: 2)),
      newProducts: h.newProducts,
    );
  }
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
