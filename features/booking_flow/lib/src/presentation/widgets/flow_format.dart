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
String flowArabicPrice(int priceEgp) => '${flowArabicDigits('$priceEgp')} ج.م';

/// ٤٥ دقيقة style duration.
String flowArabicDuration(int durationMin) =>
    '${flowArabicDigits('$durationMin')} دقيقة';

/// The word for the half of the day a slot sits in, from the server's own
/// `period`. Never guessed: an unknown period adds no word at all.
String flowArabicPeriod(String period) => switch (period) {
  'morning' => 'صباحًا',
  'night' => 'مساءً',
  _ => '',
};

/// "خميس ١٠ ديسمبر — ١٠:٠٠ صباحًا": the one way a booking's time is written,
/// so the slots, confirm and my-bookings screens can never disagree.
String flowArabicSlot(
  String dateLabel,
  String timeLabel,
  String period, {
  String periodLabel = '',
}) {
  final label = periodLabel.trim();
  final word = label.isEmpty ? flowArabicPeriod(period) : label;
  return word.isEmpty ? '$dateLabel — $timeLabel' : '$dateLabel — $timeLabel $word';
}
