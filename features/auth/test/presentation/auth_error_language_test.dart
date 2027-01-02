import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// A refused reset answers in the app's own language: English for an English
/// app, and the same Arabic letters as before for an Arabic one.
void main() {
  late FakeAuthRepository repository;

  setUp(() => repository = FakeAuthRepository());

  Future<String> refusedReset() async {
    try {
      await repository.confirmPasswordReset(
        email: 'nobody@example.test',
        code: '1234',
        newPassword: '12345678',
      );
    } on AuthException catch (e) {
      return authFailureText(e);
    }
    return 'no failure';
  }

  test('an English app reads an English sentence', () async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    expect(await refusedReset(), 'No reset was asked for this email.');
  });

  test('an Arabic app reads the same Arabic words as before', () async {
    AppMoney.apply(languageCode: 'ar');
    addTearDown(AppMoney.reset);
    expect(await refusedReset(), 'لا يوجد طلب لاستعادة هذا البريد.');
  });
}
