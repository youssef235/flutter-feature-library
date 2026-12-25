import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus eventBus;
  late StoreOrdersCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  testWidgets('the orders screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the tabs, the empty state
    // and every order card.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreOrdersScreen(
            userId: 'u1',
            strings: StoreOrdersStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('My orders'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Awaiting payment'), findsOneWidget);
    for (final arabic in ['طلباتي', 'الكل', 'بانتظار الدفع']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
