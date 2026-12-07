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
  zero: 'مفيش تطبيقات',
  one: 'تطبيق واحد',
  dual: 'تطبيقان',
  few: 'تطبيقات',
  many: 'تطبيقًا',
);

const dashFeatures = DashPlural(
  zero: 'مفيش فيتشرز',
  one: 'فيتشر واحد',
  dual: 'فيتشران',
  few: 'فيتشرز',
  many: 'فيتشرًا',
);

const dashScreens = DashPlural(
  zero: 'مفيش شاشات',
  one: 'شاشة واحدة',
  dual: 'شاشتان',
  few: 'شاشات',
  many: 'شاشة',
);

const dashBuilds = DashPlural(
  zero: 'مفيش بيلدز',
  one: 'بيلد واحد',
  dual: 'بيلدان',
  few: 'بيلدات',
  many: 'بيلدًا',
);

/// «مفيش تطبيقات» / «تطبيق واحد» / «تطبيقان» / «٥ تطبيقات» / «١٢ تطبيقًا».
String dashCount(int n, DashPlural noun) {
  if (n <= 0) return noun.zero;
  if (n == 1) return noun.one;
  if (n == 2) return noun.dual;
  final d = dashDigits('$n');
  if (n <= 10) return '$d ${noun.few}';
  return '$d ${noun.many}';
}
