import 'package:app_core/app_core.dart';
import 'package:feature_orders/src/domain/entities/order.dart';
import 'package:feature_orders/src/presentation/widgets/orders_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(OrderStatus status) => MaterialApp(
  home: Scaffold(
    body: Center(child: StatusPill(status: status)),
  ),
);

BoxDecoration _decoration(WidgetTester tester, OrderStatus status) {
  final box = tester.widget<Container>(
    find.byKey(Key('orders.status.${status.name}')),
  );
  return box.decoration! as BoxDecoration;
}

Color _ink(WidgetTester tester, OrderStatus status) {
  final label = tester.widget<Text>(
    find.descendant(
      of: find.byKey(Key('orders.status.${status.name}')),
      matching: find.byType(Text),
    ),
  );
  return label.style!.color!;
}

void main() {
  tearDown(MidnightThemeConfig.reset);

  // The pill's ink used to be written by hand in the light page's colours. On
  // the dark canvas «تم التسليم» came out #1E7A4B — a dark green on a near
  // black chip — and the customer could not read his own order's status.
  testWidgets(
    'the pill ink follows the mode, not the page it was designed on',
    (tester) async {
      MidnightThemeConfig.light = false;
      await tester.pumpWidget(_host(OrderStatus.delivered));
      expect(_ink(tester, OrderStatus.delivered), SemanticColors.success);
      await tester.pumpWidget(_host(OrderStatus.cancelled));
      expect(_ink(tester, OrderStatus.cancelled), SemanticColors.danger);

      MidnightThemeConfig.light = true;
      await tester.pumpWidget(_host(OrderStatus.delivered));
      expect(_ink(tester, OrderStatus.delivered), const Color(0xFF1E7A4B));
      await tester.pumpWidget(_host(OrderStatus.cancelled));
      expect(_ink(tester, OrderStatus.cancelled), const Color(0xFFB3261E));
    },
  );

  testWidgets('r12 chip: filled soft tint, radius 8, label 9/800', (
    tester,
  ) async {
    await tester.pumpWidget(_host(OrderStatus.onTheWay));
    final live = _decoration(tester, OrderStatus.onTheWay);
    expect(live.color, Midnight.action.withValues(alpha: .13));
    expect(live.borderRadius, BorderRadius.circular(8));
    expect(live.border, isNull);
    final label = tester.widget<Text>(
      find.descendant(
        of: find.byKey(const Key('orders.status.onTheWay')),
        matching: find.byType(Text),
      ),
    );
    expect(label.style?.fontSize, 11);
    expect(label.style?.fontWeight, FontWeight.w800);

    await tester.pumpWidget(_host(OrderStatus.delivered));
    expect(
      _decoration(tester, OrderStatus.delivered).color,
      const Color(0xFF30A46C).withValues(alpha: .13),
    );

    await tester.pumpWidget(_host(OrderStatus.cancelled));
    expect(
      _decoration(tester, OrderStatus.cancelled).color,
      const Color(0xFFE5484D).withValues(alpha: .12),
    );
  });
}
