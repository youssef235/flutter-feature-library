import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cat = StoreAdminCategory(id: 'scat-a', name: 'أحذية');

List<StoreAdminProduct> _products(int n) => [
  for (var i = 1; i <= n; i++)
    StoreAdminProduct(
      id: 'sp-$i',
      categoryId: 'scat-a',
      name: 'منتج رقم $i',
      price: 100 + i.toDouble(),
      brand: i.isEven ? 'ماركة زوجية' : 'ماركة فردية',
    ),
];

Future<void> _mount(WidgetTester t, List<StoreAdminProduct> products) async {
  t.view.physicalSize = const Size(1200, 2400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      home: StoreAdminScreen.create(
        repository: FakeStoreAdminRepository(
          categories: const [_cat],
          products: products,
        ),
        appId: 'app1',
      ),
    ),
  );
  await t.pumpAndSettle();
  await t.tap(find.text('المنتجات'));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('a long list is split into pages of ten', (tester) async {
    await _mount(tester, _products(25));
    expect(find.byKey(const Key('table-page-label')), findsOneWidget);
    expect(find.text('1–10 من 25'), findsOneWidget);
    expect(find.text('منتج رقم 1'), findsOneWidget);
    expect(find.text('منتج رقم 11'), findsNothing);

    await tester.tap(find.byKey(const Key('table-next')));
    await tester.pumpAndSettle();
    expect(find.text('11–20 من 25'), findsOneWidget);
    expect(find.text('منتج رقم 11'), findsOneWidget);

    await tester.tap(find.byKey(const Key('table-next')));
    await tester.pumpAndSettle();
    expect(find.text('21–25 من 25'), findsOneWidget);
    expect(find.text('منتج رقم 25'), findsOneWidget);

    await tester.tap(find.byKey(const Key('table-prev')));
    await tester.pumpAndSettle();
    expect(find.text('11–20 من 25'), findsOneWidget);
  });

  testWidgets('a short list shows no pager', (tester) async {
    await _mount(tester, _products(3));
    expect(find.byKey(const Key('table-page-label')), findsNothing);
    expect(find.text('منتج رقم 3'), findsOneWidget);
  });

  testWidgets('search narrows the rows and says when nothing matches', (
    tester,
  ) async {
    await _mount(tester, _products(25));
    await tester.enterText(find.byKey(const Key('search-products')), 'زوجية');
    await tester.pumpAndSettle();
    expect(find.text('منتج رقم 2'), findsOneWidget);
    expect(find.text('منتج رقم 1'), findsNothing);
    expect(find.text('1–10 من 12'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-products')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('table-no-match')), findsOneWidget);
  });

  testWidgets('a product row shows its picture slot', (tester) async {
    await _mount(tester, _products(2));
    expect(find.byIcon(Icons.inventory_2_outlined), findsAtLeastNWidgets(2));
  });
}
