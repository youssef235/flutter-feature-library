import 'package:app_core/app_core.dart';

/// The words the deposit payment draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingPaymentStrings {
  const BookingPaymentStrings({
    required this.error,
    required this.title,
    required this.bookingNumberTpl,
    required this.service,
    required this.specialist,
    required this.venue,
    required this.slot,
    required this.depositDueNow,
    required this.restOnArrival,
    required this.ok,
    required this.myBookings,
    required this.setReminder,
    required this.paying,
    required this.payOnline,
    required this.paidTitle,
    required this.paidBody,
    required this.creatingTitle,
    required this.creatingBody,
    required this.waitingTitle,
    required this.waitingBody,
    required this.timedOutTitle,
    required this.timedOutBody,
    required this.failedTitle,
    required this.failedBody,
    required this.mismatchTitle,
    required this.mismatchBody,
    required this.startFailedTitle,
    required this.tryAgain,
    required this.nothingTitle,
    required this.nothingBody,
    required this.notFound,
    required this.noDeposit,
    required this.multiRef,
    required this.forbidden,
  });

  final String error;
  final String title;
  final String bookingNumberTpl;
  final String service;
  final String specialist;
  final String venue;
  final String slot;
  final String depositDueNow;
  final String restOnArrival;
  final String ok;
  final String myBookings;
  final String setReminder;
  final String paying;
  final String payOnline;
  final String paidTitle;
  final String paidBody;
  final String creatingTitle;
  final String creatingBody;
  final String waitingTitle;
  final String waitingBody;
  final String timedOutTitle;
  final String timedOutBody;
  final String failedTitle;
  final String failedBody;
  final String mismatchTitle;
  final String mismatchBody;
  final String startFailedTitle;
  final String tryAgain;
  final String nothingTitle;
  final String nothingBody;
  final String notFound;
  final String noDeposit;
  final String multiRef;
  final String forbidden;

  /// The strings for the app's own language.
  static BookingPaymentStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String bookingNumber(String n) => bookingNumberTpl.replaceAll('{n}', n);

  static const BookingPaymentStrings ar = BookingPaymentStrings(
    error: 'حصل خطأ',
    title: 'دفع العربون',
    bookingNumberTpl: 'حجز رقم {n}',
    service: 'الخدمة',
    specialist: 'الأخصائي',
    venue: 'المكان',
    slot: 'الموعد',
    depositDueNow: 'العربون المطلوب الآن',
    restOnArrival: 'الباقي عند الوصول',
    ok: 'تمام',
    myBookings: 'عرض حجوزاتي',
    setReminder: 'ضبط التذكير',
    paying: 'بندفع…',
    payOnline: 'ادفع العربون أونلاين',
    paidTitle: 'تم دفع العربون',
    paidBody: 'الحجز مؤكد والعربون اتسجل.',
    creatingTitle: 'بنجهّز الدفع…',
    creatingBody: 'لحظة واحدة.',
    waitingTitle: 'مستنيين تأكيد الدفع',
    waitingBody: 'إذا أُغلقت صفحة الدفع قبل الإتمام، اضغط «ادفع» مرة أخرى.',
    timedOutTitle: 'لا يوجد تأكيد بعد',
    timedOutBody: 'لم يصلنا الدفع. إذا خُصم منك، سيتأكد تلقائيًا بعد قليل.',
    failedTitle: 'الدفع مكتملش',
    failedBody: 'هل تريد المحاولة مجددًا؟',
    mismatchTitle: 'مبلغ العربون غير مطابق',
    mismatchBody:
        'أعاد السيرفر مبلغًا مختلفًا عن الحجز. لن نسحب أي مبلغ قبل أن يتطابقا.',
    startFailedTitle: 'لا يمكننا بدء الدفع',
    tryAgain: 'جرّب مجددًا.',
    nothingTitle: 'لا يوجد عربون مطلوب',
    nothingBody: 'هذا الحجز لا يحتاج إلى دفع الآن.',
    notFound: 'الحجز غير موجود',
    noDeposit: 'لا يوجد عربون على هذا الحجز، ولا مبلغ يُدفع',
    multiRef: 'الطلب فيه أكثر من مرجع، لا يمكننا بدء الدفع',
    forbidden: 'هذا الدفع غير مسموح',
  );

  static const BookingPaymentStrings en = BookingPaymentStrings(
    error: 'Something went wrong',
    title: 'Pay the deposit',
    bookingNumberTpl: 'Booking {n}',
    service: 'Service',
    specialist: 'Specialist',
    venue: 'Venue',
    slot: 'Time',
    depositDueNow: 'Deposit due now',
    restOnArrival: 'Rest on arrival',
    ok: 'Done',
    myBookings: 'See my bookings',
    setReminder: 'Set a reminder',
    paying: 'Paying…',
    payOnline: 'Pay the deposit online',
    paidTitle: 'The deposit is paid',
    paidBody: 'The booking is confirmed and the deposit is recorded.',
    creatingTitle: 'Preparing the payment…',
    creatingBody: 'One moment.',
    waitingTitle: 'Waiting on the payment confirmation',
    waitingBody: 'If the payment page closed early, press pay again.',
    timedOutTitle: 'No confirmation yet',
    timedOutBody:
        'The payment has not reached us. If you were charged, it confirms on its own shortly.',
    failedTitle: 'The payment did not complete',
    failedBody: 'Try again?',
    mismatchTitle: 'The deposit amount does not match',
    mismatchBody:
        'The server returned a different amount than the booking. Nothing is charged until they agree.',
    startFailedTitle: 'We cannot start the payment',
    tryAgain: 'Try again.',
    nothingTitle: 'No deposit needed',
    nothingBody: 'This booking needs no payment now.',
    notFound: 'That booking does not exist',
    noDeposit: 'That booking carries no deposit, so there is nothing to pay',
    multiRef:
        'The request carries more than one reference, so the payment cannot start',
    forbidden: 'That payment is not allowed',
  );
}
