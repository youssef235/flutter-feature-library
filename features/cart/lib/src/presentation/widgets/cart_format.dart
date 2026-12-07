import 'package:material_ui/material_ui.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
String cartDigits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// 250 -> "٢٥٠ ج".
String cartPrice(num amount) => '${cartDigits(amount.round().toString())} ج.م';

/// Dish glyph from the item id (Material stand-in for the design art).
IconData cartItemIcon(String itemId) {
  if (itemId.contains('burger')) return Icons.lunch_dining;
  if (itemId.contains('shawarma')) return Icons.kebab_dining;
  if (itemId.contains('pizza')) return Icons.local_pizza;
  if (itemId.contains('fries') || itemId.contains('snack')) {
    return Icons.fastfood;
  }
  if (itemId.contains('shake') || itemId.contains('drink')) {
    return Icons.local_drink_outlined;
  }
  return Icons.restaurant;
}
