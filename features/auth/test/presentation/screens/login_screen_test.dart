import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/screens/login_screen.dart';
import 'package:feature_auth/src/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the identifier field holds, without the direction mark that keeps the
/// digits in order.
String identifier(WidgetTester tester) => tester
    .widget<TextFormField>(find.byKey(const Key('auth.identifier')))
    .controller!
    .text
    .replaceAll('\u200E', '');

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

  Widget harness() => BlocProvider.value(
    value: cubit,
    child: MaterialApp(theme: AppTheme.light(), home: const LoginScreen()),
  );

  testWidgets('shows validation errors for empty fields', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pump();

    expect(find.text('الإيميل مطلوب'), findsOneWidget);
    expect(find.text('كلمة المرور مطلوبة'), findsOneWidget);
  });

  testWidgets('shows the backend error on wrong credentials', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness());
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      'user@banna.app',
    );
    await tester.enterText(
      find.byKey(const Key('auth.password')),
      'bad-password',
    );
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth.error')), findsOneWidget);
    expect(find.text('Wrong credentials.'), findsOneWidget);
  });

  testWidgets('reaches signed-in state on a successful login', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness());
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      'user@banna.app',
    );
    await tester.enterText(
      find.byKey(const Key('auth.password')),
      'password123',
    );
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(cubit.state, isA<AuthSignedIn>());
    expect((cubit.state as AuthSignedIn).session.email, 'user@banna.app');
  });

  testWidgets('the header carries the app name from the config', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const LoginScreen(config: AuthConfig(appName: 'متجري')),
        ),
      ),
    );
    expect(find.text('متجري'), findsOneWidget);
    // One way to the register screen, in the header.
    expect(find.textContaining('أنشئ حسابًا'), findsOneWidget);
    expect(find.textContaining('بَنّاء'), findsNothing);
    expect(find.textContaining('منصة توليد'), findsNothing);
    expect(find.textContaining('وبناءاتك'), findsNothing);
  });

  testWidgets('without an app name the header shows no name at all', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(harness());
    // No brand means no name: the platform's name is never a fallback.
    expect(find.textContaining('بَنّاء'), findsNothing);
    expect(find.textContaining('منصة توليد'), findsNothing);
  });

  testWidgets('register screen of a generated app has no platform wording', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RegisterScreen(config: AuthConfig(appName: 'متجري')),
        ),
      ),
    );
    expect(find.textContaining('بَنّاء'), findsNothing);
    expect(find.textContaining('منصة توليد'), findsNothing);
    expect(find.textContaining('بطاقة ائتمان'), findsNothing);
    expect(find.textContaining('أول تطبيق'), findsNothing);
    expect(find.textContaining('وبدء البناء'), findsNothing);
    expect(find.text('إنشاء الحساب ←'), findsOneWidget);
    expect(
      find.textContaining('دقيقة واحدة وتبدأ تستخدم متجري'),
      findsOneWidget,
    );
  });

  testWidgets('the phone tab and the email tab keep their own field', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const RegisterScreen(config: AuthConfig(appName: 'متجري')),
        ),
      ),
    );

    // Phone tab: type a number.
    await tester.tap(find.text('بالموبايل'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('auth.identifier')),
      '01012345678',
    );
    await tester.pump();
    // One field on screen, and the number lives in it. Read the controller,
    // not the text: the hint is a widget of its own and also mentions 010.
    expect(find.byKey(const Key('auth.identifier')), findsOneWidget);
    expect(identifier(tester), '010 1234 5678');

    // Email tab: the number must not follow, and an empty email is an error.
    await tester.tap(find.text('بالإيميل'));
    await tester.pump();
    expect(
      identifier(tester),
      isEmpty,
      reason: 'the phone number never lands in the email field',
    );
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pump();
    expect(find.text('الإيميل مطلوب'), findsOneWidget);

    // And the number is still there when the phone tab comes back.
    await tester.tap(find.text('بالموبايل'));
    await tester.pump();
    expect(identifier(tester), '010 1234 5678');
  });
}
