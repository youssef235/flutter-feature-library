/// Western digits -> Arabic-Indic, matching the designs' numbers.
String arabicDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// 1499 -> "١٬٤٩٩ ج" — the designs' price format.
String formatPrice(num price) {
  final whole = price.round().toString();
  final grouped = whole.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return '${arabicDigits(grouped)} ج';
}

/// 1240 -> "١٬٢٤٠" (rating counts, sold counts).
String formatCount(num value) {
  final grouped = value.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return arabicDigits(grouped);
}
