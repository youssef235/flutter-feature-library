import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/screens/login_screen.dart';
import 'package:feature_auth/src/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
