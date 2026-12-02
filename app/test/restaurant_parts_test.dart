// The restaurant connector is built from parts, so a build that composes only
// some restaurant features imports only their packages
// (docs/feature-factories.json, connectors.restaurant.parts; tools/compose.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

void main() {
  final fac = jsonDecode(
    File('../docs/feature-factories.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final deps = jsonDecode(
    File('../docs/feature-dependencies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  const all = [
    'catalog',
    'cart',
    'orders',
    'favorites',
    'rating',
    'addresses',
    'coupons',
    'loyalty',
    'support',
  ];
  Iterable<String> restaurantPkgs(List<String> sel) =>
      packageIds(resolveFeatures(sel, deps, fac), fac).where(all.contains);

  test('the menu alone brings one restaurant package, not nine', () {
    expect(restaurantPkgs(const ['catalog']).toList(), ['catalog']);
  });

  test('a selection brings what it selected plus what it requires', () {
    expect(restaurantPkgs(const ['catalog', 'support']).toSet(), {
      'catalog',
      'support',
    });
    // Rating requires orders, which require the cart (dependency data).
    expect(restaurantPkgs(const ['rating']).toSet(), {
      'catalog',
      'cart',
      'orders',
      'rating',
    });
  });

  test('every restaurant package is still there when all are selected', () {
    expect(restaurantPkgs(all).toSet(), all.toSet());
  });

  test('menu + cart: the dish link comes, orders and addresses do not', () {
    final t = renderConnectors(
      resolveFeatures(const ['catalog', 'cart'], deps, fac),
      fac,
    );
    expect(t, contains('ComposedRestaurantConnector('));
    expect(t, contains('const RestaurantDishAddedLink(),'));
    expect(t, isNot(contains("import 'restaurant_connector.dart';")));
    expect(t, isNot(contains('restaurant_orders_part')));
    expect(t, isNot(contains('RestaurantCheckoutLink')));
    expect(t, isNot(contains('RestaurantAddressToOrdersLink')));
  });

  test('menu + favorites: the favorites part, no cart link', () {
    final t = renderConnectors(
      resolveFeatures(const ['catalog', 'favorites'], deps, fac),
      fac,
    );
    expect(t, contains('const RestaurantFavoritesPart(),'));
    expect(t, isNot(contains('RestaurantFavoriteToCartLink')));
    expect(t, isNot(contains('restaurant_cart_part')));
  });

  test('with every restaurant feature it is the plain connector again', () {
    final t = renderConnectors(resolveFeatures(all, deps, fac), fac);
    expect(t, contains("import 'restaurant_connector.dart';"));
    expect(t, contains('RestaurantConnector('));
    expect(t, isNot(contains('ComposedRestaurantConnector')));
  });

  test('each part file exists and imports only the packages it requires', () {
    final parts =
        ((fac['connectors'] as Map)['restaurant'] as Map)['parts'] as List;
    final features = fac['features'] as Map<String, dynamic>;
    for (final p in parts.cast<Map<String, dynamic>>()) {
      final text = File('lib/connectors/${p['file']}').readAsStringSync();
      final imported = RegExp(r"import 'package:(feature_\w+)/")
          .allMatches(text)
          .map((m) => m.group(1)!)
          .toSet();
      final required = {
        for (final id in (p['requires'] as List).cast<String>())
          (features[id] as Map)['package'] as String,
      };
      expect(imported, required, reason: '${p['file']}');
    }
  });
}
