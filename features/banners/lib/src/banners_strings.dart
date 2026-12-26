import 'package:app_core/app_core.dart';

/// The words the banners draw, in the app's own language.
///
/// The owner picks Arabic or English per app, and these lines used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class BannersStrings {
  const BannersStrings({
    this.isArabic = true,
    required this.title,
    required this.back,
    required this.empty,
    required this.failed,
    required this.retry,
  });

  final String title;
  final String back;
  final String empty;
  final String failed;
  final String retry;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static BannersStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const BannersStrings ar = BannersStrings(
    title: 'بانرات',
    back: 'رجوع',
    empty: 'لا توجد عروض منشورة الآن',
    failed: 'تعذّر تحميل العروض',
    retry: 'إعادة المحاولة',
  );

  static const BannersStrings en = BannersStrings(
    isArabic: false,
    title: 'Banners',
    back: 'Back',
    empty: 'No offers published right now',
    failed: 'The offers could not load',
    retry: 'Try again',
  );
}
