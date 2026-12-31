/// Every server code has a sentence in both languages.
///
/// An English app used to read whatever the server wrote, and the Arabic
/// generic line when it wrote nothing. The code decides the sentence now, and
/// this test is what keeps a new code from arriving with one language only
/// (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

bool _hasArabic(String s) => RegExp(r'[\u0600-\u06FF]').hasMatch(s);

void main() {
  tearDown(AppMoney.reset);

  test('the two maps carry exactly the same codes', () {
    final ar = serverErrorMessages.keys.toSet();
    final en = serverErrorMessagesEn.keys.toSet();
    expect(en.difference(ar), isEmpty, reason: 'English-only codes');
    expect(ar.difference(en), isEmpty, reason: 'codes with no English line');
  });

  test('no English line carries Arabic, and none is empty', () {
    for (final entry in serverErrorMessagesEn.entries) {
      expect(entry.value.trim(), isNotEmpty, reason: entry.key);
      expect(_hasArabic(entry.value), isFalse, reason: entry.key);
    }
  });

  test('an English app reads the code sentence, not the raw reply', () {
    AppMoney.apply(languageCode: 'en');
    expect(
      errorMessage('SLOT_TAKEN', 'Slot already taken'),
      serverErrorMessagesEn['SLOT_TAKEN'],
    );
    expect(errorMessage('SLOT_TAKEN', null), 'This time slot is already booked.');
  });

  test('an English app is never answered in Arabic', () {
    AppMoney.apply(languageCode: 'en');
    expect(_hasArabic(errorMessage('SOMETHING_NEW', 'الميعاد مش متاح')), isFalse);
    expect(errorMessage('SOMETHING_NEW', ''), genericServerMessageEn);
  });

  test('an English app gets its validation sentence from the fields', () {
    AppMoney.apply(languageCode: 'en');
    final line = errorMessage('VALIDATION_ERROR', null, violations: [
      {'field': 'displayName', 'kind': 'REQUIRED'},
      {'field': 'email', 'kind': 'INVALID'},
    ]);
    expect(line, contains('Full name is required.'));
    expect(line, contains('Email is not valid.'));
    expect(_hasArabic(line), isFalse);
  });

  test('an Arabic app still reads the Arabic sentence', () {
    AppMoney.reset();
    expect(
      errorMessage('SLOT_TAKEN', 'Slot already taken'),
      serverErrorMessages['SLOT_TAKEN'],
    );
  });
}
