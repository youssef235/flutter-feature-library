import 'package:app_core/app_core.dart';

/// The app's digits. The decimal point stays a plain dot: ٤.٩, not ٤٫٩.
String bookingArabicDigits(String value) => AppMoney.digits(value);

/// ٤.٩ style rating.
String bookingArabicRating(double rating) =>
    bookingArabicDigits(rating.toStringAsFixed(1));

/// A price in the app's own currency.
String bookingArabicPrice(int amount) => AppMoney.price(amount);

/// ٤٥ دقيقة style duration.
String bookingArabicDuration(int durationMin) =>
    '${bookingArabicDigits('$durationMin')} دقيقة';

/// ١.٢ كم style distance.
String bookingArabicDistance(double distanceKm) =>
    '${bookingArabicDigits(distanceKm.toStringAsFixed(1))} كم';
