import 'package:feature_cart/src/domain/entities/cart.dart';
import 'package:app_core/app_core.dart';
import 'package:feature_cart/src/presentation/widgets/cart_entry_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the entry keeps the r5 measurements: 54 tile, 12.5 name, '
      'price in the accent colour at 12, a 9-radius stepper pill', (
    tester,
  ) async {
    final entry = CartEntry(
      itemId: 'dish-1',
      itemName: 'برجر اللحم',
      sizeLabel: 'وسط',
      extraLabels: const ['جبنة زيادة'],
      quantity: 2,
      unitPrice: 145,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: CartEntryTile(
                entry: entry,
                onQuantityChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );

    final tile = tester.widget<Container>(
      find.byKey(const Key('cart.entry.dish-1.tile')),
    );
    expect(tile.constraints?.maxWidth, 54);
    expect(tile.constraints?.maxHeight, 54);

    final name = tester.widget<Text>(find.text('برجر اللحم'));
    expect(name.style?.fontSize, 12.5);
    expect(name.style?.fontWeight, FontWeight.w800);

    final options = tester.widget<Text>(find.text('وسط + جبنة زيادة'));
    expect(options.style?.fontSize, 9.5);

    // The price is the only text drawn in the accent colour.
    final price = tester
        .widgetList<Text>(find.byType(Text))
        .firstWhere((t) => t.style?.color == Midnight.action);
    expect(price.style?.fontSize, 12);
    expect(price.style?.fontWeight, FontWeight.w800);

    // The stepper is one pill around both buttons, not two loose squares.
    final pill = tester.widget<Container>(
      find
          .ancestor(
            of: find.byKey(const Key('cart.entry.dish-1.plus')),
            matching: find.byType(Container),
          )
          .last,
    );
    final decoration = pill.decoration! as BoxDecoration;
    expect(decoration.borderRadius, BorderRadius.circular(9));

    expect(find.byKey(const Key('cart.entry.dish-1.minus')), findsOneWidget);
    expect(find.text('٢'), findsOneWidget);
  });
}
