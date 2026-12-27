import 'shell.dart' show dashDigits;

/// A counted noun in Arabic. Arabic has a dual, so «٢ تطبيقات» is wrong: the
/// number picks the word. Every counter in the dashboard goes through
/// [dashCount] instead of gluing a digit to a plural.
class DashPlural {
  const DashPlural({
    required this.zero,
    required this.one,
    required this.dual,
    required this.few,
    required this.many,
  });

  /// ٠: the sentence, not a count («مفيش تطبيقات»).
  final String zero;

  /// ١: the singular with its own word («تطبيق واحد»).
  final String one;

  /// ٢: the dual, no digit at all («تطبيقان»).
  final String dual;

  /// ٣–١٠: digit plus plural («٥ تطبيقات»).
  final String few;

  /// ١١+: digit plus the accusative singular («١٢ تطبيقًا»).
  final String many;
}

const dashApps = DashPlural(
  zero: 'لا توجد تطبيقات',
  one: 'تطبيق واحد',
  dual: 'تطبيقان',
  few: 'تطبيقات',
  many: 'تطبيقًا',
);

const dashFeatures = DashPlural(
  zero: 'لا توجد مميزات',
  one: 'ميزة واحدة',
  dual: 'ميزتان',
  few: 'مميزات',
  many: 'ميزة',
);

const dashScreens = DashPlural(
  zero: 'لا توجد شاشات',
  one: 'شاشة واحدة',
  dual: 'شاشتان',
  few: 'شاشات',
  many: 'شاشة',
);

const dashBuilds = DashPlural(
  zero: 'لا توجد بيلدات',
  one: 'بيلد واحد',
  dual: 'بيلدان',
  few: 'بيلدات',
  many: 'بيلد',
);

/// The one rule, in one place: the number picks the word. [digits] lets the
/// older screens keep Latin digits while the dashboard draws Arabic-Indic.
String countPhrase(
  int n, {
  required String zero,
  required String one,
  required String two,
  required String few,
  required String many,
  String Function(int n)? digits,
}) {
  if (n <= 0) return zero;
  if (n == 1) return one;
  if (n == 2) return two;
  final d = (digits ?? (v) => dashDigits('$v'))(n);
  if (n <= 10) return '$d $few';
  return '$d $many';
}

/// «مفيش تطبيقات» / «تطبيق واحد» / «تطبيقان» / «٥ تطبيقات» / «١٢ تطبيقًا».
String dashCount(int n, DashPlural noun) => countPhrase(
  n,
  zero: noun.zero,
  one: noun.one,
  two: noun.dual,
  few: noun.few,
  many: noun.many,
);
