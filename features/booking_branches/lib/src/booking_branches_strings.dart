import 'package:app_core/app_core.dart';

/// The words the branches map draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said, down to the unit after a distance. The
/// pattern is the one `features/store_catalog` established: one class, `ar` and
/// `en`, and a getter that reads [AppMoney.language].
final class BookingBranchesStrings {
  const BookingBranchesStrings({
    this.isArabic = true,
    required this.title,
    required this.error,
    required this.noPins,
    required this.you,
    required this.open,
    required this.closed,
    required this.distanceTpl,
    required this.closesTpl,
    required this.addressClosesTpl,
    required this.bookHere,
    required this.directions,
  });

  final String title;
  final String error;
  final String noPins;
  final String you;
  final String open;
  final String closed;
  final String distanceTpl;
  final String closesTpl;
  final String addressClosesTpl;
  final String bookHere;
  final String directions;

  /// Whether these words are Arabic; the digits and the decimal mark follow
  /// them.
  final bool isArabic;

  /// The strings for the app's own language.
  static BookingBranchesStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// «١٫٤» in Arabic, «1.4» in English.
  String get decimalSeparator => isArabic ? '٫' : '.';

  /// A number in the app's own digits.
  String digits(String value) => AppMoney.digits(value);

  /// «يبعد ١٫٤ كم» / «1.4 km away».
  String distance(String km) => distanceTpl.replaceAll(
    '{n}',
    digits(km.replaceAll('.', decimalSeparator)),
  );

  String closes(String time) => closesTpl.replaceAll('{time}', time);

  String addressCloses(String address, String time) => addressClosesTpl
      .replaceAll('{address}', address)
      .replaceAll('{time}', time);

  static const BookingBranchesStrings ar = BookingBranchesStrings(
    title: 'الفروع على الخريطة',
    error: 'حصل خطأ',
    noPins: 'الفروع غير محدّدة على الخريطة',
    you: 'أنت',
    open: 'مفتوح',
    closed: 'مقفول',
    distanceTpl: 'يبعد {n} كم',
    closesTpl: 'يقفل {time}',
    addressClosesTpl: '{address} — يقفل {time}',
    bookHere: 'احجز في هذا الفرع',
    directions: 'الاتجاهات',
  );

  static const BookingBranchesStrings en = BookingBranchesStrings(
    isArabic: false,
    title: 'Branches on the map',
    error: 'Something went wrong',
    noPins: 'The branches have no pins on the map',
    you: 'You',
    open: 'Open',
    closed: 'Closed',
    distanceTpl: '{n} km away',
    closesTpl: 'Closes {time}',
    addressClosesTpl: '{address} — closes {time}',
    bookHere: 'Book this branch',
    directions: 'Directions',
  );
}
