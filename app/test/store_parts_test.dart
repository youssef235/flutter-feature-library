// The store connector is built from parts, so a build that composes only some
// store features imports only their packages (docs/feature-factories.json,
// connectors.store.parts; tools/compose.dart).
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
  final allStore = [
    'store_catalog',
    'store_cart',
    'store_payment',
    'store_orders',
    'store_favorites',
    'store_coupons',
    'store_support',
  ];

  test('the catalog alone brings one store package, not seven', () {
    final ids = resolveFeatures(const ['store_catalog'], deps, fac);
    final pkgs = packageIds(ids, fac).where((i) => i.startsWith('store_'));
    expect(pkgs.toList(), ['store_catalog']);
  });

  test('a selection brings exactly the packages it selected', () {
    final ids = resolveFeatures(
      const ['store_catalog', 'store_favorites'],
      deps,
      fac,
    );
    final pkgs = packageIds(ids, fac).where((i) => i.startsWith('store_'));
    expect(pkgs.toSet(), {'store_catalog', 'store_favorites'});
  });

  test('every store package is still there when all are selected', () {
    final ids = resolveFeatures(allStore, deps, fac);
    final pkgs = packageIds(ids, fac).where((i) => i.startsWith('store_'));
    expect(pkgs.toSet(), allStore.toSet());
  });

  test('catalog only: the composed connector with the catalog part', () {
    final t = renderConnectors(
      resolveFeatures(const ['store_catalog'], deps, fac),
      fac,
    );
    expect(t, contains("import 'store_part.dart';"));
    expect(t, contains("import 'store/store_catalog_part.dart';"));
    expect(t, contains('ComposedStoreConnector('));
    expect(t, contains('const StoreCatalogPart(),'));
    expect(t, isNot(contains("import 'store_connector.dart';")));
    expect(t, isNot(contains('store_cart_part')));
    expect(t, isNot(contains('store_hearts_link')));
  });

  test('a link comes with the pair it joins and not without it', () {
    final withFav = renderConnectors(
      resolveFeatures(const ['store_catalog', 'store_favorites'], deps, fac),
      fac,
    );
    expect(withFav, contains('const StoreHeartsLink(),'));
    expect(withFav, contains('const StoreFavoritesPart(),'));
    expect(withFav, isNot(contains('StoreCartPart')));
    final withCart = renderConnectors(
      resolveFeatures(const ['store_catalog', 'store_cart'], deps, fac),
      fac,
    );
    expect(withCart, contains('const StoreAddToCartLink(),'));
    expect(withCart, isNot(contains('StoreHeartsLink')));
  });

  test('with every store feature it is the plain connector again', () {
    final t = renderConnectors(resolveFeatures(allStore, deps, fac), fac);
    expect(t, contains("import 'store_connector.dart';"));
    expect(t, contains('StoreConnector('));
    expect(t, isNot(contains('ComposedStoreConnector')));
  });

  test('each part file exists and imports only the packages it requires', () {
    final parts = ((fac['connectors'] as Map)['store'] as Map)['parts'] as List;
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
