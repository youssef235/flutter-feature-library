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
        contains('الباسورد'),
      );
    });

    test('a refused Google sign-in says what to do, not that the server broke', () {
      final line = arabicErrorMessage(
        'INVALID_GOOGLE_TOKEN',
        'This email is already linked to a different Google account.',
      );
      expect(line, isNot(genericServerMessage));
      expect(line, contains('Google'));
      expect(line, contains('الباسورد'));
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
}
