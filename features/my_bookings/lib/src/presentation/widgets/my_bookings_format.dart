import 'package:app_core/app_core.dart';

/// The app's digits: Arabic-Indic in an Arabic app, Latin in an English one.
String myBookingsDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String myBookingsPrice(int amount) => AppMoney.price(amount);
