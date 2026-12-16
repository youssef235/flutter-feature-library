import 'package:app_core/app_core.dart';

/// The app's digits, from its own language setting.
String cartArabicDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String cartFormatPrice(num price) => AppMoney.price(price);
