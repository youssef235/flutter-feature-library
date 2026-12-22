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

/// A count the server sends with a Latin suffix — «2.4K», «1200», «1.2M» —
/// in the Arabic shape the rest of the app uses: «٢٫٤ ألف», «١٫٢ ألف»,
/// «١٠ آلاف», «١٢٫٥ ألف». Anything already Arabic, or free text, comes back
/// untouched.
String bookingCountLabel(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return text;
  // The server sends the number already in Arabic digits with a Latin suffix:
  // «٢٫٤K». Read it, then write it whole.
  final ascii = _latinDigits(text).replaceAll('٫', '.').replaceAll(',', '.');
  final match = RegExp(r'^([0-9]+(?:\.[0-9]+)?)\s*([KkMm])?$').firstMatch(ascii);
  if (match == null) return text;
  final value = double.parse(match.group(1)!);
  final unit = (match.group(2) ?? '').toUpperCase();
  if (unit == 'M') {
    return value >= 10 && value == value.roundToDouble()
        ? '${bookingArabicDigits(value.toStringAsFixed(0))} ملايين'
        : '${_countDigits(value)} مليون';
  }
  final thousands = unit == 'K' ? value : value / 1000;
  if (unit != 'K' && value < 1000) return _countDigits(value);
  return thousands >= 10 && thousands == thousands.roundToDouble()
      ? '${bookingArabicDigits(thousands.toStringAsFixed(0))} آلاف'
      : '${_countDigits(thousands)} ألف';
}

/// One decimal at most, and none when the number is whole: ٢٫٤ and ٢, never
/// ٢٫٠.
String _countDigits(double value) {
  final whole = value == value.roundToDouble();
  // The Arabic decimal separator, like «٢٫٤ ألف» everywhere else in the app.
  return bookingArabicDigits(
    value.toStringAsFixed(whole ? 0 : 1),
  ).replaceAll('.', '٫');
}

/// ٠١٢٣٤٥٦٧٨٩ → 0123456789, so a number that arrives Arabic can be read.
String _latinDigits(String value) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    final char = String.fromCharCode(rune);
    final index = arabic.indexOf(char);
    buffer.write(index == -1 ? char : '$index');
  }
  return buffer.toString();
}
