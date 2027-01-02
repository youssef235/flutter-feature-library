import 'package:app_core/app_core.dart';

/// The words the booking catalogue draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and these screens used to answer
/// in Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BookingCatalogStrings {
  const BookingCatalogStrings({
    required this.error,
    required this.notFound,
    required this.specialties,
    required this.featuredSpecialists,
    required this.nearYou,
    required this.noServices,
    required this.searchHint,
    required this.fromPriceTpl,
    required this.goodMorning,
    required this.goodEvening,
    required this.greetingTpl,
    required this.whatToBook,
    required this.account,
    required this.tabHome,
    required this.tabMyBookings,
    required this.tabProfile,
    required this.reviewsCountTpl,
    required this.durationPrefix,
    required this.choosePackage,
    required this.back,
    required this.packagePrice,
    required this.startsFrom,
    required this.chooseSlot,
    required this.specialistProfile,
    required this.hisServices,
    required this.latestReviews,
    required this.rating,
    required this.yearsTpl,
    required this.experience,
    required this.bookingsCell,
    required this.commitmentTpl,
    required this.commitment,
    required this.specialistBookingUnavailable,
    required this.bookWithTpl,
    required this.venueTitle,
    required this.servicesTitle,
    required this.noServicesHere,
    required this.specialistsTitle,
    required this.noSpecialistsHere,
    required this.ratingTpl,
    required this.minutesTpl,
    required this.kmTpl,
    required this.millionsTpl,
    required this.millionTpl,
    required this.thousandsTpl,
    required this.thousandTpl,
    required this.decimalSeparator,
    required this.loadFailed,
    required this.venueLoadFailed,
  });

  final String error;

  /// A venue or service the server no longer has.
  final String notFound;
  final String specialties;
  final String featuredSpecialists;
  final String nearYou;
  final String noServices;
  final String searchHint;
  final String fromPriceTpl;
  final String goodMorning;
  final String goodEvening;
  final String greetingTpl;
  final String whatToBook;
  final String account;
  final String tabHome;
  final String tabMyBookings;
  final String tabProfile;
  final String reviewsCountTpl;
  final String durationPrefix;
  final String choosePackage;
  final String back;
  final String packagePrice;
  final String startsFrom;
  final String chooseSlot;
  final String specialistProfile;
  final String hisServices;
  final String latestReviews;
  final String rating;
  final String yearsTpl;
  final String experience;
  final String bookingsCell;
  final String commitmentTpl;
  final String commitment;
  final String specialistBookingUnavailable;
  final String bookWithTpl;
  final String venueTitle;
  final String servicesTitle;
  final String noServicesHere;
  final String specialistsTitle;
  final String noSpecialistsHere;
  final String ratingTpl;
  final String minutesTpl;
  final String kmTpl;
  final String millionsTpl;
  final String millionTpl;
  final String thousandsTpl;
  final String thousandTpl;
  final String decimalSeparator;
  final String loadFailed;
  final String venueLoadFailed;

  /// The strings for the app's own language.
  static BookingCatalogStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  String fromPrice(String p) => fromPriceTpl.replaceAll('{p}', p);
  String greeting(String g, String name) => name.isEmpty
      ? g
      : greetingTpl
            .replaceAll('{greeting}', g)
            .replaceAll('{name}', Bidi.isolateIfForeign(name));
  String reviewsCount(String n) =>
      AppMoney.oneCount(reviewsCountTpl.replaceAll('{n}', n));
  String years(String n) => AppMoney.oneCount(yearsTpl.replaceAll('{n}', n));
  String commitmentPct(String n) => commitmentTpl.replaceAll('{n}', n);
  String bookWith(String name) =>
      bookWithTpl.replaceAll('{name}', Bidi.isolateIfForeign(name));
  String ratingValue(String r) => ratingTpl.replaceAll('{r}', r);
  String minutes(String n) =>
      AppMoney.oneCount(minutesTpl.replaceAll('{n}', n));
  String km(String n) => kmTpl.replaceAll('{n}', n);
  String millions(String n) => millionsTpl.replaceAll('{n}', n);
  String million(String n) => millionTpl.replaceAll('{n}', n);
  String thousands(String n) => thousandsTpl.replaceAll('{n}', n);
  String thousand(String n) => thousandTpl.replaceAll('{n}', n);

  static const BookingCatalogStrings ar = BookingCatalogStrings(
    error: 'حصل خطأ',
    notFound: 'هذا المكان غير موجود أو أُزيل.',
    specialties: 'التخصصات',
    featuredSpecialists: 'أخصائيين مميزين',
    nearYou: 'قريب منك',
    noServices: 'لا توجد خدمات متاحة هنا بعد. عُد قريبًا.',
    searchHint: 'دور على خدمة أو أخصائي...',
    fromPriceTpl: 'من {p}',
    goodMorning: 'صباح الخير',
    goodEvening: 'مساء الخير',
    greetingTpl: '{greeting} يا {name}',
    whatToBook: 'ما الذي تريد حجزه اليوم؟',
    account: 'حسابي',
    tabHome: 'الرئيسية',
    tabMyBookings: 'حجوزاتي',
    tabProfile: 'حسابي',
    reviewsCountTpl: '({n} تقييم)',
    durationPrefix: 'المدة: ',
    choosePackage: 'اختار الباقة',
    back: 'رجوع',
    packagePrice: 'سعر الباقة',
    startsFrom: 'يبدأ من',
    chooseSlot: 'اختار الموعد',
    specialistProfile: 'ملف الأخصائي',
    hisServices: 'خدماته',
    latestReviews: 'آخر التقييمات',
    rating: 'التقييم',
    yearsTpl: '{n} سنين',
    experience: 'خبرة',
    bookingsCell: 'حجز',
    commitmentTpl: '{n}٪',
    commitment: 'التزام',
    specialistBookingUnavailable:
        'الحجز من صفحة الأخصائي غير متاح الآن — احجز من صفحة الخدمة.',
    bookWithTpl: 'احجز مع {name}',
    venueTitle: 'المكان',
    servicesTitle: 'الخدمات',
    noServicesHere: 'لا توجد خدمات متاحة في هذا المكان حاليًا',
    specialistsTitle: 'الأخصائيون',
    noSpecialistsHere: 'لا يوجد أخصائيون مسجّلون في هذا المكان',
    ratingTpl: 'تقييم {r}',
    minutesTpl: '{n} دقيقة',
    kmTpl: '{n} كم',
    millionsTpl: '{n} ملايين',
    millionTpl: '{n} مليون',
    thousandsTpl: '{n} آلاف',
    thousandTpl: '{n} ألف',
    decimalSeparator: '٫',
    loadFailed: 'تعذّر التحميل، جرّب مرة أخرى',
    venueLoadFailed: 'تعذّر تحميل المكان، جرّب مرة أخرى',
  );

  static const BookingCatalogStrings en = BookingCatalogStrings(
    error: 'Something went wrong',
    notFound: 'That place is gone or was removed.',
    specialties: 'Specialities',
    featuredSpecialists: 'Featured specialists',
    nearYou: 'Near you',
    noServices: 'No services here yet. Come back soon.',
    searchHint: 'Search a service or a specialist...',
    fromPriceTpl: 'From {p}',
    goodMorning: 'Good morning',
    goodEvening: 'Good evening',
    greetingTpl: '{greeting}, {name}',
    whatToBook: 'What are you booking today?',
    account: 'Account',
    tabHome: 'Home',
    tabMyBookings: 'My bookings',
    tabProfile: 'Account',
    reviewsCountTpl: '({n} reviews)',
    durationPrefix: 'Duration: ',
    choosePackage: 'Pick the package',
    back: 'Back',
    packagePrice: 'Package price',
    startsFrom: 'Starts at',
    chooseSlot: 'Pick a time',
    specialistProfile: 'Specialist profile',
    hisServices: 'Their services',
    latestReviews: 'Latest reviews',
    rating: 'Rating',
    yearsTpl: '{n} years',
    experience: 'Experience',
    bookingsCell: 'Bookings',
    commitmentTpl: '{n}%',
    commitment: 'On time',
    specialistBookingUnavailable:
        'Booking from the specialist page is not available now; book from the service page.',
    bookWithTpl: 'Book with {name}',
    venueTitle: 'Venue',
    servicesTitle: 'Services',
    noServicesHere: 'No services at this venue right now',
    specialistsTitle: 'Specialists',
    noSpecialistsHere: 'No specialists registered at this venue',
    ratingTpl: 'Rated {r}',
    minutesTpl: '{n} minutes',
    kmTpl: '{n} km',
    millionsTpl: '{n} million',
    millionTpl: '{n} million',
    thousandsTpl: '{n} thousand',
    thousandTpl: '{n} thousand',
    decimalSeparator: '.',
    loadFailed: 'Loading failed, try again',
    venueLoadFailed: 'Loading the venue failed, try again',
  );
}
