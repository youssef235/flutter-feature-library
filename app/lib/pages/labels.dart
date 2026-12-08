import 'package:material_ui/material_ui.dart';

import '../presets/presets.dart';
import '../ui/dash/count.dart';

IconData templateIcon(String id) => Presets.templateIconFor(id);

/// The wizard's steps, in order: the one place that says how many steps a
/// build takes. The wizard draws them and the home page counts them.
const List<String> wizardSteps = [
  'القالب',
  'الفيتشرز',
  'الهوية والاسم',
  'المراجعة',
];

/// A number as it is shown to people: Latin digits (29, 24), never Arabic-Indic
/// (٢٩), so counts read the same in every screen and in the address bar.
String latinDigits(Object n) => n.toString();

/// Kept as an alias for the callers that still spell it this way.
String arabicDigits(Object n) => latinDigits(n);

/// Counts read with Arabic-Indic digits (٢٩) on every screen, the same digits
/// the dashboard draws. Latin digits stay for version strings and addresses,
/// which are technical ids, not counters.
String arabicIndicDigits(Object n) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// A count with its noun in the form Arabic uses for that number: none,
/// one, two, a few (3-10) and many (11 and up). One helper for every counter,
/// so a number reads the same on the phone and on the desktop.
///
/// The caller passes the whole phrase for each form, because the noun and
/// any adjective after it agree with the number together:
/// `ArabicCount.of(n, one: 'شاشة واحدة', two: 'شاشتان', few: 'شاشات',
/// many: 'شاشة')` gives «٠ شاشة»، «شاشة واحدة»، «شاشتان»، «٣ شاشات»، «١٥ شاشة».
class ArabicCount {
  const ArabicCount._();

  /// The noun for a tile that draws the number in its own large line. It
  /// never carries the number itself: «2 تطبيقان» says two twice, so a tile
  /// shows «2» and «تطبيق», and only 3-10 take the plural.
  static String noun(
    int n, {
    required String singular,
    required String plural,
  }) {
    if (n >= 3 && n <= 10) return plural;
    return singular;
  }

  /// Delegates to the one implementation in `ui/dash/count.dart`, so the
  /// older screens and the dashboard can never disagree on a count.
  static String of(
    int n, {
    required String one,
    required String two,
    required String few,
    required String many,
  }) => countPhrase(
    n,
    zero: '${arabicIndicDigits(n)} $many',
    one: one,
    two: two,
    few: few,
    many: many,
    digits: (v) => arabicIndicDigits(v),
  );
}

/// How many screens: 0 شاشة، شاشة واحدة، شاشتان، 3 شاشات، 15 شاشة.
String screensLabel(int n) => ArabicCount.of(
  n,
  one: 'شاشة واحدة',
  two: 'شاشتان',
  few: 'شاشات',
  many: 'شاشة',
);

/// How many apps: 0 تطبيق، تطبيق واحد، تطبيقان، 3 تطبيقات، 15 تطبيق.
String appsLabel(int n) => ArabicCount.of(
  n,
  one: 'تطبيق واحد',
  two: 'تطبيقان',
  few: 'تطبيقات',
  many: 'تطبيق',
);

/// How many components: 0 مكوّن، مكوّن واحد، مكوّنان، 3 مكوّنات، 15 مكوّن.
String componentsLabel(int n) => ArabicCount.of(
  n,
  one: 'مكوّن واحد',
  two: 'مكوّنان',
  few: 'مكوّنات',
  many: 'مكوّن',
);

/// The dashboard's tile nouns: the count is drawn on its own line, so these
/// carry the noun (and adjective) that agrees with it, without the digits.
String appsNoun(int n) =>
    ArabicCount.noun(n, singular: 'تطبيق', plural: 'تطبيقات');

String readyAppsNoun(int n) => ArabicCount.noun(
  n,
  singular: 'تطبيق جاهز للتحميل',
  plural: 'تطبيقات جاهزة للتحميل',
);

String startedAppsNoun(int n) => ArabicCount.noun(
  n,
  singular: 'تطبيق بدأ بناؤه',
  plural: 'تطبيقات بدأ بناؤها',
);

String usedComponentsNoun(int n) => ArabicCount.noun(
  n,
  singular: 'مكوّن مستخدم',
  plural: 'مكوّنات مستخدمة',
);

/// The dashboard's ready-to-download count, with the adjective agreeing.
String readyAppsLabel(int n) => ArabicCount.of(
  n,
  one: 'تطبيق واحد جاهز للتحميل',
  two: 'تطبيقان جاهزان للتحميل',
  few: 'تطبيقات جاهزة للتحميل',
  many: 'تطبيق جاهز للتحميل',
);

/// The dashboard's "building or built" count.
String startedAppsLabel(int n) => ArabicCount.of(
  n,
  one: 'تطبيق واحد بدأ بناؤه',
  two: 'تطبيقان بدأ بناؤهما',
  few: 'تطبيقات بدأ بناؤها',
  many: 'تطبيق بدأ بناؤه',
);

/// How many components the owner's apps use.
String usedComponentsLabel(int n) => ArabicCount.of(
  n,
  one: 'مكوّن واحد مستخدم',
  two: 'مكوّنان مستخدمان',
  few: 'مكوّنات مستخدمة',
  many: 'مكوّن مستخدم',
);

String timeLabel(int ms) {
  final diff = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(ms),
  );
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) {
    return 'منذ ${ArabicCount.of(diff.inMinutes, one: 'دقيقة واحدة', two: 'دقيقتين', few: 'دقائق', many: 'دقيقة')}';
  }
  if (diff.inHours < 24) {
    return 'منذ ${ArabicCount.of(diff.inHours, one: 'ساعة واحدة', two: 'ساعتين', few: 'ساعات', many: 'ساعة')}';
  }
  return 'منذ ${ArabicCount.of(diff.inDays, one: 'يوم واحد', two: 'يومين', few: 'أيام', many: 'يوم')}';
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
