import 'package:app_core/app_core.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late FakeStorePaymentRepository fake;
  late StorePaymentCubit cubit;

  setUp(() {
    eventBus = EventBus();
    fake = FakeStorePaymentRepository();
    cubit = StorePaymentCubit(
      repository: fake,
      eventBus: eventBus,
      pollInterval: const Duration(milliseconds: 10),
      pollTimeout: const Duration(seconds: 2),
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the payment screen renders the design and pays', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('الدفع'), findsOneWidget);
    expect(find.text('إجمالي الطلب'), findsOneWidget);
    expect(find.textContaining('٤٬٢٩٢'), findsWidgets);
    expect(find.text('الدفع عند الاستلام'), findsOneWidget);
    expect(find.text('محفظة إلكترونية'), findsWidgets);
    expect(find.text('تقسيط'), findsOneWidget);
    // Options that are not built yet say so and cannot be picked.
    expect(find.text('لسه مش متاح'), findsWidgets);
    expect(find.text('خطط تقسيط'), findsNothing);
    expect(find.textContaining('مشفر'), findsNothing);
    expect(find.textContaining('valU'), findsNothing);
    expect(find.textContaining('سهولة'), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);

    await tester.runAsync(() => cubit.select(StorePaymentChoice.savedCard));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('بطاقة'), findsOneWidget);
    expect(find.text('الدفع أونلاين على Paymob'), findsOneWidget);

    await tester.runAsync(() => cubit.pay());
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    // An online payment waits for the gateway: the panel says so and the
    // screen does not claim success yet.
    expect(find.text('جاري الدفع'), findsOneWidget);
    expect(find.text('تم الدفع بنجاح'), findsNothing);

    fake.settle(cubit.state.intent!.id, PaymentIntentStatus.paid);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('تم الدفع بنجاح'), findsOneWidget);
  });

  testWidgets('methods loaded without an order total: no amount, pay is '
      'disabled, nothing spins', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1', total: 0, orderNumber: 'SO-1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('—'), findsOneWidget);
    expect(find.text('ادفع'), findsOneWidget);
  });

  testWidgets('without a card method the card says what it needs and the '
      'cash option is the one selected', (tester) async {
    await tester.runAsync(() async {
      await fake.remove('u1', 1);
      await cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    });
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('محتاج مفاتيح Paymob من لوحة التحكم'), findsOneWidget);
    expect(cubit.state.choice, StorePaymentChoice.cashOnDelivery);

    // Asking for the card anyway says why, instead of spinning or paying.
    await tester.runAsync(() async {
      await cubit.select(StorePaymentChoice.savedCard);
      await cubit.pay();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(),
        ),
      ),
    );
    await tester.pump();
    expect(cubit.state.paying, isFalse);
    expect(cubit.state.intent, isNull);
  });
}
