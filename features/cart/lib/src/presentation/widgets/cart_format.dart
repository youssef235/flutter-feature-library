import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';

/// The app's digits, from its own language setting.
String cartDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String cartPrice(num amount) => AppMoney.price(amount);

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
