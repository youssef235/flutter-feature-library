/// A shipment's status is the platform's word, so an English app reads it in
/// English: «في الطريق» is «On the way».
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('the orders list names a status in English', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreOrdersScreen(userId: 'u1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Two orders are on the way in the fixture; the word is the platform's.
    expect(find.text('On the way'), findsWidgets);
    expect(find.text('في الطريق'), findsNothing);
  });

  testWidgets('the tracking steps are named in English', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.openTracking('u1', 'SO-2841'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreTrackingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order confirmed'), findsOneWidget);
    expect(find.text('Packed and handed to the courier'), findsOneWidget);
    expect(find.text('On the way to you'), findsOneWidget);
    expect(find.text('تم تأكيد الطلب'), findsNothing);
  });
}
