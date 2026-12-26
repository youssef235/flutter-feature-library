import 'package:app_core/app_core.dart';

/// The words the booking search draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said, down to the unit after a distance. The
/// pattern is the one `features/store_catalog` established: one class, `ar` and
/// `en`, and a getter that reads [AppMoney.language].
final class BookingSearchStrings {
  const BookingSearchStrings({
    this.isArabic = true,
    required this.title,
    required this.hint,
    required this.sortNearest,
    required this.sortRating,
    required this.sortCheapest,
    required this.sortOpen,
    required this.resultsTpl,
    required this.emptyNearby,
    required this.emptyQueryTpl,
    required this.error,
    required this.fromTpl,
    required this.metersTpl,
    required this.kilometersTpl,
    required this.ratingTpl,
  });

  final String title;
  final String hint;
  final String sortNearest;
  final String sortRating;
  final String sortCheapest;
  final String sortOpen;
  final String resultsTpl;
  final String emptyNearby;
  final String emptyQueryTpl;
  final String error;
  final String fromTpl;
  final String metersTpl;
  final String kilometersTpl;
  final String ratingTpl;

  /// Whether these words are Arabic; the digits and the decimal mark follow
  /// them.
  final bool isArabic;

  /// The strings for the app's own language.
  static BookingSearchStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// «١٫٤» in Arabic, «1.4» in English.
  String get decimalSeparator => isArabic ? '٫' : '.';

  String results(String count) => resultsTpl.replaceAll('{count}', count);

  String emptyQuery(String query) => emptyQueryTpl.replaceAll('{query}', query);

  String from(String price) => fromTpl.replaceAll('{price}', price);

  /// «٨٠٠ م» / «800 m»; a kilometre and more reads «١٫٤ كم» / «1.4 km».
  String distance(int meters) {
    if (meters < 1000) {
      return metersTpl.replaceAll('{n}', AppMoney.digits('$meters'));
    }
    final km = (meters / 1000)
        .toStringAsFixed(1)
        .replaceAll('.', decimalSeparator);
    return kilometersTpl.replaceAll('{n}', AppMoney.digits(km));
  }

  /// «★ ٤٫٨» / «★ 4.8».
  String rating(double r) => ratingTpl.replaceAll(
    '{n}',
    AppMoney.digits(r.toStringAsFixed(1).replaceAll('.', decimalSeparator)),
  );

  static const BookingSearchStrings ar = BookingSearchStrings(
    title: 'البحث',
    hint: 'ابحث عن صالون، عيادة، جيم...',
    sortNearest: 'الأقرب',
    sortRating: 'الأعلى تقييم',
    sortCheapest: 'الأرخص',
    sortOpen: 'مفتوح الآن',
    resultsTpl: '{count} نتايج قريبة منك',
    emptyNearby: 'لا توجد أماكن قريبة منك الآن.',
    emptyQueryTpl: 'لا توجد نتائج لـ«{query}». جرّب كلمة أخرى.',
    error: 'حصل خطأ',
    fromTpl: 'من {price}',
    metersTpl: '{n} م',
    kilometersTpl: '{n} كم',
    ratingTpl: '★ {n}',
  );

  static const BookingSearchStrings en = BookingSearchStrings(
    isArabic: false,
    title: 'Search',
    hint: 'Search for a salon, clinic, gym...',
    sortNearest: 'Nearest',
    sortRating: 'Best rated',
    sortCheapest: 'Cheapest',
    sortOpen: 'Open now',
    resultsTpl: '{count} results near you',
    emptyNearby: 'No places near you right now.',
    emptyQueryTpl: 'No results for "{query}". Try another word.',
    error: 'Something went wrong',
    fromTpl: 'From {price}',
    metersTpl: '{n} m',
    kilometersTpl: '{n} km',
    ratingTpl: '★ {n}',
  );
}
