// ignore_for_file: avoid_relative_lib_imports
/// P2-H H1: the restaurant template composes from the same engine as store.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tools/compose.dart';

Map<String, dynamic> _json(String p) =>
    jsonDecode(File('../docs/$p').readAsStringSync()) as Map<String, dynamic>;

void main() {
  final deps = _json('feature-dependencies.json');
  final factories = _json('feature-factories.json');
  final preset = List<String>.from(
    (deps['template_presets'] as Map)['restaurant'] as List,
  );

  test('every id of the restaurant preset has a factory entry', () {
    final table = factories['features'] as Map<String, dynamic>;
    for (final id in preset) {
      expect(table, contains(id), reason: 'no factory for "$id"');
    }
  });

  test('the restaurant preset resolves in dependency order', () {
    final ids = resolveFeatures(preset, deps, factories);
    expect(ids.toSet(), containsAll(preset));
    int at(String s) => ids.indexOf(s);
    expect(at('catalog'), lessThan(at('cart')));
    expect(at('cart'), lessThan(at('orders')));
    expect(at('orders'), lessThan(at('rating')));
    expect(at('orders'), lessThan(at('loyalty')));
  });

  test('the registry builds each restaurant feature with its repository', () {
    final ids = resolveFeatures(preset, deps, factories);
    final text = renderRegistry(ids, factories);
    for (final cls in const [
      'CatalogFeature',
      'CartFeature',
      'OrdersFeature',
      'FavoritesFeature',
      'RatingFeature',
      'AddressesFeature',
      'CouponsFeature',
      'LoyaltyFeature',
      'SupportFeature',
    ]) {
      expect(text, contains('$cls('), reason: cls);
    }
    expect(text, contains('SpringBootRatingsRepository'));
    expect(text, contains("changeAddressRoute: '/addresses'"));
  });

  test('without addresses, orders gets no change-address route', () {
    final ids = resolveFeatures(const ['orders'], deps, factories);
    expect(ids, isNot(contains('addresses')));
    expect(
      renderRegistry(ids, factories),
      isNot(contains('changeAddressRoute')),
    );
  });

  test('the restaurant package ids stay the legacy ones', () {
    final ids = resolveFeatures(preset, deps, factories);
    final block = renderPubspecBlock(packageIds(ids, factories), factories);
    expect(block, contains('feature_catalog:'));
    expect(block, contains('path: ../features/cart'));
    expect(block, isNot(contains('feature_restaurant')));
  });
}
