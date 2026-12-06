import 'package:material_ui/material_ui.dart';

import '../presets/presets.dart';

IconData templateIcon(String id) => Presets.templateIconFor(id);

/// The wizard's steps, in order: the one place that says how many steps a
/// build takes. The wizard draws them and the home page counts them.
const List<String> wizardSteps = [
  'القالب',
  'المكوّنات',
  'الألوان',
  'الاسم',
  'المراجعة',
];

/// A number as it is shown to people: Latin digits (29, 24), never Arabic-Indic
/// (٢٩), so counts read the same in every screen and in the address bar.
String latinDigits(Object n) => n.toString();

/// Kept as an alias for the callers that still spell it this way.
String arabicDigits(Object n) => latinDigits(n);

/// How many screens a template has, with the noun agreeing with the number:
/// 1 شاشة واحدة، 2 شاشتين، 3-10 شاشات، 11+ شاشة.
String screensLabel(int n) {
  if (n == 1) return 'شاشة واحدة';
  if (n == 2) return 'شاشتين';
  if (n >= 3 && n <= 10) return '${latinDigits(n)} شاشات';
  return '${latinDigits(n)} شاشة';
}

/// How many apps, with the noun agreeing with the number: 1 تطبيق واحد،
/// 2 تطبيقين، 3-10 تطبيقات، 11+ تطبيق.
String appsLabel(int n) {
  if (n == 1) return 'تطبيق واحد';
  if (n == 2) return 'تطبيقين';
  if (n >= 3 && n <= 10) return 'تطبيقات';
  return 'تطبيق';
}

String timeLabel(int ms) {
  final diff = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(ms),
  );
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${arabicDigits(diff.inMinutes)} دقيقة';
  if (diff.inHours < 24) return 'منذ ${arabicDigits(diff.inHours)} ساعة';
  return 'منذ ${arabicDigits(diff.inDays)} يوم';
}

/// One-line message at the bottom of the screen, right to left.
void showToast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(msg),
      ),
    ),
  );
}
