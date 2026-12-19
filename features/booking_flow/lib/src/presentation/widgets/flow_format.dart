import 'package:app_core/app_core.dart';

/// The app's digits; in Arabic a dot becomes the Arabic decimal separator
/// (٤٫٩), and in English the number keeps its own dot.
String flowArabicDigits(String value) {
  final text = AppMoney.digits(value);
  return AppMoney.arabicDigits ? text.replaceAll('.', '٫') : text;
}

/// A price in the app's own currency.
String flowArabicPrice(int amount) => AppMoney.price(amount);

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
