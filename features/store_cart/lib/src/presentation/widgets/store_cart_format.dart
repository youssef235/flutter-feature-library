import '../../store_cart_strings.dart';

import 'package:app_core/app_core.dart';

import '../../domain/entities/store_cart.dart';

/// The app's digits, from its own language setting.
String cartArabicDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String cartFormatPrice(num price) => AppMoney.price(price);

/// A stored value inside a sentence in the app's own language.
///
/// The line's pieces are joined into one string, and an Arabic value sitting
/// between two neutral dashes pulls the price across itself: the English row
/// read «Size L — 350 — أسود EGP × 2». The isolate marks keep the value in
/// its own run, so the rest of the line stays in the app's order.
String cartIsolate(String value) => '\u2067$value\u2069';

/// The name a screen reader hears for a cart line: the product plus the
/// variant it was bought in.
///
/// A cart can hold the same product twice — the M and the L are separate
/// lines — and the two rows then announced the same «احذف تيشيرت أوفرسايز»
/// button, so a reader could not tell which line they were about to delete.
String cartSpokenName(StoreCartEntry entry) {
  final variant = [
    if (entry.sizeLabel.isNotEmpty)
      StoreCartStrings.forAppLanguage.size(
        AppMoney.normalizeDigits(entry.sizeLabel),
      ),
    if (entry.colorLabel.isNotEmpty) AppMoney.serverText(entry.colorLabel),
  ].join(' ');
  final name = AppMoney.serverText(entry.name);
  return variant.isEmpty ? name : '$name $variant';
}
