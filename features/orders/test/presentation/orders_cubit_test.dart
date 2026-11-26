import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

CheckoutCart sampleCart() => const CheckoutCart(
      restaurantName: 'مطعم الشرق',
      lines: [
        OrderLine(itemName: 'برجر كلاسيك', quantity: 2),
        OrderLine(itemName: 'شاورما عربي', quantity: 1),
      ],
      subtotal: 380,
      couponCode: 'SHARQ25',
      discount: 95,
      serviceFee: 5,
    );

void main() {
  group('OrdersCubit', () {
    late OrdersCubit cubit;
    late EventBus eventBus;

    setUp(() async {
      eventBus = EventBus();
      cubit = OrdersCubit(
          repository: FakeOrdersRepository(), eventBus: eventBus);
      await cubit.loadFor('u-1');
    });

    test('beginCheckout builds the draft with the design totals', () {
      cubit.beginCheckout(sampleCart());

      final draft = cubit.state.draft!;
      expect(draft.speed, DeliverySpeed.fast);
      expect(draft.total, 305); // 380 - 95 + 15 + 5
    });

    test('speed changes reprice the delivery line', () {
      cubit.beginCheckout(sampleCart());

      cubit.selectSpeed(DeliverySpeed.normal);
      expect(cubit.state.draft!.total, 298);

      cubit.selectSpeed(DeliverySpeed.pickup);
      expect(cubit.state.draft!.total, 290);
    });

    test('confirm places the order, updates history and emits OrderPlaced',
        () async {
      cubit.beginCheckout(sampleCart());
      cubit.selectSpeed(DeliverySpeed.fast);
      cubit.setNotes('من غير مخلل');
      final events = <OrderPlaced>[];
      final sub = eventBus.on<OrderPlaced>().listen(events.add);

      await cubit.confirm();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.status, OrdersStatus.placed);
      final order = cubit.state.lastPlaced!;
      expect(order.orderNumber, '#1043');
      expect(order.status, OrderStatus.confirmed);
      expect(order.total, 305);
      expect(order.notes, 'من غير مخلل');
      expect(cubit.state.orders.first, order);
      expect(cubit.state.draft, isNull);
      expect(events.single.order, order);
      sub.cancel();
    });

    test('ongoing vs past split drives the tabs', () async {
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();

      expect(cubit.state.ongoing, hasLength(1));
      expect(cubit.state.past, isEmpty);
    });
  });
}
