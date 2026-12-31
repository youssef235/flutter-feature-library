/// The dashboard's failure lines follow its own language.
///
/// The dashboard has an English switch, and every one of these lines was
/// Arabic only: an owner reading it in English met Arabic exactly when
/// something went wrong (31 Dec 2026).
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:flutter_test/flutter_test.dart';

bool _hasArabic(String s) => RegExp(r'[\u0600-\u06FF]').hasMatch(s);

void main() {
  tearDown(AppMoney.reset);

  test('a known code reads English in an English dashboard', () {
    AppMoney.apply(languageCode: 'en');
    final line = friendlyApiMessage(
      const ApiException('x', statusCode: 400, code: 'APP_NAME_REQUIRED'),
    );
    expect(line, 'Write the app name.');
    expect(_hasArabic(line), isFalse);
  });

  test('a status with no code reads English too', () {
    AppMoney.apply(languageCode: 'en');
    expect(
      friendlyApiMessage(const ApiException('x', statusCode: 401)),
      'Your session ended. Sign in again.',
    );
    expect(
      _hasArabic(friendlyApiMessage(const ApiException('x', statusCode: 500))),
      isFalse,
    );
  });

  test('an unexpected error is never Arabic in an English dashboard', () {
    AppMoney.apply(languageCode: 'en');
    expect(_hasArabic(friendlyApiMessage(StateError('boom'))), isFalse);
    expect(
      _hasArabic(
        friendlyApiMessage(const ApiException('حدث خطأ', statusCode: null)),
      ),
      isFalse,
    );
  });

  test('an English reply the app does not map is shown as it came', () {
    AppMoney.apply(languageCode: 'en');
    expect(
      friendlyApiMessage(
        const ApiException('Name is too long', statusCode: 422, code: 'X'),
      ),
      'Name is too long',
    );
  });

  test('an Arabic reply is never shown to an English dashboard', () {
    AppMoney.apply(languageCode: 'en');
    final line = friendlyApiMessage(
      const ApiException('الاسم طويل', statusCode: 422, code: 'SOMETHING_NEW'),
    );
    expect(_hasArabic(line), isFalse);
    expect(line, contains('SOMETHING_NEW'));
  });

  test('an Arabic dashboard reads exactly what it read before', () {
    AppMoney.reset();
    expect(
      friendlyApiMessage(
        const ApiException('x', statusCode: 400, code: 'APP_NAME_REQUIRED'),
      ),
      'اكتب اسم التطبيق.',
    );
    expect(
      friendlyApiMessage(const ApiException('x', statusCode: 401)),
      'انتهت جلستك. سجّل دخولك من جديد.',
    );
    expect(_hasArabic(friendlyApiMessage(StateError('boom'))), isTrue);
  });
}
