/// The client's own error lines follow the app's language.
///
/// They were Arabic constants: an English app answered a dead connection, an
/// ended session or an unreadable reply in Arabic (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

bool _hasArabic(String s) => RegExp(r'[\u0600-\u06FF]').hasMatch(s);

void main() {
  tearDown(AppMoney.reset);

  test('an English app gets English lines', () {
    AppMoney.apply(languageCode: 'en');
    expect(_hasArabic(sessionExpiredMessage), isFalse);
    expect(sessionExpiredMessage, contains('session'));
  });

  test('an Arabic app keeps the Arabic lines', () {
    AppMoney.reset();
    expect(_hasArabic(sessionExpiredMessage), isTrue);
  });
}
