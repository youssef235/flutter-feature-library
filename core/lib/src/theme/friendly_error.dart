/// Turns a failure message into text a customer can read. Arabic messages
/// pass through unchanged. A message with no Arabic letters (a raw English
/// server text) is replaced, so people never see backend wording.
String friendlyError(String? raw) {
  final m = (raw ?? '').trim();
  if (m.isEmpty) return _generic;
  if (RegExp(r'[\u0600-\u06FF]').hasMatch(m)) return m;
  final l = m.toLowerCase();
  if (l.contains('token type cannot use this route') ||
      l.contains('not allowed') ||
      l.contains('forbidden')) {
    return 'الخدمة دي مش متاحة لحسابك دلوقتي.';
  }
  if (l.contains('not found')) return 'مش لاقيين اللي بتدوّر عليه.';
  if (l.contains('timeout') || l.contains('timed out')) {
    return 'الاتصال أخد وقت طويل. جرّب مرة تانية.';
  }
  return _generic;
}

const _generic = 'حصل خطأ غير متوقع. جرّب مرة تانية.';
