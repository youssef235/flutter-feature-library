import 'package:app_core/app_core.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StorePaymentCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StorePaymentCubit(
      repository: FakeStorePaymentRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the payment screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the total, the method rows
    // and the pay button.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(
      () => cubit.loadFor('u1', total: 250, orderNumber: 'SO-1'),
    );

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StorePaymentScreen(strings: StorePaymentStrings.en),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('Order total'), findsOneWidget);
    expect(find.text('Cash on delivery'), findsWidgets);
    for (final arabic in ['الدفع', 'إجمالي الطلب', 'الدفع عند الاستلام']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
