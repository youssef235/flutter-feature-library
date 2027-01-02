import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:feature_orders/src/presentation/widgets/orders_format.dart';

void main() {
  test('a line glyph follows the dish name in either language', () {
    expect(orderLineIcon('برجر كلاسيك'), Icons.lunch_dining);
    expect(orderLineIcon('Classic Burger'), Icons.lunch_dining);
    expect(orderLineIcon('Chicken Shawarma'), Icons.kebab_dining);
    expect(orderLineIcon('Margherita Pizza'), Icons.local_pizza);
    expect(orderLineIcon('French Fries'), Icons.fastfood);
    expect(orderLineIcon('Chocolate Shake'), Icons.local_drink_outlined);
    expect(orderLineIcon('Grilled Salmon'), Icons.restaurant);
  });
}
