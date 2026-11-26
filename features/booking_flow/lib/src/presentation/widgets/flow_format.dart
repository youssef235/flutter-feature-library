/// Western digits -> Arabic-Indic, matching the designs' numbers; a
/// dot becomes the Arabic decimal separator (٤٫٩).
String flowArabicDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    if (c == '.') return '٫';
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// ١٢٠ ج style price.
String flowArabicPrice(int priceEgp) =>
    '${flowArabicDigits('$priceEgp')} ج';

/// ٤٥ دقيقة style duration.
String flowArabicDuration(int durationMin) =>
    '${flowArabicDigits('$durationMin')} دقيقة';
