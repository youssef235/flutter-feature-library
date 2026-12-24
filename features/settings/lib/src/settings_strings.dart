import 'package:app_core/app_core.dart';

/// The words the settings screen shows. Passed at mount time (rule 9), so
/// the screen itself holds no language: the platform and the generated apps
/// are Arabic products and use [ar] by default; [en] is for a host that
/// wants English.
final class SettingsStrings {
  const SettingsStrings({
    required this.title,
    required this.appearance,
    required this.system,
    required this.light,
    required this.dark,
    required this.language,
    required this.notifications,
    required this.notificationsHint,
    required this.unavailable,
    required this.back,
  });

  final String title;
  final String appearance;
  final String system;
  final String light;
  final String dark;
  final String language;
  final String notifications;
  final String notificationsHint;
  final String unavailable;

  /// The words the app bar's back control announces.
  final String back;

  static const SettingsStrings ar = SettingsStrings(
    title: 'الإعدادات',
    appearance: 'المظهر',
    system: 'النظام',
    light: 'فاتح',
    dark: 'داكن',
    language: 'اللغة',
    notifications: 'الإشعارات',
    notificationsHint: 'تحديثات التطبيق والإعلانات',
    unavailable: 'الإعدادات مش متاحة دلوقتي.',
    back: 'رجوع',
  );

  /// The words for the app's own language. The owner picks Arabic or English
  /// per app; the screen follows that choice instead of always answering in
  /// Arabic while the setting says English.
  static SettingsStrings get forAppLanguage =>
      AppMoney.language.isArabic ? ar : en;

  static const SettingsStrings en = SettingsStrings(
    title: 'Settings',
    appearance: 'Appearance',
    system: 'System',
    light: 'Light',
    dark: 'Dark',
    language: 'Language',
    notifications: 'Notifications',
    notificationsHint: 'App updates and announcements',
    unavailable: 'Settings are unavailable right now.',
    back: 'Back',
  );
}
