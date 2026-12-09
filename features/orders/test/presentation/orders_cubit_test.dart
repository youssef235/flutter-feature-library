import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

CheckoutCart sampleCart() => const CheckoutCart(
  restaurantName: 'مطعم الشرق',
  lines: [
    OrderLine(
      itemName: 'برجر كلاسيك',
      quantity: 2,
      customization: 'وسط + جبنة زيادة + بيكون',
      unitPrice: 125,
    ),
    OrderLine(
      itemName: 'شاورما عربي',
      quantity: 1,
      customization: 'ثومية زيادة',
      unitPrice: 70,
    ),
    OrderLine(
      itemName: 'ميلك شيك لوتس',
      quantity: 1,
      customization: 'كريمة زيادة',
      unitPrice: 60,
    ),
  ],
  subtotal: 380,
  couponCode: 'SHARQ25',
  discount: 95,
  deliveryFee: 15, // the chosen delivery city's price
  serviceFee: 5,
);

void main() {
  group('OrdersCubit', () {
    late OrdersCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: eventBus,
      );
      await cubit.loadFor('u-1');
    });

    test('beginCheckout builds the draft with the design totals', () {
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());

      final draft = cubit.state.draft!;
      expect(draft.speed, DeliverySpeed.fast);
      expect(draft.total, 305); // 380 - 95 + 15 + 5
    });

    test('speed changes the window, never the delivery price', () {
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());

      // The delivery line is the city's price whatever the speed: only
      // pickup drops it, because nothing is delivered.
      cubit.selectSpeed(DeliverySpeed.normal);
      expect(cubit.state.draft!.total, 305);

      cubit.selectSpeed(DeliverySpeed.pickup);
      expect(cubit.state.draft!.deliveryFee, 0);
      expect(cubit.state.draft!.total, 290);
    });

    test(
      'confirm places the order, updates history and emits OrderPlaced',
      () async {
        cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
        cubit.beginCheckout(sampleCart());
        cubit.selectSpeed(DeliverySpeed.fast);
        cubit.setNotes('من غير مخلل');
        final events = <OrderPlaced>[];
        final sub = eventBus.on<OrderPlaced>().listen(events.add);

        await cubit.confirm();
        await Future<void>.delayed(Duration.zero);

        expect(cubit.state.status, OrdersStatus.placed);
        final order = cubit.state.lastPlaced!;
        expect(order.orderNumber, '#١٠٤٣');
        expect(order.status, OrderStatus.preparing);
        expect(order.subtotal, 380);
        expect(order.discount, 95);
        expect(order.total, 305);
        expect(order.notes, 'من غير مخلل');
        expect(cubit.state.orders.first, order);
        expect(cubit.state.draft, isNull);
        expect(events.single.order, order);
        sub.cancel();
      },
    );

    test('pickup places the order with no delivery address', () async {
      // The customer picks استلام من الفرع and never adds an address; the
      // order must still go through, and the receipt names the pickup.
      cubit.beginCheckout(sampleCart());
      cubit.selectSpeed(DeliverySpeed.pickup);

      await cubit.confirm();

      expect(cubit.state.status, OrdersStatus.placed);
      final order = cubit.state.lastPlaced!;
      expect(order.addressLabel, DeliverySpeed.pickup.label);
      expect(cubit.state.draft, isNull);
    });

    test('ongoing vs past split drives the tabs', () async {
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();

      expect(cubit.state.ongoing, hasLength(1));
      expect(cubit.state.past, isEmpty);
    });
  });
}
