import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A bare `TextStyle(fontSize: …)` carries no font family: the heading drew in
/// the platform's default font while every other word on the screen used the
/// app's own Arabic family.
void main() {
  testWidgets('the past-orders heading is drawn in the app font family', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = OrdersCubit(
      // The demo history has past orders; the heading only draws when there
      // is at least one.
      repository: FakeOrdersRepository.demo(),
      eventBus: EventBus(),
    );
    await cubit.loadFor('u-1');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: OrdersScreen(onOpenOrder: (_) {}),
        ),
      ),
    );
    // The heading belongs to the «سابقة» tab.
    await tester.tap(find.text('سابقة'));
    await tester.pump();

    final heading = tester.widget<Text>(find.text('أحدث الطلبات السابقة'));
    expect(
      heading.style?.fontFamily,
      isNotNull,
      reason: 'a heading with no family falls back to the default font',
    );
    expect(heading.style?.fontFamily, MidnightType.section.fontFamily);
    expect(heading.style?.fontSize, 13);
  });
}
