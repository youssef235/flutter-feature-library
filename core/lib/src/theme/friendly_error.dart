import '../format/app_money.dart';

/// Turns a failure message into text a customer can read, in the app's own
/// language.
///
/// The backend answers in Arabic, so an Arabic app keeps an Arabic sentence
/// exactly as it came. An English app never draws one: a message it cannot
/// word itself falls back to a sentence in its own language, because a
/// merchant selling an English app to the Gulf cannot have Arabic errors on
/// the screen.
String friendlyError(String? raw) {
  final s = AppMoney.language.isArabic ? _arabic : _english;
  final m = (raw ?? '').trim();
  if (m.isEmpty) return s.generic;
  if (_arabicLetters.hasMatch(m)) {
    // The server's own words, shown only to a reader of Arabic.
    return AppMoney.language.isArabic ? m : s.generic;
  }
  final l = m.toLowerCase();
  if (l.contains('token type cannot use this route') ||
      l.contains('not allowed') ||
      l.contains('forbidden')) {
    return s.forbidden;
  }
  if (l.contains('not found')) return s.notFound;
  if (l.contains('timeout') || l.contains('timed out')) return s.timeout;
  return s.generic;
}

final _arabicLetters = RegExp(r'[\u0600-\u06FF]');

/// One language's four sentences.
final class _Words {
  const _Words({
    required this.forbidden,
    required this.notFound,
    required this.timeout,
    required this.generic,
  });

  final String forbidden;
  final String notFound;
  final String timeout;
  final String generic;
}

const _arabic = _Words(
  forbidden: 'الخدمة دي مش متاحة لحسابك دلوقتي.',
  notFound: 'مش لاقيين اللي بتدوّر عليه.',
  timeout: 'الاتصال أخد وقت طويل. جرّب مرة أخرى.',
  generic: 'حصل خطأ غير متوقع. جرّب مرة أخرى.',
);

const _english = _Words(
  forbidden: 'This service is not available to your account right now.',
  notFound: "We can't find what you're looking for.",
  timeout: 'The connection took too long. Try again.',
  generic: 'Something went wrong. Try again.',
);
