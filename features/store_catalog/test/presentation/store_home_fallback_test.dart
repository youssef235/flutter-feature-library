import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A store whose home has no flash and no new items, but does have products.
final class _NoNewHome implements StoreCatalogRepository {
  _NoNewHome(this.items, {this.featured = const []});

  final List<StoreProduct> items;
  final List<StoreProduct> featured;

  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [],
    featuredProducts: featured,
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async => items;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Featured picks on the home, and a listing call that would blow up: proves
/// the fallback row comes from the home bundle alone.
final class _ThrowingListing implements StoreCatalogRepository {
  _ThrowingListing({required this.featured});

  final List<StoreProduct> featured;

  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [],
    featuredProducts: featured,
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async =>
      throw const StoreCatalogException(
        'LISTING_UNUSED',
        'should not be called',
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _product = StoreProduct(
  id: 'sp-1',
  categoryId: 'scat-shoes',
  name: 'سنيكرز إير رانر',
  brand: 'ستايل',
  description: 'حذاء خفيف',
  price: 1499,
  rating: 4.6,
  ratingCount: 120,
  soldCount: 40,
);

const _second = StoreProduct(
  id: 'sp-2',
  categoryId: 'scat-bags',
  name: 'حقيبة جلد',
  brand: 'ستايل',
  description: 'حقيبة سوداء',
  price: 899,
  rating: 4.4,
  ratingCount: 60,
  soldCount: 20,
);

const _third = StoreProduct(
  id: 'sp-3',
  categoryId: 'scat-eyewear',
  name: 'نظارة شمس',
  brand: 'ستايل',
  description: 'نظارة سوداء',
  price: 499,
  rating: 4.2,
  ratingCount: 30,
  soldCount: 10,
);

/// A store whose dashboard carries a banner: it must win over the built-in one.
final class _BannerHome implements StoreCatalogRepository {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [],
    featuredProducts: const [_product],
    banner: const StoreBanner(
      imageUrl: 'https://example.invalid/banner.jpg',
      title: 'معاطف المدينة',
      subtitle: 'مجموعة الشتاء ٢٦',
      ctaLabel: '',
    ),
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late EventBus bus;

  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<void> pumpHome(
    WidgetTester tester,
    StoreCatalogCubit cubit, {
    VoidCallback? onEmptyStoreAction,
  }) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreHomeScreen(
            config: StoreCatalogConfig(),
            onEmptyStoreAction: onEmptyStoreAction,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('a store with products but no new or flash items shows them '
      'under المنتجات instead of an empty home', (tester) async {
    final cubit = StoreCatalogCubit(
      repository: _NoNewHome(const [_product]),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    expect(find.text('المنتجات'), findsOneWidget);
    expect(find.text('وصل حديثًا'), findsNothing);
    expect(find.text('عروض الفلاش'), findsNothing);
    expect(find.text('لسه مفيش منتجات'), findsNothing);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
  });

  testWidgets('a store with one product keeps the card and gets the built-in '
      'banner', (tester) async {
    // allProducts throws: if the home reached for the listing, the screen
    // would fail instead of showing the pick the server sent.
    final cubit = StoreCatalogCubit(
      repository: _ThrowingListing(featured: const [_product]),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    // The banner is built in now: a store with fewer than three products has
    // no product to fill the hero, and the owner asked for a default banner
    // instead of a page that opens on nothing. The product stays a card.
    expect(find.byKey(const Key('store_home.hero')), findsOneWidget);
    expect(find.text('متجر يوسف'), findsWidgets);
    expect(find.text('تصفّح الأقسام'), findsOneWidget);
    expect(find.text('المنتجات'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('لسه مفيش منتجات'), findsNothing);
  });

  testWidgets('a store with three products keeps the hero, and its product '
      'leaves the grid', (tester) async {
    final cubit = StoreCatalogCubit(
      repository: _ThrowingListing(
        featured: const [_product, _second, _third],
      ),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    expect(find.byKey(const Key('store_home.hero')), findsOneWidget);
    // The link says what it does: the hero is a product.
    expect(find.text('شوف المنتج'), findsOneWidget);
    // The hero's product is not repeated below it.
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('حقيبة جلد'), findsOneWidget);
    expect(find.text('نظارة شمس'), findsOneWidget);
  });

  testWidgets('more than eight featured picks are capped at eight', (
    tester,
  ) async {
    final many = [
      for (var i = 0; i < 11; i++)
        StoreProduct(
          id: 'sp-$i',
          categoryId: 'scat-shoes',
          name: 'منتج $i',
          brand: '',
          description: '',
          price: 100.0 + i,
          rating: 4,
          ratingCount: 1,
          soldCount: 0,
        ),
    ];
    final cubit = StoreCatalogCubit(
      repository: _NoNewHome(const [], featured: many),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    expect(cubit.state.latestProducts.length, 8);
    expect(cubit.state.latestProducts.first.id, 'sp-0');
  });

  testWidgets('a store with no products at all keeps the empty state', (
    tester,
  ) async {
    final cubit = StoreCatalogCubit(
      repository: _NoNewHome(const []),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    expect(find.text('لسه مفيش منتجات'), findsOneWidget);
    expect(find.text('المنتجات'), findsNothing);
  });

  testWidgets('an empty store in the owner own preview speaks to the owner '
      'and offers the page where the first product is added', (tester) async {
    var opened = 0;
    final cubit = StoreCatalogCubit(
      repository: _NoNewHome(const []),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit, onEmptyStoreAction: () => opened++);

    // The owner's words, not the customer's «ارجع تاني قريب».
    expect(find.text('المتجر لسه مفيش فيه منتجات'), findsOneWidget);
    expect(find.text('ارجع تاني قريب، أو اتفرج على الأقسام فوق.'), findsNothing);

    // And the button really goes somewhere.
    await tester.tap(find.text('افتح صفحة المنتجات'));
    await tester.pump();
    expect(opened, 1);
  });

  testWidgets('a dashboard banner wins over the built-in one', (tester) async {
    final cubit = StoreCatalogCubit(
      repository: _BannerHome(),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    // The owner's own banner: its words, and not the built-in call to action.
    expect(find.text('معاطف المدينة'), findsOneWidget);
    expect(find.text('مجموعة الشتاء ٢٦'), findsOneWidget);
    expect(find.text('تصفّح الأقسام'), findsNothing);
  });
}
