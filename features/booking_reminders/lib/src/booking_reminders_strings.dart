import 'package:app_core/app_core.dart';

/// The words the reminders screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingRemindersStrings {
  const BookingRemindersStrings({
    this.isArabic = true,
    required this.title,
    required this.error,
    required this.soon,
    required this.upcoming,
    required this.countOneTpl,
    required this.countManyTpl,
  });

  final String title;
  final String error;
  final String soon;
  final String upcoming;
  final String countOneTpl;
  final String countManyTpl;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static BookingRemindersStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// «٣ تذكيرات» / «2 reminders», in the app's own digits and plural form.
  ///
  /// Arabic says one, two and then a number («٢ تذكير»); English only has a
  /// singular for exactly one, so two reminders are «2 reminders».
  String count(int n) {
    final singular = isArabic ? n < 3 : n == 1;
    return (singular ? countOneTpl : countManyTpl).replaceAll(
      '{n}',
      AppMoney.digits('$n'),
    );
  }

  static const BookingRemindersStrings ar = BookingRemindersStrings(
    title: 'تذكيرات المواعيد',
    error: 'حصل خطأ',
    soon: 'قريبًا',
    upcoming: 'حجوزاتك الجاية',
    countOneTpl: '{n} تذكير',
    countManyTpl: '{n} تذكيرات',
  );

  static const BookingRemindersStrings en = BookingRemindersStrings(
    isArabic: false,
    title: 'Appointment reminders',
    error: 'Something went wrong',
    soon: 'Soon',
    upcoming: 'Your upcoming bookings',
    countOneTpl: '{n} reminder',
    countManyTpl: '{n} reminders',
  );
}
