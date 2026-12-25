import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

CheckoutCart _cart() => const CheckoutCart(
  restaurantName: 'مطعم الشرق',
  lines: [OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
  subtotal: 250,
  deliveryFee: 15,
  serviceFee: 5,
);

void main() {
  testWidgets('the checkout speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the ordering screens used to
    // answer in Arabic whatever that choice said: the app bar, the section
    // headings, the payment row, the totals and the confirm button.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bus = EventBus();
    addTearDown(bus.dispose);
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository(),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await tester.runAsync(() => cubit.loadFor('u-1'));
    cubit.setDeliveryAddress('المنزل — شارع التحرير، الدقي');
    cubit.beginCheckout(_cart());

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const CheckoutScreen(strings: OrdersStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Checkout'), findsOneWidget);
    expect(find.text('Delivery address'), findsOneWidget);
    expect(find.text('Delivery speed'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    for (final arabic in ['إتمام الطلب', 'عنوان التوصيل', 'سرعة التوصيل']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
