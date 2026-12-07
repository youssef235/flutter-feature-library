/// Western digits -> Arabic-Indic, matching the designs' numbers. The
/// decimal point stays a plain dot: ٤.٩, not ٤٫٩.
String bookingArabicDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    if (c == '.') return '.';
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// ٤.٩ style rating.
String bookingArabicRating(double rating) =>
    bookingArabicDigits(rating.toStringAsFixed(1));

/// ٨٠ ج style price.
String bookingArabicPrice(int priceEgp) =>
    '${bookingArabicDigits('$priceEgp')} ج.م';

/// ٤٥ دقيقة style duration.
String bookingArabicDuration(int durationMin) =>
    '${bookingArabicDigits('$durationMin')} دقيقة';

/// ١.٢ كم style distance.
String bookingArabicDistance(double distanceKm) =>
    '${bookingArabicDigits(distanceKm.toStringAsFixed(1))} كم';
