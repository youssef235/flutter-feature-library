import 'package:feature_orders/src/domain/entities/order.dart';
import 'package:feature_orders/src/presentation/widgets/orders_format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The chip now takes its accent from the theme, so the test brings a theme
/// with a known primary and checks against it instead of the old constant.
const Color _primary = Color(0xFFB24A21);

Widget _host(OrderStatus status) => MaterialApp(
  theme: ThemeData(colorScheme: ColorScheme.light(primary: _primary)),
  home: Scaffold(body: Center(child: StatusPill(status: status))),
);

BoxDecoration _decoration(WidgetTester tester, OrderStatus status) {
  final box = tester.widget<Container>(
    find.byKey(Key('orders.status.${status.name}')),
  );
  return box.decoration! as BoxDecoration;
}

void main() {
  testWidgets('r12 chip: filled soft tint, radius 8, label 9/800', (
    tester,
  ) async {
    await tester.pumpWidget(_host(OrderStatus.onTheWay));
    final live = _decoration(tester, OrderStatus.onTheWay);
    expect(live.color, _primary.withValues(alpha: .13));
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
