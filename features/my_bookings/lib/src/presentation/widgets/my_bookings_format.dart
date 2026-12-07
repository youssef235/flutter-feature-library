/// Western digits -> Arabic-Indic (duplicated per rule 11).
String myBookingsDigits(String value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// ٣٠ ج style price.
String myBookingsPrice(int egp) => '${myBookingsDigits('$egp')} ج.م';
