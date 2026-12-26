import 'package:app_core/app_core.dart';

/// The words the coupons screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class StoreCouponsStrings {
  const StoreCouponsStrings({
    this.isArabic = true,
    required this.title,
    required this.error,
    required this.availableHeading,
    required this.emptyAvailable,
    required this.usedHeading,
    required this.use,
    required this.notFound,
    required this.alreadyUsed,
    required this.expired,
    required this.stateActive,
    required this.stateUsed,
    required this.stateExpired,
  });

  final String title;
  final String error;
  final String availableHeading;
  final String emptyAvailable;
  final String usedHeading;
  final String use;
  final String notFound;
  final String alreadyUsed;
  final String expired;
  final String stateActive;
  final String stateUsed;
  final String stateExpired;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static StoreCouponsStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const StoreCouponsStrings ar = StoreCouponsStrings(
    title: 'الكوبونات',
    error: 'حصل خطأ',
    availableHeading: 'متاحة ليك',
    emptyAvailable: 'لا توجد كوبونات متاحة الآن',
    usedHeading: 'استخدمتها من قبل',
    use: 'استخدام',
    notFound: 'هذا الكوبون غير موجود',
    alreadyUsed: 'استُخدم هذا الكوبون من قبل',
    expired: 'انتهت صلاحية هذا الكوبون',
    stateActive: 'استخدام',
    stateUsed: 'مستخدم',
    stateExpired: 'منتهي',
  );

  static const StoreCouponsStrings en = StoreCouponsStrings(
    isArabic: false,
    title: 'Coupons',
    error: 'Something went wrong',
    availableHeading: 'Available to you',
    emptyAvailable: 'No coupons available right now',
    usedHeading: 'You used these before',
    use: 'Use',
    notFound: 'That coupon is not there',
    alreadyUsed: 'That coupon was already used',
    expired: 'That coupon has expired',
    stateActive: 'Use',
    stateUsed: 'Used',
    stateExpired: 'Expired',
  );
}
