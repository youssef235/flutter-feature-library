import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreCartCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  Future<void> pumpCart(
    WidgetTester tester, {
    StoreCartStrings? strings,
  }) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreCartScreen(strings: strings),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('the cart speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; the cart used to answer in
    // Arabic whatever that choice said: the title, the summary rows, the
    // coupon row and the checkout bar.
    addTearDown(AppMoney.reset);

    await pumpCart(tester);
    expect(find.text('سلة التسوق'), findsOneWidget);
    expect(find.text('إتمام الشراء'), findsWidgets);

    await pumpCart(tester, strings: StoreCartStrings.en);
    expect(find.text('Shopping cart'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Checkout'), findsWidgets);
    expect(find.text('Coupon code'), findsWidgets);

    for (final arabic in [
      'سلة التسوق',
      'المجموع الفرعي',
      'إتمام الشراء',
      'كود الخصم',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the checkout speaks the app language', (tester) async {
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(strings: StoreCartStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Shipping address'), findsOneWidget);
    expect(find.text('Payment method'), findsOneWidget);
    expect(find.text('Checkout'), findsWidgets);
    for (final arabic in ['عنوان الشحن', 'طريقة الدفع', 'إتمام الشراء']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
