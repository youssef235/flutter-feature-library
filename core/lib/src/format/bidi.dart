import 'app_money.dart';

/// Direction marks that keep a run of one script from dragging its
/// neighbours across itself.
///
/// An English line that carries an Arabic name reads out of order without
/// them: the name's letters pull the words and digits around it. The marks
/// are invisible, so the reader sees only the corrected order.
abstract final class Bidi {
  /// First-strong isolate: the run takes its own direction, the text around
  /// it keeps the paragraph's.
  static const String _firstStrong = '\u2068';
  static const String _popDirectionalIsolate = '\u2069';

  /// [value] on its own, isolated from the line around it.
  static String isolate(String value) =>
      value.isEmpty ? value : '$_firstStrong$value$_popDirectionalIsolate';

  /// Every Arabic run in [text] isolated, for a sentence whose own language is
  /// not Arabic: what is left in Arabic there is the shop owner's words.
  static String isolateArabicRuns(String text) {
    if (text.isEmpty) return text;
    return text.replaceAllMapped(_arabicRun, (m) => isolate(m[0]!));
  }

  /// [value] isolated only when its script is not the app's: an Arabic name
  /// inside an English line, or a Latin one inside an Arabic line.
  static String isolateIfForeign(String value) {
    if (value.isEmpty) return value;
    final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(value);
    final hasLatin = RegExp(r'[A-Za-z]').hasMatch(value);
    final foreign = AppMoney.language.isArabic
        ? hasLatin && !hasArabic
        : hasArabic;
    return foreign ? isolate(value) : value;
  }

  static final _arabicRun = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F]+(?:[ \u060C\u061B][\u0600-\u06FF\u0750-\u077F]+)*',
  );
}
