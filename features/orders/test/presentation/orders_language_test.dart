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

/// Money is ours to format, so an English screen must never print it in
/// Arabic-Indic digits. The screen has to show a price at all, or the check
/// proves nothing.
final _money = RegExp(r'ج\.م|ر\.س|د\.إ|EGP|SAR|AED|\$');

void expectEnglishMoney(WidgetTester tester) {
  final arabicDigit = RegExp(r'[\u0660-\u0669]');
  final money = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
      .where(_money.hasMatch)
      .toList();
  expect(money, isNotEmpty, reason: 'no price on the screen to check');
  final offenders = money.where(arabicDigit.hasMatch).toList();
  expect(offenders, isEmpty, reason: 'Arabic digits in a price: $offenders');
}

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
    expectEnglishMoney(tester);
    for (final arabic in ['إتمام الطلب', 'عنوان التوصيل', 'سرعة التوصيل']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
