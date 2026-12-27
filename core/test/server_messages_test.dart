import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('arabicErrorMessage', () {
    test('a known code gets its own Arabic sentence', () {
      expect(
        arabicErrorMessage('SERVICE_NOT_FOUND', 'This service does not exist'),
        serverErrorMessages['SERVICE_NOT_FOUND'],
      );
    });

    test('a wrong password reads as a wrong password, not a server fault', () {
      expect(
        arabicErrorMessage('INVALID_CREDENTIALS', 'Incorrect email or password.'),
        isNot(genericServerMessage),
      );
      expect(
        arabicErrorMessage('INVALID_CREDENTIALS', null),
        contains('كلمة المرور'),
      );
    });

    test('a refused Google sign-in says what to do, not that the server broke', () {
      final line = arabicErrorMessage(
        'INVALID_GOOGLE_TOKEN',
        'This email is already linked to a different Google account.',
      );
      expect(line, isNot(genericServerMessage));
      expect(line, contains('Google'));
      expect(line, contains('كلمة المرور'));
    });

    test('an unknown code gets the generic Arabic line', () {
      expect(
        arabicErrorMessage('SOMETHING_NEW', 'Internal server error'),
        genericServerMessage,
      );
      expect(
        arabicErrorMessage(null, 'Internal server error'),
        genericServerMessage,
      );
    });

    test('an Arabic server message is kept as written', () {
      expect(arabicErrorMessage('ANY', 'الميعاد مش متاح'), 'الميعاد مش متاح');
    });

    test('no message and no code still yields Arabic', () {
      expect(arabicErrorMessage(null, null), genericServerMessage);
      expect(arabicErrorMessage(null, ''), genericServerMessage);
    });

    test('every mapped sentence is Arabic', () {
      final arabic = RegExp(r'[\u0600-\u06FF]');
      for (final entry in serverErrorMessages.entries) {
        expect(
          arabic.hasMatch(entry.value),
          isTrue,
          reason: '${entry.key} must have an Arabic sentence',
        );
      }
    });
  });

  group('a rejected body names the field that failed', () {
    setUp(() => AppMoney.apply(languageCode: 'ar'));

    test('a missing name is «الاسم الكامل مطلوب»', () {
      expect(
        arabicErrorMessage('VALIDATION_ERROR', 'displayName: Display name is required.',
            violations: [
              {'field': 'displayName', 'kind': 'REQUIRED'},
            ]),
        'الاسم الكامل مطلوب.',
      );
    });

    test('a wrong email is «البريد الإلكتروني غير صحيح»', () {
      expect(
        arabicErrorMessage('VALIDATION_ERROR', 'email: Email is invalid.',
            violations: [
              {'field': 'email', 'kind': 'INVALID'},
            ]),
        'البريد الإلكتروني غير صحيح.',
      );
    });

    test('two failing fields are two sentences', () {
      expect(
        arabicErrorMessage('VALIDATION_ERROR', 'x', violations: [
          {'field': 'displayName', 'kind': 'REQUIRED'},
          {'field': 'password', 'kind': 'INVALID'},
        ]),
        'الاسم الكامل مطلوب. كلمة المرور غير صحيحة.',
      );
    });

    test('a body with no field the app knows falls back to the code line', () {
      expect(
        arabicErrorMessage('VALIDATION_ERROR', 'x', violations: const []),
        'البيانات غير صحيحة. راجع الحقول المطلوبة.',
      );
    });

    test('a field the app has no label for keeps the server name', () {
      expect(
        arabicErrorMessage('VALIDATION_ERROR', 'x', violations: [
          {'field': 'courierRating', 'kind': 'INVALID'},
        ]),
        'courierRating غير صحيح.',
      );
    });
  });
}
