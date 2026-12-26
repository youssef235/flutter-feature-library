import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<CartCubit> pump(WidgetTester tester, {bool withItems = true}) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = CartCubit(
      repository: FakeCartRepository(),
      eventBus: EventBus(),
      config: const CartConfig(deliveryFee: 15),
    );
    await tester.runAsync(() async {
      await cubit.loadFor('u-1');
      if (withItems) {
        await cubit.addDish(
          itemId: 'i1',
          itemName: 'Classic burger',
          sizeLabel: 'Medium',
          extraLabels: const ['Extra cheese'],
          quantity: 2,
          unitPrice: 125,
        );
      }
    });
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: CartScreen(onAddMore: () {}, onCheckout: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('a filled cart speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this cart used to answer in
    // Arabic whatever that choice said.
    await pump(tester);

    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Empty it'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Have a discount code?'), findsOneWidget);
    expect(find.text('Apply'), findsOneWidget);
    expect(find.text('Add more from the menu'), findsOneWidget);
    expect(find.textContaining('Checkout —'), findsOneWidget);
    for (final arabic in [
      'السلة',
      'تفريغ',
      'المجموع الفرعي',
      'التوصيل',
      'رسوم الخدمة',
      'الإجمالي',
      'هل لديك كود خصم؟',
      'تطبيق',
      'إضافة المزيد من المنيو',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    // The stepper's two buttons carry the dish's name in English.
    expect(find.bySemanticsLabel('One Classic burger more'), findsOneWidget);
    expect(find.bySemanticsLabel('One Classic burger less'), findsOneWidget);
  });

  testWidgets('an empty cart speaks the app language', (tester) async {
    await pump(tester, withItems: false);

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('You have not added anything yet.'), findsOneWidget);
    expect(
      find.text('Browse the products; anything you add will be here.'),
      findsOneWidget,
    );
    for (final arabic in ['سلتك فاضية', 'لم تُضف أي منتج بعد.']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the menu cart button and bar speak the app language', (
    tester,
  ) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = CartCubit(
      repository: FakeCartRepository(),
      eventBus: EventBus(),
      config: const CartConfig(deliveryFee: 15),
    );
    await tester.runAsync(() async {
      await cubit.loadFor('u-1');
      await cubit.addDish(
        itemId: 'i1',
        itemName: 'Burger',
        quantity: 1,
        unitPrice: 125,
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              MenuCartIcon(cubit: cubit, onOpen: () {}),
              MenuCartBar(cubit: cubit, onOpen: () {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Cart, 1 item'), findsOneWidget);
    expect(find.text('View the cart — 1 item'), findsOneWidget);
    expect(find.textContaining('EGP'), findsOneWidget);
    expect(find.text('عرض السلة — ١ صنف'), findsNothing);
    expect(find.textContaining(' ج'), findsNothing);
  });
}
