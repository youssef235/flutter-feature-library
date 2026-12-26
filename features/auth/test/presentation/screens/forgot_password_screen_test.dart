import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// The customer's reset, end to end against the fake backend: the address
/// first, then the code the owner hands out, then a password that really
/// signs in and an old one that really stops working.
void main() {
  Widget host(AuthRepository repository) => MaterialApp(
    theme: AppTheme.light(),
    home: ForgotPasswordScreen(repository: repository),
  );

  testWidgets('asks for the address, then the code, then reports the change', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeAuthRepository(latency: Duration.zero);
    await tester.pumpWidget(host(repository));

    // Step 1 is the address alone: no code field before the server was asked.
    expect(find.byKey(const Key('auth.forgot.code')), findsNothing);
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      'user@banna.app',
    );
    await tester.tap(find.text('ابعت الكود ←'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth.forgot.code')), findsOneWidget);
    // The customer is told the request landed, right above the code field.
    expect(find.text('وصل طلبك إلى المتجر، وسيصلك رمز منهم.'), findsOneWidget);

    // A wrong code is refused with the line the customer can act on.
    await tester.enterText(
      find.byKey(const Key('auth.forgot.code')),
      '000000',
    );
    await tester.enterText(
      find.byKey(const Key('auth.forgot.password')),
      'newpassword1',
    );
    await tester.tap(find.text('غيّر كلمة المرور ←'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الكود غلط'), findsOneWidget);
    expect(find.text('تم تغيير كلمة المرور'), findsNothing);

    // The code the owner reads out is accepted, and typed on an Arabic
    // keyboard it still reaches the server as ASCII.
    await tester.enterText(
      find.byKey(const Key('auth.forgot.code')),
      normalizeDigits(FakeAuthRepository.resetCode)
          .replaceAll('1', '١')
          .replaceAll('2', '٢')
          .replaceAll('3', '٣')
          .replaceAll('4', '٤')
          .replaceAll('5', '٥')
          .replaceAll('6', '٦')
          .replaceAll('7', '٧')
          .replaceAll('8', '٨')
          .replaceAll('9', '٩')
          .replaceAll('0', '٠'),
    );
    await tester.tap(find.text('غيّر كلمة المرور ←'));
    await tester.pumpAndSettle();
    expect(find.text('تم تغيير كلمة المرور'), findsOneWidget);
  });

  test('the new password signs in and the old one stops working', () async {
    final repository = FakeAuthRepository(latency: Duration.zero);
    await repository.requestPasswordReset(email: 'user@banna.app');
    await repository.confirmPasswordReset(
      email: 'user@banna.app',
      code: FakeAuthRepository.resetCode,
      newPassword: 'newpassword1',
    );
    final session = await repository.signIn(
      identifier: 'user@banna.app',
      password: 'newpassword1',
    );
    expect(session.email, 'user@banna.app');
    await expectLater(
      repository.signIn(identifier: 'user@banna.app', password: 'password123'),
      throwsA(isA<AuthException>()),
    );
  });

  test('an unknown address gets no code, exactly like the server', () async {
    final repository = FakeAuthRepository(latency: Duration.zero);
    await repository.requestPasswordReset(email: 'nobody@banna.app');
    await expectLater(
      repository.confirmPasswordReset(
        email: 'nobody@banna.app',
        code: FakeAuthRepository.resetCode,
        newPassword: 'newpassword1',
      ),
      throwsA(isA<AuthException>()),
    );
  });
}
