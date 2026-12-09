import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A delivered order already rated on the backend must not offer «قيم»
/// again: the card asks the host, and hides the action when it says yes.
void main() {
  Future<void> pumpPastTab(
    WidgetTester tester, {
    required Future<bool> Function(Order) isRated,
  }) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository.demo(),
      eventBus: EventBus(),
    );
    await cubit.loadFor('u-1');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: OrdersScreen(
            onOpenOrder: (_) {},
            onRate: (_) {},
            isRated: isRated,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('orders.tab.past')));
    await tester.pumpAndSettle();
  }

  testWidgets('an unrated delivered order keeps the قيم action', (
    tester,
  ) async {
    await pumpPastTab(tester, isRated: (_) async => false);
    expect(find.byKey(const Key('orders.card.rate.1045')), findsOneWidget);
  });

  testWidgets('a rated delivered order drops the قيم action', (tester) async {
    await pumpPastTab(tester, isRated: (_) async => true);
    expect(find.byKey(const Key('orders.card.rate.1045')), findsNothing);
  });
}
