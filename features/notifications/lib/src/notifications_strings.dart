import 'package:app_core/app_core.dart';

/// The words the notifications screens draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class NotificationsStrings {
  const NotificationsStrings({
    required this.title,
    required this.back,
    required this.markAllRead,
    required this.empty,
    required this.unavailable,
    required this.now,
    required this.minutesAgoTpl,
    required this.hoursAgoTpl,
    required this.yesterday,
    required this.today,
    required this.sendTitle,
    required this.sendSubject,
    required this.sendBody,
    required this.cancel,
    required this.send,
    required this.sending,
    required this.sendFailed,
  });

  final String title;
  final String back;
  final String markAllRead;
  final String empty;
  final String unavailable;
  final String now;
  final String minutesAgoTpl;
  final String hoursAgoTpl;
  final String yesterday;
  final String today;
  final String sendTitle;
  final String sendSubject;
  final String sendBody;
  final String cancel;
  final String send;
  final String sending;
  final String sendFailed;

  /// The strings for the app's own language.
  static NotificationsStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String minutesAgo(String n) => minutesAgoTpl.replaceAll('{n}', n);
  String hoursAgo(String n) => hoursAgoTpl.replaceAll('{n}', n);

  static const NotificationsStrings ar = NotificationsStrings(
    title: 'الإشعارات',
    back: 'رجوع',
    markAllRead: 'قراءة الكل',
    empty: 'لا إشعارات بعد',
    unavailable: 'الإشعارات غير متاحة دلوقتي.',
    now: 'دلوقتي',
    minutesAgoTpl: 'قبل {n} د',
    hoursAgoTpl: 'قبل {n} س',
    yesterday: 'أمس',
    today: 'اليوم',
    sendTitle: 'إرسال إشعار',
    sendSubject: 'العنوان',
    sendBody: 'النص',
    cancel: 'إلغاء',
    send: 'ابعت',
    sending: 'بيتبعت…',
    sendFailed: 'الإشعار مااتبعتش. جرّب تاني.',
  );

  static const NotificationsStrings en = NotificationsStrings(
    title: 'Notifications',
    back: 'Back',
    markAllRead: 'Mark all read',
    empty: 'No notifications yet',
    unavailable: 'Notifications are not available right now.',
    now: 'Now',
    minutesAgoTpl: '{n} min ago',
    hoursAgoTpl: '{n} h ago',
    yesterday: 'Yesterday',
    today: 'Today',
    sendTitle: 'Send a notification',
    sendSubject: 'Title',
    sendBody: 'Text',
    cancel: 'Cancel',
    send: 'Send',
    sending: 'Sending…',
    sendFailed: 'The notification did not send. Try again.',
  );
}
