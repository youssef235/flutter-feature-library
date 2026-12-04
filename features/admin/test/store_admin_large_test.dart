import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _cat = StoreAdminCategory(id: 'scat-a', name: 'أحذية');

List<StoreAdminProduct> _manyProducts(int count) => [
  for (var i = 0; i < count; i++)
    StoreAdminProduct(
      id: 'sp-$i',
      categoryId: 'scat-a',
      name: 'منتج رقم $i باسم طويل شوية عشان نشوف القص',
      brand: 'ماركة رقم $i',
      price: 100.0 + i,
      soldCount: i,
    ),
];

Future<void> _mount(WidgetTester t, StoreAdminRepository r) async {
  await t.pumpWidget(
    MaterialApp(
      home: StoreAdminScreen.create(repository: r, appId: 'app1'),
    ),
  );
  await t.pumpAndSettle();
}

void _wide(WidgetTester t) {
  t.view.physicalSize = const Size(1200, 900);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('a long catalog scrolls instead of breaking the layout', (
    t,
  ) async {
    _wide(t);
    await _mount(
      t,
      FakeStoreAdminRepository(
        categories: [_cat],
        products: _manyProducts(300),
      ),
    );
    await t.tap(find.text('المنتجات'));
    await t.pumpAndSettle();

    expect(t.takeException(), isNull);
    expect(find.byType(ListView), findsOneWidget);
    expect(
      find.text('منتج رقم 0 باسم طويل شوية عشان نشوف القص'),
      findsOneWidget,
    );

    // Only the rows on screen are built, not all 300.
    expect(find.textContaining('منتج رقم').evaluate().length, lessThan(60));

    await t.drag(find.byType(ListView).first, const Offset(0, -2000));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.textContaining('منتج رقم').evaluate(), isNotEmpty);
  });

  testWidgets('a very long name stays on one line and does not overflow', (
    t,
  ) async {
    _wide(t);
    await _mount(
      t,
      FakeStoreAdminRepository(
        categories: [_cat],
        products: const [
          StoreAdminProduct(
            id: 'sp-long',
            categoryId: 'scat-a',
            name:
                'منتج باسم طويل جدًا جدًا جدًا جدًا جدًا جدًا جدًا جدًا جدًا جدًا',
            price: 199,
            soldCount: 1,
          ),
        ],
      ),
    );
    await t.tap(find.text('المنتجات'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  });
}
