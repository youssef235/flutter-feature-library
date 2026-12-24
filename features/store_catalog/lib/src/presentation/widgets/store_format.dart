import '../../store_catalog_strings.dart';

import 'package:app_core/app_core.dart';

/// The app's digits, from its own language setting.
String arabicDigits(String value) => AppMoney.digits(value);

/// 1499 -> "١٬٤٩٩": the amount alone, for a styled currency unit next to it.
String formatAmount(num price) => AppMoney.amount(price);

/// 1499 -> "١٬٤٩٩ ج.م", or "1,499 ر.س" for an app priced in riyals: one
/// currency format on every screen, from the app's own setting.
String formatPrice(num price) => AppMoney.price(price);

/// 1240 -> "١٬٢٤٠" (rating counts, sold counts).
String formatCount(num value) => AppMoney.count(value);

/// What the search bar says when the host passes no word of its own.
String get storeSearchHintFallback =>
    StoreCatalogStrings.forAppLanguage.searchPlaceholder;
