import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/menu.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
String catalogDigits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// 85 -> "٨٥ ج".
String catalogPrice(num price) =>
    '${catalogDigits(price.round().toString())} ج';

/// Dish glyph from its category (Material stand-in for the design art).
IconData dishIcon(String categoryId) {
  if (categoryId.contains('burger')) return Icons.lunch_dining;
  if (categoryId.contains('shawarma')) return Icons.kebab_dining;
  if (categoryId.contains('pizza')) return Icons.local_pizza;
  if (categoryId.contains('snack') || categoryId.contains('side')) {
    return Icons.fastfood;
  }
  if (categoryId.contains('drink')) return Icons.local_drink_outlined;
  if (categoryId.contains('dessert')) return Icons.icecream_outlined;
  return Icons.restaurant;
}

/// The dish glyph tile used on cards and heroes.
class DishGlyph extends StatelessWidget {
  const DishGlyph({super.key, required this.categoryId, this.size = 54});

  final String categoryId;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: MidnightTint.amber.acc.withValues(alpha: 0.200),
        borderRadius: BorderRadius.circular(size * .27),
      ),
      child: Icon(
        dishIcon(categoryId),
        size: size * .52,
        color: MidnightTint.amber.acc,
      ),
    );
  }
}

extension MenuItemFormat on MenuItem {
  String get priceLabel => catalogPrice(price);
}
