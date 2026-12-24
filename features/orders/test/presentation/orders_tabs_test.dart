import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'r12 tabs: 12-radius pills, the active one on the tint gradient',
    (tester) async {
      tester.view.physicalSize = const Size(390, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = OrdersCubit(
        repository: FakeOrdersRepository(),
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
      await tester.pump();

      BoxDecoration decorationOf(String key) {
        final box = tester.widget<Container>(
          find
              .descendant(
                of: find.byKey(Key(key)),
                matching: find.byType(Container),
              )
              .first,
        );
        return box.decoration! as BoxDecoration;
      }

      final ongoing = decorationOf('orders.tab.ongoing');
      final past = decorationOf('orders.tab.past');
      expect(ongoing.gradient, isNotNull);
      expect(ongoing.borderRadius, BorderRadius.circular(12));
      expect(past.gradient, isNull);
      expect(past.border, isNotNull);
      expect(past.borderRadius, BorderRadius.circular(12));

      await tester.tap(find.byKey(const Key('orders.tab.past')));
      await tester.pump();
      expect(decorationOf('orders.tab.past').gradient, isNotNull);
      expect(decorationOf('orders.tab.ongoing').gradient, isNull);
    },
  );
}
