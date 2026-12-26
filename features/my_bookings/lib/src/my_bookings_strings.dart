import 'package:app_core/app_core.dart';

/// The words my-bookings draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class MyBookingsStrings {
  const MyBookingsStrings({
    required this.error,
    required this.title,
    required this.tabUpcoming,
    required this.tabPast,
    required this.tabCanceled,
    required this.reminders,
    required this.empty,
    required this.statusCanceled,
    required this.statusCompleted,
    required this.statusConfirmed,
    required this.reschedule,
    required this.cancel,
    required this.rate,
    required this.yourRating,
    required this.detailTitle,
    required this.timeLeft,
    required this.hoursTpl,
    required this.minutesTpl,
    required this.details,
    required this.bookingNumber,
    required this.customer,
    required this.phone,
    required this.depositDue,
    required this.restAtVenue,
    required this.address,
    required this.canceling,
    required this.cancelBooking,
    required this.cancelNote,
    required this.rateBooking,
    required this.cancelQuestion,
    required this.cancelBody,
    required this.back,
    required this.yesCancel,
    required this.morning,
    required this.evening,
    required this.canceledNote,
    required this.cannotCancel,
    required this.notFound,
    required this.signInAgain,
  });

  final String error;
  final String title;
  final String tabUpcoming;
  final String tabPast;
  final String tabCanceled;
  final String reminders;
  final String empty;
  final String statusCanceled;
  final String statusCompleted;
  final String statusConfirmed;
  final String reschedule;
  final String cancel;
  final String rate;
  final String yourRating;
  final String detailTitle;
  final String timeLeft;
  final String hoursTpl;
  final String minutesTpl;
  final String details;
  final String bookingNumber;
  final String customer;
  final String phone;
  final String depositDue;
  final String restAtVenue;
  final String address;
  final String canceling;
  final String cancelBooking;
  final String cancelNote;
  final String rateBooking;
  final String cancelQuestion;
  final String cancelBody;
  final String back;
  final String yesCancel;
  final String morning;
  final String evening;
  final String canceledNote;
  final String cannotCancel;
  final String notFound;
  final String signInAgain;

  /// The strings for the app's own language.
  static MyBookingsStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String hours(String n) => AppMoney.oneCount(hoursTpl.replaceAll('{n}', n));
  String minutes(String n) =>
      AppMoney.oneCount(minutesTpl.replaceAll('{n}', n));

  static const MyBookingsStrings ar = MyBookingsStrings(
    error: 'حصل خطأ',
    title: 'حجوزاتي',
    tabUpcoming: 'قادمة',
    tabPast: 'سابقة',
    tabCanceled: 'ملغية',
    reminders: 'تذكيرات المواعيد',
    empty: 'لا توجد حجوزات هنا',
    statusCanceled: 'ملغي',
    statusCompleted: 'مكتمل',
    statusConfirmed: 'مؤكد',
    reschedule: 'إعادة جدولة',
    cancel: 'إلغاء',
    rate: 'قيّم',
    yourRating: 'تقييمك',
    detailTitle: 'تفاصيل الحجز',
    timeLeft: 'فاضل على ميعادك',
    hoursTpl: '{n} ساعة',
    minutesTpl: '{n} دقيقة',
    details: 'التفاصيل',
    bookingNumber: 'رقم الحجز',
    customer: 'العميل',
    phone: 'التليفون',
    depositDue: 'العربون المطلوب',
    restAtVenue: 'الباقي في المكان',
    address: 'العنوان',
    canceling: 'بنلغي...',
    cancelBooking: 'إلغاء الحجز',
    cancelNote: 'يمكنك إلغاء حجزك من هنا في أي وقت قبل الموعد.',
    rateBooking: 'قيّم الحجز',
    cancelQuestion: 'تلغي الحجز؟',
    cancelBody: 'سيُلغى الحجز نهائيًا ولن يمكن التراجع.',
    back: 'رجوع',
    yesCancel: 'أيوة، الغيه',
    morning: 'صباحًا',
    evening: 'مساءً',
    canceledNote: 'تم إلغاء الحجز',
    cannotCancel: 'لا يمكن إلغاء هذا الحجز.',
    notFound: 'هذا الحجز غير موجود.',
    signInAgain: 'سجّل دخولك مجددًا وجرّب.',
  );

  static const MyBookingsStrings en = MyBookingsStrings(
    error: 'Something went wrong',
    title: 'My bookings',
    tabUpcoming: 'Upcoming',
    tabPast: 'Past',
    tabCanceled: 'Canceled',
    reminders: 'Appointment reminders',
    empty: 'No bookings here',
    statusCanceled: 'Canceled',
    statusCompleted: 'Completed',
    statusConfirmed: 'Confirmed',
    reschedule: 'Reschedule',
    cancel: 'Cancel',
    rate: 'Rate',
    yourRating: 'Your rating',
    detailTitle: 'Booking details',
    timeLeft: 'Time left',
    hoursTpl: '{n} hours',
    minutesTpl: '{n} minutes',
    details: 'Details',
    bookingNumber: 'Booking number',
    customer: 'Customer',
    phone: 'Phone',
    depositDue: 'Deposit due',
    restAtVenue: 'Rest at the venue',
    address: 'Address',
    canceling: 'Canceling...',
    cancelBooking: 'Cancel the booking',
    cancelNote: 'You can cancel here any time before the time.',
    rateBooking: 'Rate the booking',
    cancelQuestion: 'Cancel the booking?',
    cancelBody: 'The booking is canceled for good and cannot be brought back.',
    back: 'Back',
    yesCancel: 'Yes, cancel it',
    morning: 'am',
    evening: 'pm',
    canceledNote: 'The booking was canceled',
    cannotCancel: 'That booking cannot be canceled.',
    notFound: 'That booking does not exist.',
    signInAgain: 'Sign in again and try.',
  );
}
