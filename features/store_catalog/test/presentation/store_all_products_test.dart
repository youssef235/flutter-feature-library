import 'package:app_core/app_core.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// "عرض الكل" on the newest row is a real button: it opens every product in
/// the store, not one category, and the sort chips keep working there.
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

  test('openAll lists products from every category, sorted', () async {
    await cubit.load();
    await cubit.openAll();
    expect(cubit.state.listingAll, isTrue);
    expect(cubit.state.listingStatus, StoreCatalogStatus.ready);
    final products = cubit.state.listingProducts;
    expect(products.length, greaterThan(1));
    expect(
      products.map((p) => p.categoryId).toSet().length,
      greaterThan(1),
      reason: 'every category, not only the first',
    );
    for (var i = 1; i < products.length; i++) {
      expect(
        products[i - 1].soldCount >= products[i].soldCount,
        isTrue,
        reason: 'best selling order',
      );
    }
  });

  test('the sort chips re-sort the all-products list', () async {
    await cubit.load();
    await cubit.openAll();
    await cubit.changeSort(StoreSort.priceDesc);
    expect(cubit.state.listingAll, isTrue);
    final products = cubit.state.listingProducts;
    for (var i = 1; i < products.length; i++) {
      expect(products[i - 1].price >= products[i].price, isTrue);
    }
  });

  testWidgets('tapping عرض الكل opens the all-products screen', (tester) async {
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

    final seeAll = find.byKey(const Key('store_home.see_all'));
    expect(seeAll, findsOneWidget);
    await tester.ensureVisible(seeAll);
    await tester.pump();
    await tester.tap(seeAll);
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(cubit.state.listingAll, isTrue);
    expect(find.text('كل المنتجات'), findsOneWidget);
  });
}
