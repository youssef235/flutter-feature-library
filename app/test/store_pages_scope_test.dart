import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which dashboard pages an app gets is decided by the features it carries,
/// never by its template's name.
AppProject _app(String id, List<String> components) => AppProject(
  id: id,
  name: id,
  templateId: 'store',
  components: components,
  createdAt: 0,
);

void main() {
  test('a store app gets the products and categories pages', () {
    final app = _app('store', ['store_catalog', 'notifications']);
    expect(StorePageKind.products.showsFor(app), isTrue);
    expect(StorePageKind.categories.showsFor(app), isTrue);
    expect(StorePageKind.notifications.showsFor(app), isTrue);
    // No cart: the payment switch has nothing to configure yet.
    expect(StorePageKind.payments.showsFor(app), isFalse);
  });

  test('a restaurant app gets them from its own catalog feature', () {
    final app = _app('restaurant', ['catalog', 'cart', 'orders']);
    expect(StorePageKind.products.showsFor(app), isTrue);
    expect(StorePageKind.categories.showsFor(app), isTrue);
    // No notifications feature: the page is not offered, and its address
    // answers «مش موجودة» instead of showing an empty screen.
    expect(StorePageKind.notifications.showsFor(app), isFalse);
  });

  test('an app with no catalog feature gets no catalog pages', () {
    final app = _app('bookings', ['booking_catalog', 'my_bookings']);
    expect(StorePageKind.products.showsFor(app), isFalse);
    expect(StorePageKind.categories.showsFor(app), isFalse);
    // The single legacy banner belongs to a catalog app, not to this one.
    expect(StorePageKind.banners.showsFor(app), isFalse);
  });

  test('a bookings app gets the bookings page, and no coupon or loyalty page',
      () {
    final app = _app('bookings', [
      'booking_catalog',
      'booking_flow',
      'my_bookings',
    ]);
    expect(StorePageKind.bookings.showsFor(app), isTrue);
    expect(StorePageKind.coupons.showsFor(app), isFalse);
    expect(StorePageKind.loyalty.showsFor(app), isFalse);
  });

  test('a restaurant app with the coupons and loyalty features gets both', () {
    final app = _app('restaurant', ['catalog', 'cart', 'coupons', 'loyalty']);
    expect(StorePageKind.coupons.showsFor(app), isTrue);
    expect(StorePageKind.loyalty.showsFor(app), isTrue);
    expect(StorePageKind.bookings.showsFor(app), isFalse);
  });

  test('a store app reaches its coupon page from the store feature too', () {
    final app = _app('store', ['store_catalog', 'store_coupons']);
    expect(StorePageKind.coupons.showsFor(app), isTrue);
    expect(StorePageKind.loyalty.showsFor(app), isFalse);
  });

  test('a bare app gets no page but the three that are not features', () {
    final app = _app('bare', const []);
    for (final kind in StorePageKind.values) {
      // المتابعة, إعدادات الميزات and إعدادات اللوحة are not feature surfaces:
      // the settings page shows the settings of whatever features the app has,
      // so it exists even for an app that has none (and says so).
      final expected = kind == StorePageKind.overview ||
          kind == StorePageKind.features ||
          kind == StorePageKind.settings;
      expect(kind.showsFor(app), expected, reason: kind.segment);
    }
    expect(StoreRoute.parse('/apps/a1/nope'), isNull);
  });

  test('the three pages no feature brings are gone from the dashboard', () {
    // Team, roles and the activity log are not features an owner picks, so no
    // app may reach them, and no address may resolve to them.
    final segments = StorePageKind.values.map((k) => k.segment);
    expect(segments, isNot(contains('team')));
    expect(segments, isNot(contains('roles')));
    expect(segments, isNot(contains('activity')));
  });

  test('the settings page is offered for every app too', () {
    final app = _app('bare', const []);
    expect(StorePageKind.settings.showsFor(app), isTrue);
    final route = StoreRoute.parse('/apps/a1/settings');
    expect(route, isNotNull);
    expect(route!.kind, StorePageKind.settings);
    expect(route.routeName, '/apps/a1/settings');
  });

  test('the support inbox is offered only to an app with a support feature',
      () {
    final store = _app('store', ['store_catalog', 'store_support']);
    expect(StorePageKind.support.showsFor(store), isTrue);
    final generic = _app('app', ['support']);
    expect(StorePageKind.support.showsFor(generic), isTrue);
    final bookings = _app('bookings', ['booking_catalog', 'my_bookings']);
    expect(StorePageKind.support.showsFor(bookings), isFalse);
  });

  test('a store app does not get the booking pages', () {
    final app = _app('store', ['store_catalog', 'store_cart', 'store_orders']);
    expect(StorePageKind.services.showsFor(app), isFalse);
    expect(StorePageKind.specialists.showsFor(app), isFalse);
    expect(StorePageKind.venues.showsFor(app), isFalse);
    // It delivers, so the delivery cities are its own; it has no online
    // payment feature, so the payment page is not.
    expect(StorePageKind.shippingCities.showsFor(app), isTrue);
    expect(StorePageKind.payments.showsFor(app), isFalse);
  });

  test('a bookings app does not get the store delivery or payment pages', () {
    final app = _app('bookings', [
      'booking_catalog',
      'booking_flow',
      'my_bookings',
      'booking_branches',
    ]);
    expect(StorePageKind.shippingCities.showsFor(app), isFalse);
    expect(StorePageKind.payments.showsFor(app), isFalse);
    expect(StorePageKind.venues.showsFor(app), isTrue);
    expect(StorePageKind.services.showsFor(app), isTrue);
    expect(StorePageKind.specialists.showsFor(app), isTrue);
  });

  test('a restaurant app keeps its menu on the restaurant endpoints', () {
    final restaurant = _app('restaurant', ['catalog', 'cart', 'orders']);
    final store = _app('store', ['store_catalog', 'notifications']);
    final bookings = _app('bookings', ['booking_catalog', 'my_bookings']);
    expect(keepsMenu(restaurant), isTrue);
    expect(keepsMenu(store), isFalse);
    expect(keepsMenu(bookings), isFalse);
    // The words follow the same rule: a menu, not products.
    expect(StorePageKind.products.labelFor(restaurant), 'المنيو');
    expect(StorePageKind.categories.labelFor(restaurant), 'أقسام المنيو');
    expect(StorePageKind.products.labelFor(store), 'المنتجات');
  });
}
