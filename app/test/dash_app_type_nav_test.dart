import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// Which pages a given app actually offers, read from the same function the
/// sidebar uses ([StorePageKind.showsFor]), so this is the dashboard's own
/// answer and not a list written by hand.
Future<List<String>> _pagesFor(Map<String, dynamic> settings) async {
  final api = MemoryAppsApi();
  final created = await api.create('u1', name: 'تطبيق', settings: settings);
  final store = AppsStore.memory(api: api);
  store.bindUser('u1');
  await store.load();
  final app = store.byId(created.id)!;
  return [
    for (final k in StorePageKind.values)
      if (k.showsFor(app)) k.segment,
  ];
}

/// The word the sidebar shows for a page, in the app's own language.
Future<Map<String, String>> _labelsFor(Map<String, dynamic> settings) async {
  final api = MemoryAppsApi();
  final created = await api.create('u1', name: 'تطبيق', settings: settings);
  final store = AppsStore.memory(api: api);
  store.bindUser('u1');
  await store.load();
  final app = store.byId(created.id)!;
  return {
    for (final k in StorePageKind.values)
      if (k.showsFor(app)) k.segment: k.labelFor(app),
  };
}

void main() {
  test('a restaurant reads المنيو, a store keeps المنتجات', () async {
    final restaurant = await _labelsFor({
      'template': 'restaurant',
      'features': ['catalog', 'orders'],
    });
    expect(restaurant['products'], 'المنيو');
    expect(restaurant['categories'], 'أقسام المنيو');

    final storeApp = await _labelsFor({
      'template': 'store',
      'features': ['store_catalog', 'store_orders'],
    });
    expect(storeApp['products'], 'المنتجات');
    expect(storeApp['categories'], 'الأقسام');
  });

  test('a store app offers the store pages', () async {
    final pages = await _pagesFor({
      'template': 'store',
      'features': ['store_catalog', 'store_orders', 'store_cart'],
    });
    expect(pages, contains('products'));
    expect(pages, contains('categories'));
    expect(pages, contains('orders-admin'));
  });

  test('a mixed app gets one notifications page and one password-resets page',
      () async {
    final pages = await _pagesFor({
      'template': 'blank',
      'features': ['auth', 'store_catalog', 'store_cart', 'booking_catalog',
          'booking_flow', 'notifications', 'profile', 'settings'],
    });
    // Both families' pages are there...
    expect(pages, contains('products'));
    expect(pages, contains('bookings'));
    // ...and the shared ones appear once, not once per family: a duplicate is
    // absent, not merely hidden.
    expect(pages.where((p) => p == 'notifications').length, 1);
    expect(pages.where((p) => p == 'password-resets').length, 1);
  });

  test('an empty-template app without notifications has no such page at all',
      () async {
    // A mixed app that never composed notifications or auth: the pages are
    // absent from the dashboard's own answer, not present-and-hidden.
    final pages = await _pagesFor({
      'template': 'blank',
      'features': ['store_catalog', 'store_cart', 'booking_catalog'],
    });
    expect(pages, isNot(contains('notifications')));
    expect(pages, isNot(contains('password-resets')));

    // Auth without notifications keeps the reset page and still has no
    // notifications page: each page follows its own feature.
    final withAuth = await _pagesFor({
      'template': 'blank',
      'features': ['auth', 'store_catalog'],
    });
    expect(withAuth, isNot(contains('notifications')));
    expect(withAuth, contains('password-resets'));
  });

  test('a restaurant app offers its menu and its orders', () async {
    final pages = await _pagesFor({
      'template': 'restaurant',
      'features': ['catalog', 'orders'],
    });
    expect(pages, contains('products'));
    expect(pages, contains('categories'));
    expect(pages, contains('orders-admin'));
  });

  test('a bookings app offers the bookings it took', () async {
    final pages = await _pagesFor({
      'template': 'bookings',
      'features': ['booking_catalog', 'booking_branches', 'my_bookings'],
    });
    expect(pages, contains('bookings'));
    // The booking app manages what its customers book, not only the bookings.
    expect(pages, contains('specialties'));
    expect(pages, contains('venues'));
    expect(pages, contains('services'));
  });

  test('a store app gets the reviews page its customers write to', () async {
    // Measured: the QA store had a written review and no reviews page, because
    // only rating/booking_rating counted as a reviews surface.
    final storeApp = await _pagesFor({
      'template': 'store',
      'features': ['store_catalog', 'store_orders'],
    });
    expect(storeApp, contains('reviews'));

    final plainStore = await _pagesFor({
      'template': 'store',
      'features': ['store_catalog'],
    });
    expect(plainStore, contains('reviews'));
  });
}
