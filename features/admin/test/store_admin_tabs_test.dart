import 'package:feature_admin/feature_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

List<String> _labels(List<StoreAdminTab> t) => [for (final x in t) x.label];

void main() {
  test('no saved dashboard gives the three default tabs', () {
    expect(_labels(StoreAdminTab.fromSettings(null)), [
      'الأقسام',
      'المنتجات',
      'الطلبات',
    ]);
  });

  test('saved order, hidden and labels shape the tabs', () {
    final tabs = StoreAdminTab.fromSettings({
      'order': ['store_catalog.products', 'store_catalog.categories'],
      'hidden': ['store_orders.orders'],
      'labels': {'store_catalog.products': 'بضاعتي'},
    });
    expect(_labels(tabs), ['بضاعتي', 'الأقسام']);
    expect(tabs.first.id, 'products');
  });

  test('a tab the saved order omits keeps its place at the end', () {
    final tabs = StoreAdminTab.fromSettings({
      'order': ['store_catalog.products', 'store_catalog.categories'],
    });
    expect(_labels(tabs), ['المنتجات', 'الأقسام', 'الطلبات']);
  });

  test('hiding everything falls back to the defaults', () {
    final tabs = StoreAdminTab.fromSettings({
      'hidden': [
        'store_catalog.categories',
        'store_catalog.products',
        'store_orders.orders',
      ],
    });
    expect(_labels(tabs).length, 3);
  });

  testWidgets('the screen shows the tabs it is given, in order', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: StoreAdminScreen.create(
          repository: FakeStoreAdminRepository(),
          appId: 'a',
          tabs: StoreAdminTab.fromSettings({
            'order': ['store_catalog.products', 'store_catalog.categories'],
            'hidden': ['store_orders.orders'],
          }),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(Tab), findsNWidgets(2));
    final first = t.getTopLeft(find.text('الأقسام')).dx;
    final second = t.getTopLeft(find.text('المنتجات')).dx;
    // Right-to-left: the first tab sits on the right.
    expect(second > first, isTrue);
  });
}
