/// The order confirmation is part of the flow, not a screen that only exists
/// in the design: after a checkout is paid the customer must land on it with
/// the real order number. This walks the whole path through the host wiring.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:banna_app/connectors/store_checkout_connector.dart';
import 'package:banna_app/connectors/store_connector.dart';

void main() {
  late EventBus bus;
  late FeatureContext ctx;

  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
  });

  Future<(StoreCartFeature, StorePaymentFeature, StoreOrdersFeature)>
  mountStore(GlobalKey<NavigatorState> navKey, WidgetTester tester) async {
    final cart = StoreCartFeature(repository: FakeStoreCartRepository())
      ..init(ctx);
    final payment = StorePaymentFeature(
      repository: FakeStorePaymentRepository(),
    )..init(ctx);
    final orders = StoreOrdersFeature(repository: FakeStoreOrdersRepository())
      ..init(ctx);
    StoreConnector(
      eventBus: bus,
      features: [cart, payment, orders],
      sessionUserId: () => 'u1',
      navigator: () => navKey.currentState,
      customerName: () => 'يوسف نادر',
    ).mount();
    // The checkout hand-off lives in its own connector (it joins only the
    // cart and the payment screen), so the flow test mounts both.
    StoreCheckoutConnector(
      eventBus: bus,
      features: [cart, payment, orders],
      sessionUserId: () => 'u1',
      navigator: () => navKey.currentState,
      customerName: () => 'يوسف نادر',
    ).mount();
    final routes = <String, WidgetBuilder>{
      ...cart.routes,
      ...payment.routes,
      ...orders.routes,
    };
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        onGenerateRoute: (settings) {
          final builder = routes[settings.name];
          if (builder == null) return null;
          return MaterialPageRoute<void>(builder: builder, settings: settings);
        },
        home: const Scaffold(body: Center(child: Text('السلة'))),
      ),
    );
    await tester.runAsync(() async {
      await cart.cubit.loadFor('u1');
      await cart.cubit.addProduct(
        productId: 'sp-air-runner',
        quantity: 1,
        sizeLabel: '٤٢',
        colorLabel: 'أسود',
      );
    });
    cart.cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    // The cart cannot price delivery without a city, and checkout refuses to
    // start without one: the flow test has to pick it like a customer does.
    await tester.runAsync(
      () => cart.cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 45),
      ),
    );
    return (cart, payment, orders);
  }

  testWidgets('cash on delivery: checkout → payment → confirmation', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    final (cart, payment, _) = await mountStore(navKey, tester);

    cart.cubit.startCheckout();
    await tester.pumpAndSettle();
    expect(find.byType(StorePaymentScreen), findsOneWidget);

    await tester.runAsync(() async {
      await payment.cubit.select(StorePaymentChoice.cashOnDelivery);
      await payment.cubit.pay();
    });
    await tester.pumpAndSettle();

    expect(find.byType(StoreOrderConfirmedScreen), findsOneWidget);
    final order = cart.cubit.state.lastOrder!;
    expect(find.text(order.orderNumber), findsOneWidget);
    expect(
      find.text(
        'شكرًا يا يوسف نادر، هنجهز طلبك ونشحنه في أقرب وقت، '
        'وهيوصلك إشعار أول ما يتحرك.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a paid card order lands on the same confirmation', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    final (cart, _, other) = await mountStore(navKey, tester);

    // The gateway read PAID: the payment feature announces the completion and
    // the host places the order, exactly as it does after Paymob returns.
    bus.emit(
      const StorePaymentCompleted(
        methodLabel: 'البطاقة المنتهية بـ ٤٢١٠',
        total: 350,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(StoreOrderConfirmedScreen), findsOneWidget);
    expect(find.text(cart.cubit.state.lastOrder!.orderNumber), findsOneWidget);
  });

  testWidgets('with no name on the session the greeting keeps its words', (
    tester,
  ) async {
    final navKey = GlobalKey<NavigatorState>();
    final cart = StoreCartFeature(repository: FakeStoreCartRepository())
      ..init(ctx);
    final payment = StorePaymentFeature(
      repository: FakeStorePaymentRepository(),
    )..init(ctx);
    final orders = StoreOrdersFeature(repository: FakeStoreOrdersRepository())
      ..init(ctx);
    StoreConnector(
      eventBus: bus,
      features: [cart, payment, orders],
      sessionUserId: () => 'u1',
      navigator: () => navKey.currentState,
      customerName: () => '',
    ).mount();
    final routes = <String, WidgetBuilder>{
      ...cart.routes,
      ...payment.routes,
      ...orders.routes,
    };
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        onGenerateRoute: (settings) {
          final builder = routes[settings.name];
          if (builder == null) return null;
          return MaterialPageRoute<void>(builder: builder, settings: settings);
        },
        home: const Scaffold(body: Center(child: Text('السلة'))),
      ),
    );
    await tester.runAsync(() async {
      await cart.cubit.loadFor('u1');
    });
    cart.cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    // The cart cannot price delivery without a city, and checkout refuses to
    // start without one: the flow test has to pick it like a customer does.
    await tester.runAsync(
      () => cart.cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 45),
      ),
    );
    await tester.runAsync(cart.cubit.confirmOrder);
    await tester.pumpAndSettle();

    expect(find.byType(StoreOrderConfirmedScreen), findsOneWidget);
    expect(
      find.text(
        'شكرًا! هنجهز طلبك ونشحنه في أقرب وقت، '
        'وهيوصلك إشعار أول ما يتحرك.',
      ),
      findsOneWidget,
    );
  });
}
