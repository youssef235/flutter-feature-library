import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/screens/login_screen.dart';
import 'package:feature_auth/src/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late EventBus bus;
  late AuthCubit cubit;

  setUp(() {
    bus = EventBus();
    cubit = AuthCubit(
      repository: FakeAuthRepository(latency: const Duration(milliseconds: 1)),
      eventBus: bus,
    );
  });

  tearDown(() async {
    await cubit.close();
    await bus.dispose();
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(theme: AppTheme.light(), home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the sign-in screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; these screens used to answer
    // in Arabic whatever that choice said.
    await pump(tester, const LoginScreen());

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('By email'), findsOneWidget);
    expect(find.text('By phone'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Sign in →'), findsOneWidget);
    for (final arabic in [
      'أهلًا بعودتك',
      'بالإيميل',
      'بالموبايل',
      'تذكّرني',
      'نسيت كلمة المرور؟',
      'تسجيل الدخول ←',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the sign-up screen speaks the app language', (tester) async {
    await pump(tester, const RegisterScreen());

    expect(find.text('Create your account free'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(
      find.text('Create the account and start building →'),
      findsOneWidget,
    );
    for (final arabic in ['أنشئ حسابك مجانًا', 'الاسم']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the password screen speaks the app language', (tester) async {
    await pump(tester, ForgotPasswordScreen(repository: FakeAuthRepository()));

    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Send the code →'), findsOneWidget);
    for (final arabic in ['نسيت كلمة المرور؟', 'ابعت الكود ←']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  test('the field words and the repository lines follow the app language', () {
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    final en = AuthStrings.forAppLanguage;
    expect(en.atLeast8, 'At least 8 letters');
    expect(en.countries('184'), '184 countries');
    expect(en.codeBody('a@b.c'), startsWith('If a@b.c is registered'));
    expect(en.loginSubtitle('Sharq'), 'Sign in to your account on Sharq');

    AppMoney.apply(languageCode: 'ar');
    final ar = AuthStrings.forAppLanguage;
    expect(ar.atLeast8, '٨ حروف على الأقل');
    expect(ar.countries('١٨٤'), '١٨٤ دولة');
    expect(ar.loginSubtitle(null), 'سجّل الدخول لمتابعة تطبيقاتك وبناءاتك');
  });
}
