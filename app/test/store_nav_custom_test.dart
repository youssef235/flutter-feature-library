import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store app: products, categories, orders, payment, reviews and accounts,
/// so the menu has feature pages, admin pages and the two pages every
/// dashboard has.
AppProject _app({Map<String, dynamic> settings = const {}}) => AppProject(
  id: 'app-1234',
  name: 'متجر ورد',
  templateId: 'store',
  components: const [
    'store_catalog',
    'store_orders',
    'store_payment',
    'rating',
    'auth',
  ],
  createdAt: 0,
  settings: settings,
);

/// The order the menu has always had: «المتابعة» first, the dashboard's own
/// settings last, everything else in the enum's order.
List<StorePageKind> _baseOrder(AppProject app) => [
  for (final k in StorePageKind.values)
    if (k.showsFor(app) && k == StorePageKind.overview) k,
  for (final k in StorePageKind.values)
    if (k.showsFor(app) &&
        k != StorePageKind.overview &&
        k != StorePageKind.settings)
      k,
  if (StorePageKind.settings.showsFor(app)) StorePageKind.settings,
];

void main() {
  test('every page has its dashboard ids, so a new page cannot ship unread', () {
    // The guard that keeps this honest: a page added to the enum without a
    // line in the map fails here instead of silently ignoring the owner's
    // customization. An empty list is a real answer for a page that has no
    // section in assets/dashboard/sections.json.
    expect(storePageIds.keys.toSet(), StorePageKind.values.toSet());
  });

  test('a name the owner saved is the name the menu shows', () {
    final app = _app(
      settings: {
        'dashboard': {
          'labels': {'store_catalog.products': 'الوجبات'},
        },
      },
    );
    final items = storeNavItems(app);
    final products = items.firstWhere(
      (i) => i.kind == StorePageKind.products,
    );
    expect(products.label, 'الوجبات');
    // Every other page keeps the feature's own word.
    final categories = items.firstWhere(
      (i) => i.kind == StorePageKind.categories,
    );
    expect(categories.label, StorePageKind.categories.labelFor(app));
  });

  test('a hidden page leaves the menu', () {
    final app = _app(
      settings: {
        'dashboard': {
          'hidden': ['store_catalog.products'],
        },
      },
    );
    final kinds = storeNavItems(app).map((i) => i.kind).toList();
    expect(kinds, isNot(contains(StorePageKind.products)));
    // Hiding one page leaves the rest alone.
    expect(kinds, contains(StorePageKind.categories));
    expect(kinds, contains(StorePageKind.overview));
  });

  test('the saved order leads and the pages it does not name follow', () {
    final app = _app(
      settings: {
        'dashboard': {
          'order': ['store_orders.orders', 'store_catalog.categories'],
        },
      },
    );
    final kinds = storeNavItems(app).map((i) => i.kind).toList();
    expect(kinds.take(2), [
      StorePageKind.ordersAdmin,
      StorePageKind.categories,
    ]);
    // Everything else is still there, after them, in the order it had.
    expect(
      kinds.skip(2).toList(),
      _baseOrder(app)
          .where((k) =>
              k != StorePageKind.ordersAdmin && k != StorePageKind.categories)
          .toList(),
    );
  });

  test('with nothing saved the menu is exactly what it was', () {
    final app = _app();
    expect(
      storeNavItems(app).map((i) => i.kind).toList(),
      _baseOrder(app),
    );
    expect(
      storeNavItems(app).map((i) => i.label).toList(),
      [for (final k in _baseOrder(app)) k.labelFor(app)],
    );
  });
}
