import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

/// A store with three new products, so the home has a hero and a row.
final class _OneProduct implements StoreCatalogRepository {
  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [_product, _second, _third],
    featuredProducts: const [],
  );

  @override
  Future<StoreProduct> product(String productId) async => _product;

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async =>
      StoreReviewSummary(
        productId: productId,
        average: 4.6,
        count: 120,
        distribution: const {5: 0.8, 4: 0.2, 3: 0, 2: 0, 1: 0},
      );

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The cart route the host supplies (rule 11: the catalog never imports the
/// cart), and the two taps that used to go to the wrong screen.
void main() {
  late EventBus bus;

  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  Future<StoreCatalogCubit> pumpHome(WidgetTester tester) async {
    final cubit = StoreCatalogCubit(
      repository: _OneProduct(),
      eventBus: bus,
      cartRoute: '/store-cart',
    );
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        routes: {'/store-cart': (_) => const Text('شاشة السلة')},
        home: BlocProvider.value(
          value: cubit,
          child: const StoreHomeScreen(config: StoreCatalogConfig()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    return cubit;
  }

  testWidgets('the bag in the top bar opens the cart, not the categories', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.tap(find.byKey(const Key('home.cart')));
    await tester.pumpAndSettle();

    expect(find.text('شاشة السلة'), findsOneWidget);
  });

  testWidgets('a product hero opens that product, not the categories', (
    tester,
  ) async {
    final cubit = await pumpHome(tester);

    await tester.tap(find.byKey(const Key('store_home.hero')));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();

    expect(cubit.state.selectedProduct?.id, 'sp-1');
    expect(find.byKey(const Key('store_product.back')), findsOneWidget);
  });

  testWidgets('the add button names its product and nothing else', (
    tester,
  ) async {
    // Measured on the live pharmacy: the button read «ضيف <product> للسلة»
    // and then repeated the whole card text after it.
    final handle = tester.ensureSemantics();
    final cubit = StoreCatalogCubit(
      repository: _OneProduct(),
      eventBus: bus,
      cartRoute: '/store-cart',
    );
    addTearDown(cubit.close);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.load());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreHomeScreen(
            config: const StoreCatalogConfig(),
            onAddToCart: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    final add = find.bySemanticsLabel(RegExp('^ضيف .+ للسلة'));
    expect(add, findsWidgets);
    final label = tester.getSemantics(add.first).label;
    expect(label.endsWith('للسلة'), isTrue, reason: 'got: $label');
    handle.dispose();
  });

  testWidgets('a store with no favourites screen shows no heart', (
    tester,
  ) async {
    // Measured on the live pharmacy app: it has no favourites feature, and
    // every card still carried a heart that did nothing when tapped.
    final handle = tester.ensureSemantics();
    await pumpHome(tester);
    expect(find.bySemanticsLabel(RegExp('للمفضلة')), findsNothing);
    handle.dispose();
  });

  testWidgets(
    'the host word replaces the search hint, and the fallback stays',
    (tester) async {
      // A pharmacy sells medicine, not pieces and brands: the template that
      // mounted the catalog passes the word, and a host that says nothing keeps
      // the feature's own hint rather than an empty bar.
      final cubit = StoreCatalogCubit(
        repository: _OneProduct(),
        eventBus: bus,
        cartRoute: '/store-cart',
      );
      addTearDown(cubit.close);
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.runAsync(() => cubit.load());

      Future<void> pumpWith(String? hint) async {
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: StoreHomeScreen(
                config: const StoreCatalogConfig(),
                searchHint: hint,
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));
      }

      await pumpWith('دور على دوا أو منتج');
      expect(find.text('دور على دوا أو منتج'), findsOneWidget);
      expect(find.text(storeSearchHintFallback), findsNothing);

      await pumpWith(null);
      expect(find.text(storeSearchHintFallback), findsOneWidget);
    },
  );
}
