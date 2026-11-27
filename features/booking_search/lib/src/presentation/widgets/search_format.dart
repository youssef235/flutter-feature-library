const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arabicDigits(String s) => s
    .split('')
    .map((c) => RegExp(r'\d').hasMatch(c) ? _digits[int.parse(c)] : c)
    .join();

/// ٨٠٠ م under a km, else ١٫٤ كم.
String distanceLabel(int meters) {
  if (meters < 1000) return arabicDigits('$meters م');
  return arabicDigits(
    '${(meters / 1000).toStringAsFixed(1)} كم',
  ).replaceAll('.', '٫');
}

String ratingLabel(double r) =>
    arabicDigits('★ ${r.toStringAsFixed(1)}').replaceAll('.', '٫');
