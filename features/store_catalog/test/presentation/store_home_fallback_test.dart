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

void main() {
  late EventBus bus;

  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<void> pumpHome(WidgetTester tester, StoreCatalogCubit cubit) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());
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

  testWidgets('a store with one featured pick opens on it as the hero, '
      'and the listing is not called for it', (tester) async {
    // allProducts throws: if the home reached for the listing, the screen
    // would fail instead of showing the pick the server sent.
    final cubit = StoreCatalogCubit(
      repository: _ThrowingListing(featured: const [_product]),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await pumpHome(tester, cubit);

    // The pick is the full-bleed hero, so it is not repeated in a grid and no
    // heading is drawn for a section that has nothing left in it.
    expect(find.byKey(const Key('store_home.hero')), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('المنتجات'), findsNothing);
    expect(find.text('لسه مفيش منتجات'), findsNothing);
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
}
