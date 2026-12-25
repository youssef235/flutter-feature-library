import 'package:app_core/app_core.dart';

import '../../booking_flow_strings.dart';

/// The weekday's own word, in the app's language.
///
/// The server names the day in Arabic («جمعة»); an English app reads the same
/// day in English, so the strip and the closed-day line agree with the rest of
/// the screen. An unknown word is left as it came.
const _weekdaysEn = <String, String>{
  'سبت': 'Sat',
  'أحد': 'Sun',
  'اثنين': 'Mon',
  'إثنين': 'Mon',
  'ثلاثاء': 'Tue',
  'أربعاء': 'Wed',
  'خميس': 'Thu',
  'جمعة': 'Fri',
};

String flowWeekday(String label) {
  if (AppMoney.language.isArabic) return label;
  return _weekdaysEn[label.trim()] ?? label;
}

/// The app's digits; in Arabic a dot becomes the Arabic decimal separator
/// (٤٫٩), and in English the number keeps its own dot.
String flowArabicDigits(String value) {
  final text = AppMoney.digits(value);
  return AppMoney.arabicDigits ? text.replaceAll('.', '٫') : text;
}

/// A price in the app's own currency.
String flowArabicPrice(int amount) => AppMoney.price(amount);

/// ٤٥ دقيقة style duration, in the app's own language.
String flowArabicDuration(int durationMin, [BookingFlowStrings? strings]) =>
    (strings ?? BookingFlowStrings.forAppLanguage).minutes(
      flowArabicDigits('$durationMin'),
    );

/// The word for the half of the day a slot sits in, from the server's own
/// `period`. Never guessed: an unknown period adds no word at all.
String flowArabicPeriod(String period, [BookingFlowStrings? strings]) {
  final t = strings ?? BookingFlowStrings.forAppLanguage;
  return switch (period) {
    'morning' => t.morning,
    'night' => t.evening,
    _ => '',
  };
}

/// "خميس ١٠ ديسمبر — ١٠:٠٠ صباحًا": the one way a booking's time is written,
/// so the slots, confirm and my-bookings screens can never disagree.
String flowArabicSlot(
  String dateLabel,
  String timeLabel,
  String period, {
  String periodLabel = '',
  BookingFlowStrings? strings,
}) {
  final label = periodLabel.trim();
  final word = label.isEmpty
      ? _flowFallbackPeriod(timeLabel, period, strings)
      : label;
  if (!AppMoney.language.isArabic) {
    // English reads the clock first. The server sends the slot and the date in
    // Arabic, so the digits are the app's and the date follows the time.
    final time = AppMoney.normalizeDigits(timeLabel);
    final date = AppMoney.normalizeDigits(dateLabel);
    final period = word.toUpperCase();
    return period.isEmpty ? '$time — $date' : '$time $period — $date';
  }
  return word.isEmpty
      ? '$dateLabel — $timeLabel'
      : '$dateLabel — $timeLabel $word';
}

final _flowClock = RegExp(r'([0-9\u0660-\u0669]{1,2})\s*:');

/// The word to write when the server sent no `periodLabel` of its own.
///
/// A slot labelled ١٢ with a morning period is noon, not midnight: the app
/// already reads it that way when it builds the booking's start instant, so
/// writing «صباحًا» next to ١٢ would name a different hour than the one the
/// reminder fires at.
String _flowFallbackPeriod(
  String timeLabel,
  String period, [
  BookingFlowStrings? strings,
]) {
  final t = strings ?? BookingFlowStrings.forAppLanguage;
  final word = flowArabicPeriod(period, strings);
  if (word != t.morning) return word;
  final clock = _flowClock.firstMatch(timeLabel);
  if (clock == null) return word;
  final hour = clock.group(1);
  return hour == '12' || hour == '١٢' ? t.noon : word;
}
