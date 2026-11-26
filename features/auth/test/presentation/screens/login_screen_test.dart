import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/cubit/auth_cubit.dart';
import 'package:feature_auth/src/presentation/cubit/auth_state.dart';
import 'package:feature_auth/src/presentation/screens/login_screen.dart';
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
    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('shows the backend error on wrong credentials', (tester) async {
    await tester.pumpWidget(harness());
    await tester.enterText(find.byKey(const Key('auth.email')), 'demo@app.dev');
    await tester.enterText(
        find.byKey(const Key('auth.password')), 'bad-password');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth.error')), findsOneWidget);
    expect(find.text('Wrong email or password.'), findsOneWidget);
  });

  testWidgets('reaches signed-in state on a successful login', (tester) async {
    await tester.pumpWidget(harness());
    await tester.enterText(find.byKey(const Key('auth.email')), 'demo@app.dev');
    await tester.enterText(
        find.byKey(const Key('auth.password')), 'password123');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(cubit.state, isA<AuthSignedIn>());
    expect((cubit.state as AuthSignedIn).session.email, 'demo@app.dev');
  });
}
