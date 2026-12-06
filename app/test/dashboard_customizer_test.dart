import 'package:banna_app/apps_store.dart';
import 'package:banna_app/dashboard_customizer.dart';
import 'package:banna_app/dashboard_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// The app owner arranges their own dashboard: order, hidden pages, names.
/// Every app saves its own, so two apps never share a dashboard layout.
void main() {
  const pages = [
    DashboardPage(
      id: 'store_catalog.categories',
      collection: 'categories',
      label: 'الأقسام',
    ),
    DashboardPage(
      id: 'store_catalog.products',
      collection: 'products',
      label: 'المنتجات',
    ),
    DashboardPage(
      id: 'store_orders.orders',
      collection: 'orders',
      label: 'الطلبات',
    ),
  ];

  late AppsStore store;
  late AppProject app;

  Future<void> open(WidgetTester t, List<DashboardPage> given) async {
    t.view.physicalSize = const Size(900, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    DashboardPages.loader = (features) async => given;
    addTearDown(() => DashboardPages.loader = null);
    store = AppsStore.memory(api: MemoryAppsApi());
    store.bindUser('user-1');
    app = (await t.runAsync(
      () => store.create(
        name: 'متجر أحمد',
        template: AppTemplate.store,
        components: const ['store_catalog', 'store_orders'],
      ),
    ))!;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DashboardCustomizer(store: store, app: app),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
  }

  /// The store's own copy: `create` hands back an object the store may
  /// replace, so the saved settings are read from the store itself.
  Map<String, dynamic> savedSettings() => store.byId(app.id)!.settings;

  Map? savedDashboard() => savedSettings()['dashboard'] as Map?;

  List<String> savedOrder() =>
      (savedDashboard()?['order'] as List?)?.cast<String>() ?? const [];

  testWidgets('an app with no dashboard pages says so plainly', (t) async {
    await open(t, const []);
    expect(find.byKey(const Key('dashboard.none')), findsOneWidget);
    expect(find.byKey(const Key('dashboard.card')), findsNothing);
  });

  testWidgets('the pages show in the app own order', (t) async {
    await open(t, pages);
    expect(find.byKey(const Key('dashboard.card')), findsOneWidget);
    final first = t.getTopLeft(
      find.byKey(const Key('dashboard.row.categories')),
    );
    final last = t.getTopLeft(find.byKey(const Key('dashboard.row.orders')));
    expect(first.dy, lessThan(last.dy));
    expect(find.text('لوحة التحكم'), findsOneWidget);
  });

  testWidgets('moving a page up saves the new order', (t) async {
    await open(t, pages);
    await t.tap(find.byKey(const Key('dashboard.up.products')));
    await t.pump();
    await t.tap(find.byKey(const Key('dashboard.save')));
    await t.pump(const Duration(milliseconds: 50));
    expect(savedOrder(), [
      'store_catalog.products',
      'store_catalog.categories',
      'store_orders.orders',
    ]);
    expect(find.byKey(const Key('dashboard.saved')), findsOneWidget);
  });

  testWidgets('the first page cannot move up, the last cannot move down', (
    t,
  ) async {
    await open(t, pages);
    final up = t.widget<IconButton>(
      find.byKey(const Key('dashboard.up.categories')),
    );
    final down = t.widget<IconButton>(
      find.byKey(const Key('dashboard.down.orders')),
    );
    expect(up.onPressed, isNull);
    expect(down.onPressed, isNull);
  });

  testWidgets('hiding a page saves it as hidden', (t) async {
    await open(t, pages);
    await t.tap(find.byKey(const Key('dashboard.show.orders')));
    await t.pump();
    await t.tap(find.byKey(const Key('dashboard.save')));
    await t.pump(const Duration(milliseconds: 50));
    expect(savedDashboard()?['hidden'], ['store_orders.orders']);
  });

  testWidgets('renaming a page saves the owner own words', (t) async {
    await open(t, pages);
    await t.enterText(
      find.byKey(const Key('dashboard.label.products')),
      'منتجات المحل',
    );
    await t.tap(find.byKey(const Key('dashboard.save')));
    await t.pump(const Duration(milliseconds: 50));
    expect(savedDashboard()?['labels'], {
      'store_catalog.products': 'منتجات المحل',
    });
  });

  testWidgets('a saved layout comes back when the page opens again', (t) async {
    await open(t, pages);
    savedSettings()['dashboard'] = {
      'order': ['store_orders.orders'],
      'hidden': ['store_catalog.categories'],
      'labels': {'store_catalog.products': 'منتجاتي'},
    };
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: DashboardCustomizer(store: store, app: app),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 50));
    final orders = t.getTopLeft(find.byKey(const Key('dashboard.row.orders')));
    final products = t.getTopLeft(
      find.byKey(const Key('dashboard.row.products')),
    );
    expect(orders.dy, lessThan(products.dy), reason: 'saved order first');
    final switchWidget = t.widget<Switch>(
      find.byKey(const Key('dashboard.show.categories')),
    );
    expect(switchWidget.value, isFalse, reason: 'saved as hidden');
    final field = t.widget<TextField>(
      find.byKey(const Key('dashboard.label.products')),
    );
    expect(field.controller!.text, 'منتجاتي');
  });

  testWidgets('un-hiding a page leaves it visible again', (t) async {
    await open(t, pages);
    await t.tap(find.byKey(const Key('dashboard.show.orders')));
    await t.pump();
    await t.tap(find.byKey(const Key('dashboard.show.orders')));
    await t.pump();
    await t.tap(find.byKey(const Key('dashboard.save')));
    await t.pump(const Duration(milliseconds: 50));
    final saved = savedDashboard();
    expect(saved?['hidden'], isNull, reason: 'nothing hidden any more');
    expect(savedOrder(), [
      'store_catalog.categories',
      'store_catalog.products',
      'store_orders.orders',
    ], reason: 'the order it shows is saved as it is');
  });
}
