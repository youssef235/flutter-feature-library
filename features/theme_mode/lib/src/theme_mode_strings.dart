import 'package:app_core/app_core.dart';

/// The words the appearance screen draws, in the app's own language.
///
/// The owner picks Arabic or English per app, and this screen used to answer in
/// Arabic whatever that choice said. The pattern is the one
/// `features/store_catalog` established: one class, `ar` and `en`, and a getter
/// that reads [AppMoney.language].
final class ThemeModeStrings {
  const ThemeModeStrings({
    this.isArabic = true,
    required this.title,
    required this.back,
    required this.light,
    required this.dark,
    required this.system,
  });

  final String title;
  final String back;
  final String light;
  final String dark;
  final String system;

  /// Whether these words are Arabic.
  final bool isArabic;

  /// The strings for the app's own language.
  static ThemeModeStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const ThemeModeStrings ar = ThemeModeStrings(
    title: 'المظهر',
    back: 'رجوع',
    light: 'فاتح',
    dark: 'داكن',
    system: 'حسب الجهاز',
  );

  static const ThemeModeStrings en = ThemeModeStrings(
    isArabic: false,
    title: 'Appearance',
    back: 'Back',
    light: 'Light',
    dark: 'Dark',
    system: 'Follow the device',
  );
}
