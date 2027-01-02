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

  testWidgets('a rejected coupon is its own node, the field keeps its name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.enterText(
      find.byKey(const Key('cart.coupon.field')),
      'TEST123',
    );
    await tester.tap(find.byKey(const Key('cart.coupon.apply')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The error used to merge into the textbox and rename it to the error, so
    // a reader heard «هذا الكود غير موجود» as the field's own name.
    final field = tester.getSemantics(
      find.byKey(const Key('cart.coupon.field')),
    );
    expect(field.label, isNot(contains('مش موجود')));
    expect(field.value, 'TEST123');
    expect(find.bySemanticsLabel('هذا الكود غير موجود'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the cart screen renders lines, progress and the total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.runAsync(
      () => cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('سلة التسوق'), findsOneWidget);
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('الشحن المجاني'), findsOneWidget);
    expect(find.byKey(const Key('cart.shipping.remaining')), findsOneWidget);
    expect(find.byKey(const Key('cart.keep-shopping')), findsOneWidget);
    expect(find.textContaining('٥٬٠٩٨'), findsOneWidget);
    expect(find.textContaining('خصم تخفيضات الموسم'), findsOneWidget);
    expect(find.textContaining('إتمام الشراء'), findsOneWidget);
  });

  testWidgets('an empty cart is a proper empty screen, not one bare line', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final empty = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: eventBus,
    );
    await tester.runAsync(() => empty.loadFor('u1'));
    await tester.runAsync(() => empty.clear());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: empty, child: const StoreCartScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('cart.empty.title')), findsOneWidget);
    expect(find.text('سلتك فاضية'), findsOneWidget);
    expect(find.byKey(const Key('cart.empty.hint')), findsOneWidget);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('a screen reader can change a line: the steps are labelled', (
    tester,
  ) async {
    // Measured on the live store app: the cart's accessibility tree held
    // the totals and none of the lines - the steps are bare icons, so a
    // reader had no way to change a quantity or remove a line.
    final handle = tester.ensureSemantics();
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.bySemanticsLabel(RegExp('زوّد كمية')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('قلّل كمية')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('احذف')), findsWidgets);
    // The variant is part of the name. The same product in two sizes is two
    // rows, and «احذف تيشيرت أوفرسايز» on its own named neither of them.
    expect(
      find.bySemanticsLabel('احذف سنيكرز إير رانر مقاس ٤٢ بنفسجي ليلي'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('زوّد كمية تيشيرت أوفرسايز مقاس L أسود'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('the checkout screen confirms and shows the order number', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.runAsync(
      () => cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('عنوان الشحن'), findsOneWidget);
    // The customer no longer picks a shipping company.
    expect(find.text('شركة الشحن'), findsNothing);
    // The courier is the app's one method, shown in the summary with the
    // cost the server returned.
    expect(find.text('الشحن'), findsOneWidget);
    // The count is pieces, not lines: four pieces in three lines, and the
    // customer reads the number of things they are buying.
    expect(find.text('المنتجات (٤)'), findsOneWidget);
    // A store with no payment setup shows no card row at all: no dead
    // option, and nothing about the owner's keys on the customer's screen.
    expect(find.byKey(const Key('checkout.card.unavailable')), findsNothing);
    expect(find.textContaining('Paymob'), findsNothing);
    expect(find.text('طريقة الدفع'), findsOneWidget);

    await tester.runAsync(() => cubit.confirmOrder());
    // Flush the cubit's real-async stream deliveries into the tree.
    // BlocBuilder rebuilds only on delivered stream events; the
    // runAsync emissions land off the fake clock, so re-mount to read
    // the settled state directly.
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('تم تأكيد طلبك'), findsOneWidget);
    expect(find.textContaining('SO-'), findsOneWidget);
  });

  testWidgets(
    'a store with no delivery city offers pickup, not an empty list',
    (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final noCity = StoreCartCubit(
        repository: FakeStoreCartRepository(cities: const []),
        eventBus: eventBus,
      );
      addTearDown(noCity.close);
      await tester.runAsync(() => noCity.loadFor('u1'));
      noCity.selectAddress('شارع الهرم ٢٥');
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider.value(
            value: noCity,
            child: const StoreCheckoutScreen(),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // The checkout says how the order arrives instead of asking for a
      // city the owner never added.
      expect(find.text('طريقة الاستلام'), findsOneWidget);
      expect(find.text('استلام من الفرع'), findsWidgets);
      // Nothing to choose from is not a button: no «اختار», so no sheet.
      expect(find.byKey(const Key('checkout.change-city')), findsNothing);
      expect(find.text('اختار'), findsNothing);
      expect(find.textContaining('تأكيد الطلب'), findsOneWidget);
    },
  );

  testWidgets('a wide screen puts the summary beside the choices', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // The summary is its own column beside the choices, not a strip under
    // them: in RTL that puts the total to the left of the shipping section
    // and on the same screen as it, with no scrolling between the two.
    final total = tester.getTopLeft(find.text('الإجمالي'));
    final shipping = tester.getTopLeft(find.text('عنوان الشحن'));
    expect(total.dx, lessThan(shipping.dx));
    expect(total.dy, lessThan(shipping.dy + 200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('back to home after an order stays inside the preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.runAsync(
      () => cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      ),
    );
    await tester.runAsync(() => cubit.confirmOrder());
    final before = ShellHome.requests.value;
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/preview/store',
        onGenerateRoute: (s) => MaterialPageRoute<void>(
          settings: s,
          builder: (context) => s.name == '/preview/store'
              ? Scaffold(
                  body: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: const StoreCheckoutScreen(),
                        ),
                      ),
                    ),
                    child: const Text('shell open'),
                  ),
                )
              : const Scaffold(body: Text('login')),
        ),
      ),
    );
    await tester.tap(find.text('shell open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('تم تأكيد طلبك'), findsOneWidget);

    await tester.tap(find.text('العودة للرئيسية'));
    await tester.pumpAndSettle();
    expect(find.text('تم تأكيد طلبك'), findsNothing);
    expect(find.text('shell open'), findsOneWidget);
    expect(ShellHome.requests.value, before + 1);
  });

  testWidgets('the checkout address can be changed and the cart keeps it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    cubit.selectAddress('١٢ شارع التحرير، القاهرة');
    await tester.runAsync(
      () => cubit.selectCity(
        const StoreShippingCity(id: 'cty-giza', name: 'الجيزة', price: 30),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreCheckoutScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('checkout.change-address')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('checkout.address-field')),
      'شارع التحرير ٥، القاهرة',
    );
    // The dialog now asks for the number the courier calls: without it the
    // order cannot be delivered and Save refuses.
    await tester.enterText(
      find.byKey(const Key('checkout.address-phone')),
      '01012345678',
    );
    await tester.tap(find.byKey(const Key('checkout.address-save')));
    await tester.pumpAndSettle();

    expect(cubit.state.addressLabel, 'شارع التحرير ٥، القاهرة');
    expect(find.text('شارع التحرير ٥، القاهرة'), findsOneWidget);
  });
}
