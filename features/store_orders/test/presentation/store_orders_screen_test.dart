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

  Future<void> pumpOrders(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: const StoreOrdersScreen(userId: 'u1'),
      ),
    ),
  );

  testWidgets('the orders screen renders the design list', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpOrders(tester);
    await tester.pump();

    expect(find.text('طلباتي'), findsOneWidget);
    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('بانتظار الدفع'), findsOneWidget);
    expect(find.text('قيد التوصيل'), findsOneWidget);
    expect(find.text('تم التسليم'), findsWidgets);
    expect(find.text('ملغية'), findsOneWidget);
    expect(find.textContaining('SO-2841'), findsOneWidget);
    expect(find.text('في الطريق'), findsOneWidget);
    expect(find.textContaining('٢٨ نوفمبر'), findsOneWidget);
    expect(find.textContaining('٤٬٢٩٢'), findsOneWidget);
    expect(find.textContaining('منتج واحد'), findsOneWidget);
  });

  testWidgets('selecting a tab filters the cards', (tester) async {
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpOrders(tester);
    await tester.pump();

    await tester.runAsync(
      () => cubit.selectTab('u1', StoreOrdersTab.delivered),
    );
    await pumpOrders(tester);
    await tester.pump();

    expect(find.textContaining('SO-2841'), findsNothing);
    expect(find.textContaining('SO-2650'), findsOneWidget);
  });

  testWidgets('the tracking screen renders the timeline and totals', (
    tester,
  ) async {
    await tester.runAsync(() => cubit.openTracking('u1', 'SO-2841'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const StoreTrackingScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.textContaining('SO-2841'), findsOneWidget);
    // The courier company is not a step the customer chose: the tracking
    // screen shows the tracking number, not the company.
    expect(find.textContaining('أرامكس'), findsNothing);
    expect(find.textContaining('رقم التتبع'), findsOneWidget);
    expect(find.textContaining('447821930'), findsOneWidget);
    expect(find.text('تم تأكيد الطلب'), findsOneWidget);
    expect(find.text('في الطريق إليك'), findsOneWidget);
    expect(find.text('وصل مركز توزيع القاهرة'), findsOneWidget);
    // The totals block sits below the fold: scroll the list to build it.
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();
    expect(find.text('سنيكرز إير رانر'), findsOneWidget);
    expect(find.text('المجموع الفرعي'), findsOneWidget);
    expect(find.text('الإجمالي'), findsOneWidget);
    expect(find.textContaining('٤٬٢٩٢'), findsWidgets);
  });

  testWidgets('a screen nobody loaded asks for the list itself', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpOrders(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(find.textContaining('SO-2841'), findsOneWidget);
  });

  testWidgets('an empty tab shows the empty state with a way back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await pumpOrders(tester);
    await tester.pump();
    await tester.runAsync(
      () => cubit.selectTab('u1', StoreOrdersTab.canceled),
    );
    await pumpOrders(tester);
    await tester.pump();
    // The empty block names the tab that is showing: one message for every
    // tab meant pressing a filter on an empty list changed nothing at all.
    expect(find.text('لا توجد طلبات ملغية'), findsOneWidget);
    expect(find.text('لا يوجد طلب بعدات'), findsNothing);
    expect(find.text('ارجع للمتجر'), findsOneWidget);
  });
}
