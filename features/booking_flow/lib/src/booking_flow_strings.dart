import 'package:app_core/app_core.dart';

/// The words the booking flow draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingFlowStrings {
  const BookingFlowStrings({
    required this.error,
    required this.notFound,
    required this.chooseSlot,
    required this.slotChanged,
    required this.ok,
    required this.rescheduling,
    required this.confirmNewSlot,
    required this.confirmSlot,
    required this.step2of3,
    required this.morning,
    required this.evening,
    required this.noon,
    required this.closedWeekTpl,
    required this.closedThatDay,
    required this.allBooked,
    required this.noSlots,
    required this.pickAnotherDay,
    required this.booked,
    required this.available,
    required this.lastWeek,
    required this.nextWeek,
    required this.minutesTpl,
    required this.serverUnreachable,
    required this.slotTaken,
    required this.dayOff,
    required this.cannotReschedule,
    required this.packageGone,
    required this.signInAgain,
    required this.notYourBooking,
    required this.confirmTitle,
    required this.confirmOnsite,
    required this.confirmDepositTpl,
    required this.confirmPayTpl,
    required this.confirming,
    required this.cancelFromMyBookings,
    required this.servicePrice,
    required this.depositPercentTpl,
    required this.dueNow,
    required this.bookingDetails,
    required this.service,
    required this.specialist,
    required this.slot,
    required this.duration,
    required this.paymentMethod,
    required this.phoneLabel,
    required this.phoneHint,
    required this.phoneRequired,
    required this.phoneInvalid,
    required this.phoneSavedNote,
    required this.depositTitleTpl,
    required this.depositRestTpl,
    required this.fullTitleTpl,
    required this.nothingAtVenue,
    required this.payAtVenue,
    required this.noPaymentNow,
    required this.bookingConfirmed,
    required this.depositDueTpl,
    required this.restAtVenueTpl,
    required this.decimalSeparator,
  });

  final String error;

  /// A service, day or slot the server no longer has.
  final String notFound;
  final String chooseSlot;
  final String slotChanged;
  final String ok;
  final String rescheduling;
  final String confirmNewSlot;
  final String confirmSlot;
  final String step2of3;
  final String morning;
  final String evening;
  final String noon;
  final String closedWeekTpl;
  final String closedThatDay;
  final String allBooked;
  final String noSlots;
  final String pickAnotherDay;
  final String booked;
  final String available;
  final String lastWeek;
  final String nextWeek;
  final String minutesTpl;
  final String serverUnreachable;
  final String slotTaken;
  final String dayOff;
  final String cannotReschedule;
  final String packageGone;
  final String signInAgain;
  final String notYourBooking;
  final String confirmTitle;
  final String confirmOnsite;
  final String confirmDepositTpl;
  final String confirmPayTpl;
  final String confirming;
  final String cancelFromMyBookings;
  final String servicePrice;
  final String depositPercentTpl;
  final String dueNow;
  final String bookingDetails;
  final String service;
  final String specialist;
  final String slot;
  final String duration;
  final String paymentMethod;

  /// The mobile number the venue will call. It is the one field this flow
  /// asks for: a booking with no number is a booking the clinic cannot use.
  final String phoneLabel;
  final String phoneHint;
  final String phoneRequired;
  final String phoneInvalid;
  final String phoneSavedNote;
  final String depositTitleTpl;
  final String depositRestTpl;
  final String fullTitleTpl;
  final String nothingAtVenue;
  final String payAtVenue;
  final String noPaymentNow;
  final String bookingConfirmed;
  final String depositDueTpl;
  final String restAtVenueTpl;
  final String decimalSeparator;

  /// The strings for the app's own language.
  static BookingFlowStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String t(String tpl, String key, String value) =>
      tpl.replaceAll('{$key}', value);
  String closedWeek(String day, String date) =>
      closedWeekTpl.replaceAll('{day}', day).replaceAll('{date}', date);
  String minutes(String n) =>
      AppMoney.oneCount(minutesTpl.replaceAll('{n}', n));
  String confirmDeposit(String v) => confirmDepositTpl.replaceAll('{v}', v);
  String confirmPay(String v) => confirmPayTpl.replaceAll('{v}', v);
  String depositPercent(String n) => depositPercentTpl.replaceAll('{n}', n);
  String depositTitle(String v) => depositTitleTpl.replaceAll('{v}', v);
  String depositRest(String v) => depositRestTpl.replaceAll('{v}', v);
  String fullTitle(String v) => fullTitleTpl.replaceAll('{v}', v);
  String depositDue(String v) => depositDueTpl.replaceAll('{v}', v);
  String restAtVenue(String v) => restAtVenueTpl.replaceAll('{v}', v);

  static const BookingFlowStrings ar = BookingFlowStrings(
    error: 'حصل خطأ',
    notFound: 'هذا غير موجود.',
    chooseSlot: 'اختار الموعد',
    slotChanged: 'تم تغيير ميعاد الحجز.',
    ok: 'تمام',
    rescheduling: 'بنأجّل...',
    confirmNewSlot: 'تأكيد الموعد الجديد',
    confirmSlot: 'تأكيد الموعد',
    step2of3: 'الخطوة ٢ من ٣',
    morning: 'صباحًا',
    evening: 'مساءً',
    noon: 'ظهرًا',
    closedWeekTpl: 'يوم {day} {date} المكان مقفول — إجازة أسبوعية',
    closedThatDay: 'المكان مغلق في هذا اليوم',
    allBooked: 'كل المواعيد في هذا اليوم محجوزة',
    noSlots: 'لا توجد مواعيد متاحة في هذا اليوم',
    pickAnotherDay: 'اختر يومًا آخر من الشريط أعلاه.',
    booked: 'محجوز',
    available: 'متاح',
    lastWeek: 'الأسبوع الماضي',
    nextWeek: 'الأسبوع القادم',
    minutesTpl: '{n} دقيقة',
    serverUnreachable: 'تعذّر الوصول إلى السيرفر. جرّب مجددًا.',
    slotTaken: 'حُجز هذا الموعد من قبل. اختر موعدًا آخر.',
    dayOff: 'هذا اليوم إجازة. اختر يومًا آخر.',
    cannotReschedule: 'لا يمكن تأجيل هذا الحجز.',
    packageGone: 'هذه الباقة غير موجودة. ارجع واختر الباقة مرة أخرى.',
    signInAgain: 'سجّل دخولك مرة أخرى وجرّب.',
    notYourBooking: 'هذا الحجز ليس لك.',
    confirmTitle: 'تأكيد الحجز',
    confirmOnsite: 'أكّد الحجز — الدفع في المكان',
    confirmDepositTpl: 'أكّد الحجز — العربون المطلوب {v}',
    confirmPayTpl: 'أكّد الحجز — المطلوب {v}',
    confirming: 'بنأكد الحجز...',
    cancelFromMyBookings: 'يمكنك إلغاء حجزك من «حجوزاتي» قبل الموعد.',
    servicePrice: 'سعر الخدمة',
    depositPercentTpl: 'عربون مقدم ({n}٪)',
    dueNow: 'المطلوب',
    bookingDetails: 'تفاصيل الحجز',
    service: 'الخدمة',
    specialist: 'الأخصائي',
    slot: 'الموعد',
    duration: 'المدة',
    paymentMethod: 'طريقة الدفع',
    phoneLabel: 'رقم الموبايل',
    phoneHint: 'مثال: 01012345678',
    phoneRequired: 'اكتب رقم موبايل لتأكيد الحجز؛ العيادة تحتاج إلى الاتصال بك.',
    phoneInvalid: 'رقم الموبايل غير صحيح.',
    phoneSavedNote: 'يُحفظ الرقم في حسابك للمرات القادمة.',
    depositTitleTpl: 'عربون {v}',
    depositRestTpl: 'والباقي {v} كاش في المكان — بيثبت ميعادك',
    fullTitleTpl: 'المبلغ كامل {v}',
    nothingAtVenue: 'ولا شيء مطلوب في المكان',
    payAtVenue: 'ادفع في المكان',
    noPaymentNow: 'الحجز بيتأكد من غير دفع — بتدفع في المكان',
    bookingConfirmed: 'تم تأكيد الحجز!',
    depositDueTpl: 'العربون المطلوب {v}',
    restAtVenueTpl: ' والباقي {v} في المكان',
    decimalSeparator: '٫',
  );

  static const BookingFlowStrings en = BookingFlowStrings(
    error: 'Something went wrong',
    notFound: 'That is no longer there.',
    chooseSlot: 'Pick a time',
    slotChanged: 'Your booking time was changed.',
    ok: 'Done',
    rescheduling: 'Rescheduling...',
    confirmNewSlot: 'Confirm the new time',
    confirmSlot: 'Confirm the time',
    step2of3: 'Step 2 of 3',
    morning: 'am',
    evening: 'pm',
    noon: 'noon',
    closedWeekTpl: '{day} {date}: the venue is closed for its weekly day off',
    closedThatDay: 'The venue is closed that day',
    allBooked: 'Every time that day is booked',
    noSlots: 'No times available that day',
    pickAnotherDay: 'Pick another day from the strip above.',
    booked: 'Booked',
    available: 'Available',
    lastWeek: 'Last week',
    nextWeek: 'Next week',
    minutesTpl: '{n} minutes',
    serverUnreachable: 'I cannot reach the server. Try again.',
    slotTaken: 'That time was already booked. Pick another one.',
    dayOff: 'That day is a day off. Pick another one.',
    cannotReschedule: 'That booking cannot be rescheduled.',
    packageGone: 'That package is gone. Go back and pick it again.',
    signInAgain: 'Sign in again and try.',
    notYourBooking: 'That booking is not yours.',
    confirmTitle: 'Confirm the booking',
    confirmOnsite: 'Confirm the booking — pay at the venue',
    confirmDepositTpl: 'Confirm the booking — deposit {v}',
    confirmPayTpl: 'Confirm the booking — {v} due',
    confirming: 'Confirming the booking...',
    cancelFromMyBookings: 'You can cancel from My bookings before the time.',
    servicePrice: 'Service price',
    depositPercentTpl: 'Deposit ({n}%)',
    dueNow: 'Due now',
    bookingDetails: 'Booking details',
    service: 'Service',
    specialist: 'Specialist',
    slot: 'Time',
    duration: 'Duration',
    paymentMethod: 'Payment method',
    phoneLabel: 'Phone number',
    phoneHint: 'For example 01012345678',
    phoneRequired:
        'Add a mobile number so the booking can go through; the venue needs '
        'to call you.',
    phoneInvalid: 'That mobile number is not valid.',
    phoneSavedNote: 'Saved to your account for next time.',
    depositTitleTpl: 'Deposit {v}',
    depositRestTpl: 'The rest, {v}, is cash at the venue; it holds your time',
    fullTitleTpl: 'The full amount {v}',
    nothingAtVenue: 'Nothing is due at the venue',
    payAtVenue: 'Pay at the venue',
    noPaymentNow:
        'The booking is confirmed with no payment; you pay at the venue',
    bookingConfirmed: 'Your booking is confirmed!',
    depositDueTpl: 'Deposit due {v}',
    restAtVenueTpl: ' and the rest, {v}, at the venue',
    decimalSeparator: '.',
  );
}
