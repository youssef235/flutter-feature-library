import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The prescription button on an order card: it exists only when the host
/// has a prescription screen to open, it says which order asked, and a
/// canceled order never offers one.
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

  Future<void> pumpOrders(
    WidgetTester tester, {
    void Function(StoreOrder order)? onPrescriptionTap,
  }) async {
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => cubit.loadFor('u1'));
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: StoreOrdersScreen(
            userId: 'u1',
            onPrescriptionTap: onPrescriptionTap,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('without a host hook no card offers the prescription button', (
    tester,
  ) async {
    await pumpOrders(tester);
    expect(find.text('ارفع صورة الروشتة'), findsNothing);
  });

  testWidgets('the button names the order it was pressed for', (tester) async {
    final asked = <String>[];
    await pumpOrders(tester, onPrescriptionTap: (o) => asked.add(o.number));

    final button = find.text('ارفع صورة الروشتة').first;
    expect(button, findsOneWidget);
    await tester.tap(button);
    await tester.pump();

    expect(asked, isNotEmpty);
    expect(asked.first, startsWith('SO-'));
  });

  testWidgets('a canceled order takes no prescription', (tester) async {
    await pumpOrders(tester, onPrescriptionTap: (_) {});
    await tester.runAsync(
      () => cubit.selectTab('u1', StoreOrdersTab.canceled),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('ملغية'), findsOneWidget);
    // The canceled tab is on screen and still shows no upload button.
    expect(find.text('ارفع صورة الروشتة'), findsNothing);
  });
}
