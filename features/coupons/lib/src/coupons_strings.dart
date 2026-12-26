import 'package:app_core/app_core.dart';

/// The words the coupons-and-offers screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class CouponsStrings {
  const CouponsStrings({
    this.isArabic = true,
    required this.title,
    required this.availableTpl,
    required this.expiredHeading,
    required this.use,
    required this.progressTitle,
    required this.progressBodyTpl,
    required this.orderOne,
    required this.orderMany,
    required this.notFound,
    required this.alreadyUsed,
    required this.expiredError,
  });

  final String title;
  final String availableTpl;
  final String expiredHeading;
  final String use;
  final String progressTitle;
  final String progressBodyTpl;
  final String orderOne;
  final String orderMany;
  final String notFound;
  final String alreadyUsed;
  final String expiredError;

  /// Whether these words are Arabic; the digits follow them.
  final bool isArabic;

  /// The strings for the app's own language.
  static CouponsStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  /// A count in the app's own digits.
  String count(num value) => AppMoney.digits('$value');

  /// «صالحة للاستخدام (٣)» / «Available to use (3)».
  String available(String n) => availableTpl.replaceAll('{n}', n);

  /// «اطلب ٢ مرات كمان واكسب …» / «Order 2 more orders and win …».
  String progressBody(String n, String reward) => progressBodyTpl
      .replaceAll('{n}', n)
      .replaceAll('{unit}', n == '1' || n == '١' ? orderOne : orderMany)
      .replaceAll('{reward}', Bidi.isolateIfForeign(reward));

  static const CouponsStrings ar = CouponsStrings(
    title: 'الكوبونات والعروض',
    availableTpl: 'صالحة للاستخدام ({n})',
    expiredHeading: 'منتهية',
    use: 'استخدام',
    progressTitle: 'قريب من كوبون جديد!',
    progressBodyTpl: 'اطلب {n} {unit} إضافية واكسب {reward}',
    orderOne: 'مرة',
    orderMany: 'مرات',
    notFound: 'هذا الكوبون غير موجود',
    alreadyUsed: 'استخدمت هذا الكوبون من قبل',
    expiredError: 'هذا الكوبون منتهي',
  );

  static const CouponsStrings en = CouponsStrings(
    isArabic: false,
    title: 'Coupons and offers',
    availableTpl: 'Available to use ({n})',
    expiredHeading: 'Expired',
    use: 'Use',
    progressTitle: 'Close to a new coupon!',
    progressBodyTpl: 'Order {n} more {unit} and win {reward}',
    orderOne: 'order',
    orderMany: 'orders',
    notFound: 'That coupon is not there',
    alreadyUsed: 'You used that coupon before',
    expiredError: 'That coupon has expired',
  );
}
