import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_orders/src/presentation/screens/checkout_screen.dart';
import 'package:feature_orders/src/presentation/screens/order_confirm_screen.dart';
import 'package:feature_orders/src/presentation/screens/orders_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

CheckoutCart sampleCart() => const CheckoutCart(
      restaurantName: 'مطعم الشرق',
      lines: [OrderLine(itemName: 'برجر كلاسيك', quantity: 2)],
      subtotal: 250,
      serviceFee: 5,
    );

void main() {
  group('Orders screens', () {
    testWidgets('checkout renders sections and reprices on speed change',
        (tester) async {
      final cubit = OrdersCubit(
          repository: FakeOrdersRepository(), eventBus: EventBus());
      await cubit.loadFor('u-1');
      cubit.beginCheckout(sampleCart());

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(value: cubit, child: const CheckoutScreen()),
      ));

      expect(find.text('إتمام الطلب'), findsOneWidget);
      expect(find.text('سرعة التوصيل'), findsOneWidget);
      expect(find.text('تأكيد الطلب — 270 ج'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orders.speed.pickup')));
      await tester.pump();

      expect(find.text('تأكيد الطلب — 255 ج'), findsOneWidget);
    });

    testWidgets('confirm screen shows the placed order', (tester) async {
      final cubit = OrdersCubit(
          repository: FakeOrdersRepository(), eventBus: EventBus());
      await cubit.loadFor('u-1');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();
      var backHome = false;

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: OrderConfirmScreen(onBackHome: () => backHome = true),
        ),
      ));

      expect(find.text('تم استلام طلبك!'), findsOneWidget);
      expect(find.text('#1043'), findsOneWidget);

      await tester.tap(find.byKey(const Key('orders.backHome')));
      expect(backHome, isTrue);
    });

    testWidgets('orders screen splits ongoing and past into tabs',
        (tester) async {
      final cubit = OrdersCubit(
          repository: FakeOrdersRepository(), eventBus: EventBus());
      await cubit.loadFor('u-1');
      cubit.beginCheckout(sampleCart());
      await cubit.confirm();

      await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(value: cubit, child: const OrdersScreen()),
      ));

      expect(find.text('جارية'), findsOneWidget);
      expect(find.text('سابقة'), findsOneWidget);
      expect(find.text('مطعم الشرق — #1043'), findsOneWidget);
      expect(find.text('تم التأكيد'), findsOneWidget);

      await tester.tap(find.text('سابقة'));
      await tester.pumpAndSettle();
      expect(find.text('مفيش طلبات هنا لسه'), findsOneWidget);
    });
  });
}
