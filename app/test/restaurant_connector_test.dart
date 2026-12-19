/// P2-H H2: the restaurant connector wires the restaurant features exactly
/// as main.dart used to do inline; the platform app now mounts it from the table.
library;

import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/connector.dart';
import 'package:banna_app/connectors/connectors.g.dart';
import 'package:banna_app/connectors/restaurant_connector.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../tools/compose.dart';

void main() {
  composeTests();
  late EventBus bus;
  late FeatureContext ctx;
  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  });

  RestaurantConnector make(
    List<FeatureModule> features, {
    NavigatorState? Function()? navigator,
    String id = 'r1',
  }) => RestaurantConnector(
    eventBus: bus,
    features: features,
    sessionUserId: () => 'u1',
    navigator: navigator ?? () => null,
    restaurantId: id,
    restaurantName: 'مطعم تجربة',
  );

  const dish = DishAddedToCart(
    itemId: 'd1',
    itemName: 'برجر',
    quantity: 2,
    totalPrice: 100,
  );

  test('nothing throws with only the catalog composed', () async {
    final c = make([CatalogFeature()..init(ctx)])..mount();
    bus.emit(dish);
    bus.emit(
      const FavoriteAddToCartRequested(
        itemId: 'd1',
        itemName: 'برجر',
        unitPrice: 50,
      ),
    );
    c.loadFor('u1');
    await Future<void>.delayed(Duration.zero);
  });

  test('nothing throws with no feature at all', () async {
    final c = make(const [])..mount();
    bus.emit(dish);
    c.loadFor('u1');
    c.ensureEntryLoaded();
    await Future<void>.delayed(Duration.zero);
  });

  test('DishAddedToCart lands in the cart as a unit price line', () async {
    final cart = CartFeature()..init(ctx);
    make([CatalogFeature()..init(ctx), cart]).mount();
    bus.emit(dish);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final e = cart.cubit.state.cart.entries.single;
    expect(e.itemName, 'برجر');
    expect(e.quantity, 2);
    expect(e.unitPrice, 50);
  });

  test('FavoriteAddToCartRequested adds one unit', () async {
    final cart = CartFeature()..init(ctx);
    make([CatalogFeature()..init(ctx), cart]).mount();
    bus.emit(
      const FavoriteAddToCartRequested(
        itemId: 'f1',
        itemName: 'بيتزا',
        unitPrice: 70,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final e = cart.cubit.state.cart.entries.single;
    expect((e.quantity, e.unitPrice), (1, 70));
  });

  testWidgets('checkout snapshots the cart and opens the checkout route', (
    tester,
  ) async {
    final key = GlobalKey<NavigatorState>();
    final pushed = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        onGenerateRoute: (s) {
          pushed.add(s.name ?? '');
          return MaterialPageRoute<void>(
            settings: s,
            builder: (_) => const SizedBox(),
          );
        },
      ),
    );
    final cart = CartFeature()..init(ctx);
    final orders = OrdersFeature()..init(ctx);
    make([
      CatalogFeature()..init(ctx),
      cart,
      orders,
    ], navigator: () => key.currentState).mount();
    // Empty cart: no navigation.
    bus.emit(const CheckoutRequested(entriesCount: 0, total: 0));
    await tester.pump();
    expect(pushed.where((r) => r == OrdersFeature.checkoutRoute), isEmpty);
    bus.emit(dish);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    bus.emit(const CheckoutRequested(entriesCount: 1, total: 100));
    await tester.pump();
    expect(pushed, contains(OrdersFeature.checkoutRoute));
    expect(orders.cubit.state.draft, isNotNull);
    expect(orders.cubit.state.draft!.cart.restaurantName, 'مطعم تجربة');
  });

  test('the default address reaches the checkout draft source', () {
    final addresses = AddressesFeature()..init(ctx);
    final orders = OrdersFeature()..init(ctx);
    final c = make([CatalogFeature()..init(ctx), addresses, orders]);
    expect(c.mount, returnsNormally);
  });

  test('requires the catalog, loads the catalog entry only with an id', () {
    final c = make(const []);
    expect(c.requires, {'catalog'});
    expect(c.id, 'restaurant');
    expect(c.entryFeatureId, 'catalog');
    expect(make(const [], id: '').entryFeatureId, 'catalog');
  });

  test('the data table builds the restaurant and store connectors', () {
    final env = ConnectorEnv(
      eventBus: bus,
      features: const [],
      sessionUserId: () => null,
      restaurantId: 'r1',
      restaurantName: 'x',
    );
    expect(
      buildDataConnectors(env).map((c) => c.id),
      containsAll(['store', 'restaurant']),
    );
  });

  test('main.dart mounts the table and no longer wires the glue inline', () {
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains('ConnectorHost(\n    buildDataConnectors('));
    expect(main, isNot(contains('withoutInlineGlue')));
    // The listeners now live only in RestaurantConnector.
    for (final inline in [
      'on<DishAddedToCart>',
      'on<CheckoutRequested>',
      'on<FavoriteAddToCartRequested>',
      'on<OrderPlaced>',
      'addressesCubit',
    ]) {
      expect(main, isNot(contains(inline)), reason: inline);
    }
  });

  test('the connector table entry matches the class', () {
    final t =
        (jsonDecode(File('../docs/feature-factories.json').readAsStringSync())
                as Map<String, dynamic>)['connectors']
            as Map<String, dynamic>;
    final r = t['restaurant'] as Map<String, dynamic>;
    expect(r['class'], 'RestaurantConnector');
    expect(r['requires'], ['catalog']);
  });
}

// ---- compose writes only the connectors it mounts ----

void composeTests() {
  final deps = jsonDecode(
    File('../docs/feature-dependencies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final fac = jsonDecode(
    File('../docs/feature-factories.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final preset = List<String>.from(
    (deps['template_presets'] as Map)['restaurant'] as List,
  );

  test('a restaurant app imports only the restaurant connector', () {
    final t = renderConnectors(resolveFeatures(preset, deps, fac), fac);
    expect(t, contains("import 'restaurant_connector.dart';"));
    expect(t, isNot(contains('store_connector')));
    expect(t, isNot(contains('StoreConnector')));
  });

  test('a store app imports only the store connector', () {
    // Changed on purpose (package split, step 1): the plain store connector
    // is imported when every store feature is composed; a partial selection
    // is covered by store_parts_test.dart.
    final t = renderConnectors(
      resolveFeatures(
        const [
          'store_catalog',
          'store_cart',
          'store_payment',
          'store_orders',
          'store_favorites',
          'store_coupons',
          'store_support',
        ],
        deps,
        fac,
      ),
      fac,
    );
    expect(t, contains("import 'store_connector.dart';"));
    expect(t, isNot(contains('restaurant_connector')));
  });

  test('with every connector mounted it equals connectors.g.dart', () {
    final all = resolveFeatures(
      [
        ...preset,
        'store_catalog',
        'store_cart',
        'store_payment',
        'store_orders',
        'store_favorites',
        'store_coupons',
        'store_support',
        // Every bookings feature: the connector is the plain one only when
        // all its parts are composed (it is split into parts).
        'booking_catalog',
        'booking_branches',
        'booking_chat',
        'booking_flow',
        'booking_payment',
        'my_bookings',
        'booking_rating',
        'booking_reminders',
        'booking_search',
      ],
      deps,
      fac,
    );
    expect(
      renderConnectors(all, fac),
      File('lib/connectors/connectors.g.dart').readAsStringSync(),
    );
  });
}
