import 'package:app_core/app_core.dart';

/// The words the booking enquiry chat draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this chat used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingChatStrings {
  const BookingChatStrings({
    this.isArabic = true,
    required this.title,
    required this.error,
    required this.today,
    required this.hint,
    required this.send,
  });

  final String title;
  final String error;
  final String today;
  final String hint;
  final String send;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static BookingChatStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const BookingChatStrings ar = BookingChatStrings(
    title: 'استفسار',
    error: 'حصل خطأ',
    today: 'النهاردة',
    hint: 'اكتب استفسارك...',
    send: 'إرسال',
  );

  static const BookingChatStrings en = BookingChatStrings(
    isArabic: false,
    title: 'Enquiry',
    error: 'Something went wrong',
    today: 'Today',
    hint: 'Write your enquiry...',
    send: 'Send',
  );
}
