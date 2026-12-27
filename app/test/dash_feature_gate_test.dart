import 'package:banna_app/apps_store.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/ui/dash/admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_owner_admin_api.dart';
import 'support/memory_apps_api.dart';

/// The dashboard knows one thing about an app: the features its owner picked.
/// Every page, the router and the numbers all come from that one list.

/// The pages the dashboard offers for [app], in the order the nav lists them.
List<String> navOf(AppProject app) => [
  for (final k in StorePageKind.values)
    if (k.showsFor(app)) k.segment,
];

Future<AppProject> _create(
  WidgetTester tester,
  AppsStore store, {
  required String name,
  required AppTemplate template,
  required List<String> components,
}) async {
  store.bindUser('u1');
  final app = await tester.runAsync(
    () => store.create(name: name, template: template, components: components),
  );
  await tester.runAsync(() => store.load());
  return app!;
}

void main() {
  testWidgets('a pharmacy app gets the product and category pages too', (
    tester,
  ) async {
    // The server gates the admin family by features, not by template, so a
    // pharmacy app answers on store-admin for its catalog: the dashboard must
    // offer the same pages a store gets, or the owner can never reach the
    // products his app sells.
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = await _create(
      tester,
      store,
      name: 'صيدلية',
      template: pharmacyTemplate,
      components: const [
        'auth',
        'store_catalog',
        'store_cart',
        'store_orders',
        'store_payment',
        'prescription',
      ],
    );
    final nav = navOf(app);
    expect(nav, containsAll(['products', 'categories', 'orders-admin']));
  });

  testWidgets('a store app with no coupons has no coupon page, anywhere', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = await _create(
      tester,
      store,
      name: 'متجر من غير كوبونات',
      template: AppTemplate.store,
      components: const [
        'auth',
        'store_catalog',
        'store_cart',
        'store_orders',
        'store_payment',
      ],
    );
    final nav = navOf(app);
    expect(nav, isNot(contains('coupons')));
    expect(nav, isNot(contains('loyalty')));
    expect(nav, isNot(contains('bookings')));
    expect(nav, containsAll(['products', 'categories', 'orders-admin']));

    // The address exists in the router's vocabulary and still refuses: the
    // page is not drawn, not even as an empty one.
    await tester.pumpWidget(
      MaterialApp(
        home: DashStorePage(
          route: StoreRoute(app.id, StorePageKind.coupons),
          store: store,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(
      find.text('هذه الميزة غير مفعّلة على هذا التطبيق، فهذه الصفحة غير موجودة فيه. فعّلها من إعدادات التطبيق.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    store.dispose();
  });

  testWidgets('a bookings app lists the booking pages and no store page', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = await _create(
      tester,
      store,
      name: 'حجوزات',
      template: AppTemplate.bookings,
      components: const [
        'auth',
        'booking_catalog',
        'booking_flow',
        'booking_branches',
        'booking_chat',
        'my_bookings',
      ],
    );
    final nav = navOf(app);
    expect(
      nav,
      containsAll([
        'bookings',
        'booking-chats',
        'specialties',
        'venues',
        'services',
        'specialists',
        'customers',
      ]),
    );
    expect(nav, isNot(contains('products')));
    expect(nav, isNot(contains('categories')));
    expect(nav, isNot(contains('coupons')));
    expect(nav, isNot(contains('orders-admin')));
    expect(nav, isNot(contains('shipping-cities')));
    expect(nav, isNot(contains('payments')));
    store.dispose();
  });

  testWidgets('a new app with five features gets five pages, no more', (
    tester,
  ) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = await _create(
      tester,
      store,
      name: 'تطبيق جديد',
      template: AppTemplate.store,
      // Five features, each bringing exactly one page.
      components: const [
        'banners',
        'notifications',
        'support',
        'loyalty',
        'store_coupons',
      ],
    );
    expect(navOf(app), [
      'banners',
      'coupons',
      'loyalty',
      'notifications',
      'support',
      'overview',
      // The feature settings page belongs to the app, not to a feature, so
      // every app has it: five features still bring five pages, and the
      // overview and settings pages are the ones no feature brings.
      'features',
      'settings',
    ]);
    store.dispose();
  });

  testWidgets('the nav draws exactly the pages the app has', (tester) async {
    final store = AppsStore.memory(api: MemoryAppsApi());
    final app = await _create(
      tester,
      store,
      name: 'حجوزات',
      template: AppTemplate.bookings,
      components: const ['auth', 'booking_catalog', 'my_bookings'],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: DashStorePage(
          route: StoreRoute(app.id, StorePageKind.overview),
          store: store,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // The booking pages are in the nav, the store's are not.
    expect(find.text('الحجوزات'), findsWidgets);
    expect(find.text('الكوبونات'), findsNothing);
    expect(find.text('المنتجات'), findsNothing);
    expect(find.text('سجل النشاط'), findsNothing);
    expect(find.text('الفريق'), findsNothing);
    expect(find.text('الأدوار'), findsNothing);
    expect(tester.takeException(), isNull);
    store.dispose();
  });

  testWidgets('the overview counts only what the app has', (tester) async {
    final api = FakeOwnerAdminApi()
      ..summaryValue = const OwnerSummary(
        customers: 0,
        orders: 0,
        bookings: 3,
        reviews: 0,
      );
    Future<void> show(List<String> components) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: SingleChildScrollView(
                child: DashOverviewPage(
                  t: Dash.of(context),
                  app: AppProject(
                    id: 'app-1',
                    name: 'x',
                    templateId: 'bookings',
                    components: components,
                    createdAt: 0,
                  ),
                  store: AppsStore.memory(api: MemoryAppsApi()),
                  api: api,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    // A booking app: the booking number is there, the order number is not.
    await show(const ['booking_catalog', 'my_bookings']);
    expect(find.text('الحجوزات'), findsOneWidget);
    expect(find.text('الطلبات'), findsNothing);
    expect(find.text('آخر الحجوزات'), findsOneWidget);
    expect(find.text('آخر الطلبات'), findsNothing);

    // A store that takes orders: the reverse, and no booking number at all.
    await show(const ['store_catalog', 'store_orders']);
    expect(find.text('الطلبات'), findsOneWidget);
    expect(find.text('الحجوزات'), findsNothing);
    expect(find.text('آخر الطلبات'), findsOneWidget);
    expect(find.text('آخر الحجوزات'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
