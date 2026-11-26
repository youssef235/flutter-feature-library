import 'package:app_core/app_core.dart';
import 'package:feature_auth/src/auth_controller.dart';
import 'package:feature_auth/src/auth_repository.dart';
import 'package:feature_auth/src/ui/login_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late AuthController controller;

  setUp(() {
    bus = EventBus();
    controller = AuthController(
      repository:
          FakeAuthRepository(latency: const Duration(milliseconds: 1)),
      eventBus: bus,
    );
  });

  tearDown(() async {
    controller.dispose();
    await bus.dispose();
  });

  Widget harness() => MaterialApp(
        theme: AppTheme.light(),
        home: LoginScreen(controller: controller),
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
    await tester.enterText(
        find.byKey(const Key('auth.email')), 'demo@app.dev');
    await tester.enterText(
        find.byKey(const Key('auth.password')), 'bad-password');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth.error')), findsOneWidget);
    expect(find.text('Wrong email or password.'), findsOneWidget);
  });

  testWidgets('reaches signedIn state on a successful login', (tester) async {
    // Event emission on the bus is covered by the controller tests; here we
    // assert the UI-driven happy path lands in a signed-in state.
    await tester.pumpWidget(harness());
    await tester.enterText(
        find.byKey(const Key('auth.email')), 'demo@app.dev');
    await tester.enterText(
        find.byKey(const Key('auth.password')), 'password123');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await tester.pumpAndSettle();

    expect(controller.status, AuthStatus.signedIn);
    expect(controller.session?.email, 'demo@app.dev');
  });
}
