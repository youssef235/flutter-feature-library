import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_orders/src/presentation/widgets/checkout_sections.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

CheckoutCart sampleCart() => const CheckoutCart(
  restaurantName: 'مطعم الشرق',
  lines: [OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
  subtotal: 250,
  deliveryFee: 15, // the chosen delivery city's price
  serviceFee: 5,
);

void main() {
  group('Orders screens', () {
    testWidgets('checkout renders sections and pickup drops the delivery line', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(value: cubit, child: const CheckoutScreen()),
        ),
      );

      expect(find.text('إتمام الطلب'), findsOneWidget);
      expect(find.text('سرعة التوصيل'), findsOneWidget);
      expect(find.text('تأكيد الطلب — ٢٧٠ ج.م'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orders.speed.pickup')));
      await tester.pump();

      expect(find.text('تأكيد الطلب — ٢٥٥ ج.م'), findsOneWidget);
    });

    testWidgets('a pickup receipt talks about the branch, not a courier', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.beginCheckout(sampleCart());
      cubit.selectSpeed(DeliverySpeed.pickup);
      await cubit.confirm();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrderConfirmScreen(onBackHome: () {}),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('الاستلام من'), findsOneWidget);
      expect(find.text('الفرع'), findsOneWidget);
      expect(find.text('التوصيل إلى'), findsNothing);
      expect(find.text('جاهز للاستلام'), findsOneWidget);
      expect(find.text('الطيار'), findsNothing);
      expect(find.text('الوصول المتوقع'), findsNothing);
    });

    testWidgets('confirm screen shows the placed order', (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();
      var backHome = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrderConfirmScreen(onBackHome: () => backHome = true),
          ),
        ),
      );

      expect(find.text('تم استلام طلبك!'), findsOneWidget);
      expect(find.text('#١٠٤٣'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orders.backHome')));
      expect(backHome, isTrue);
    });

    testWidgets('orders screen splits ongoing and past into tabs', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrdersScreen(onOpenOrder: (_) {}),
          ),
        ),
      );

      expect(find.text('جارية'), findsOneWidget);
      expect(find.text('سابقة'), findsOneWidget);
      expect(find.text('مطعم الشرق'), findsOneWidget);
      expect(find.text('#١٠٤٣'), findsOneWidget);
      expect(find.text('قيد التحضير'), findsOneWidget);

      await tester.tap(find.text('سابقة'));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد طلبات هنا بعد'), findsOneWidget);
    });

    testWidgets('a delivered order offers قيم only when the host wires it', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var rated = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderCard(
              order: deliveredOrder(),
              onTap: () {},
              onRate: () => rated++,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('قيم'), findsOneWidget);
      await tester.tap(find.text('قيم'));
      expect(rated, 1);

      // Without the host's callback the action is not drawn at all: no dead
      // button on a delivered order.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: OrderCard(order: deliveredOrder(), onTap: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('قيم'), findsNothing);
    });

    testWidgets('tapping a card reports it for host navigation', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();
      Order? opened;

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrdersScreen(onOpenOrder: (order) => opened = order),
          ),
        ),
      );

      await tester.tap(find.text('مطعم الشرق'));
      expect(opened?.id, 1043);
    });
  });

  registerDetailTrackingTests();
}

/// The delivered #١٠٤٣ from design r11, exact numbers and labels.
Order deliveredOrder() => Order(
  id: 1043,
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
  status: OrderStatus.delivered,
  subtotal: 380,
  discount: 95,
  deliveryFee: 15,
  serviceFee: 5,
  total: 305,
  couponCode: 'SHARQ25',
  paymentLabel: 'فيزا تنتهي بـ ٤٢١٠',
  addressLabel: 'المنزل — ١٢ شارع التحرير، الدقي الدور ٣، شقة ٧',
  placedAt: DateTime.utc(2026, 11, 24, 20, 27),
  placedLabel: 'الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م',
);

/// The on-the-way order from design r10.
Order onTheWayOrder() => Order(
  id: 1044,
  restaurantName: 'مطعم الشرق',
  lines: const [OrderLine(itemName: 'برجر كلاسيك', quantity: 1)],
  status: OrderStatus.onTheWay,
  total: 140,
  paymentLabel: 'فيزا ٤٢١٠',
  addressLabel: 'المنزل',
  placedAt: DateTime.utc(2026, 11, 26, 19, 58),
  placedLabel: 'الثلاثاء ٢٤ نوفمبر، ٩:٥٨ م',
  steps: const [
    TrackingStep(
      label: 'تم تأكيد الطلب',
      timeLabel: '٩:٥٨ م',
      state: TrackingStepState.done,
    ),
    TrackingStep(
      label: 'جاري التحضير',
      timeLabel: '١٠:٠٤ م',
      state: TrackingStepState.done,
    ),
    TrackingStep(
      label: 'الطيار في الطريق',
      timeLabel: '١٠:١٣ م',
      state: TrackingStepState.current,
    ),
    TrackingStep(
      label: 'تم التسليم',
      timeLabel: 'متوقع ١٠:٢٥ م',
      state: TrackingStepState.upcoming,
    ),
  ],
  courier: const Courier(
    name: 'محمد سامي',
    rating: 4.9,
    vehicleLabel: 'دراجة نارية رقم ٤٥٢١',
  ),
);

void registerDetailTrackingTests() {
  group('Order detail + tracking screens (r11 / r10)', () {
    testWidgets('detail shows items, totals breakdown, address and payment', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.selectOrder(deliveredOrder());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrderDetailScreen(onTrack: () {}),
          ),
        ),
      );

      expect(find.text('طلب'), findsOneWidget);
      expect(find.text('#١٠٤٣'), findsOneWidget);
      expect(find.text('تم التسليم'), findsOneWidget);
      expect(find.text('مطعم الشرق'), findsOneWidget);
      expect(
        find.text('الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م'),
        findsOneWidget,
      );
      expect(find.text('الأصناف (٤)'), findsOneWidget);
      expect(find.text('وسط + جبنة زيادة + بيكون'), findsOneWidget);
      expect(find.text('المجموع الفرعي'), findsOneWidget);
      expect(find.text('الخصم (SHARQ25)'), findsOneWidget);
      expect(find.text('التوصيل + الخدمة'), findsOneWidget);
      expect(find.text('الإجمالي المدفوع'), findsOneWidget);
      expect(find.text('٣٠٥ ج.م'), findsOneWidget);
      expect(
        find.text('المنزل — ١٢ شارع التحرير، الدقي الدور ٣، شقة ٧'),
        findsOneWidget,
      );
      expect(find.text('فيزا تنتهي بـ ٤٢١٠'), findsOneWidget);
      // A delivered order with no gateway-paid step claims no payment.
      expect(find.text('تم الدفع بنجاح'), findsNothing);
      // A delivered order has no tracking call-to-action.
      expect(find.byKey(const Key('orders.track')), findsNothing);
    });

    testWidgets('tracking shows the courier card and the step timeline', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.selectOrder(onTheWayOrder());

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const OrderTrackingScreen(),
          ),
        ),
      );

      expect(find.text('الطيار في الطريق إليك'), findsOneWidget);
      expect(find.text('محمد سامي'), findsOneWidget);
      expect(find.textContaining('دراجة نارية رقم ٤٥٢١'), findsOneWidget);
      expect(find.text('تم تأكيد الطلب'), findsOneWidget);
      expect(find.text('جاري التحضير'), findsOneWidget);
      expect(find.text('الطيار في الطريق'), findsOneWidget);
      expect(find.text('متوقع ١٠:٢٥ م'), findsOneWidget);
    });

    testWidgets('an ongoing order offers tracking from its detail', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
        eventBus: EventBus(),
      );
      await cubit.loadFor('u-1');
      cubit.selectOrder(onTheWayOrder());
      var tracked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: OrderDetailScreen(onTrack: () => tracked = true),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('orders.track')));
      expect(tracked, isTrue);
    });
  });
}
