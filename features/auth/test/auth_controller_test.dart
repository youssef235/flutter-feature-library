import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/auth_controller.dart';
import 'package:feature_auth/src/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthController', () {
    late EventBus bus;
    late AuthController controller;

    setUp(() {
      bus = EventBus();
      controller = AuthController(
        repository: FakeAuthRepository(latency: Duration.zero),
        eventBus: bus,
      );
    });

    tearDown(() async {
      controller.dispose();
      await bus.dispose();
    });

    test('emits UserSignedIn with the session on success', () async {
      final events = <AuthSession>[];
      final sub = bus.on<UserSignedIn>().listen((e) => events.add(e.session));

      final ok = await controller.signIn('demo@app.dev', 'password123');
      await Future<void>.delayed(Duration.zero);

      expect(ok, isTrue);
      expect(controller.status, AuthStatus.signedIn);
      expect(events.single.email, 'demo@app.dev');
      await sub.cancel();
    });

    test('emits AuthFailed and keeps signedOut on bad credentials', () async {
      String? failure;
      final sub = bus.on<AuthFailed>().listen((e) => failure = e.message);

      final ok = await controller.signIn('demo@app.dev', 'bad-password');
      await Future<void>.delayed(Duration.zero);

      expect(ok, isFalse);
      expect(controller.status, AuthStatus.signedOut);
      expect(controller.errorMessage, isNotNull);
      expect(failure, controller.errorMessage);
      await sub.cancel();
    });

    test('signOut emits UserSignedOut and clears the session', () async {
      await controller.signIn('demo@app.dev', 'password123');
      var signedOut = false;
      final sub = bus.on<UserSignedOut>().listen((_) => signedOut = true);

      await controller.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(signedOut, isTrue);
      expect(controller.session, isNull);
      expect(controller.status, AuthStatus.signedOut);
      await sub.cancel();
    });
  });
}
