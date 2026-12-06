import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A store whose home has no flash and no new items, but does have products.
final class _NoNewHome implements StoreCatalogRepository {
  _NoNewHome(this.items);

  final List<StoreProduct> items;

  @override
  Future<StoreHome> home() async => StoreHome(
    storeName: 'متجر يوسف',
    categories: const [],
    flashProducts: const [],
    flashEndsAt: DateTime(2027),
    newProducts: const [],
  );

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async => items;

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
