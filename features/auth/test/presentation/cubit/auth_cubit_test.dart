import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/cubit/auth_cubit.dart';
import 'package:feature_auth/src/presentation/cubit/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthCubit', () {
    late EventBus bus;
    late AuthCubit cubit;

    setUp(() {
      bus = EventBus();
      cubit = AuthCubit(
        repository: FakeAuthRepository(latency: Duration.zero),
        eventBus: bus,
      );
    });

    tearDown(() async {
      await cubit.close();
      await bus.dispose();
    });

    test('signIn emits submitting then signed-in, and UserSignedIn on the bus',
        () async {
      final states = <Type>[];
      final sub = cubit.stream.listen((s) => states.add(s.runtimeType));
      AuthSession? session;
      final busSub = bus.on<UserSignedIn>().listen((e) => session = e.session);

      await cubit.signIn('demo@app.dev', 'password123');
      await Future<void>.delayed(Duration.zero);

      expect(states, [AuthSubmitting, AuthSignedIn]);
      expect((cubit.state as AuthSignedIn).session.email, 'demo@app.dev');
      expect(session?.email, 'demo@app.dev');
      await sub.cancel();
      await busSub.cancel();
    });

    test('failed signIn returns to signed-out with the error and AuthFailed',
        () async {
      String? failure;
      final busSub = bus.on<AuthFailed>().listen((e) => failure = e.message);

      await cubit.signIn('demo@app.dev', 'bad-password');
      await Future<void>.delayed(Duration.zero);

      final state = cubit.state as AuthSignedOut;
      expect(state.errorMessage, 'Wrong email or password.');
      expect(failure, 'Wrong email or password.');
      await busSub.cancel();
    });

    test('signOut clears the session and emits UserSignedOut', () async {
      await cubit.signIn('demo@app.dev', 'password123');
      var signedOut = false;
      final busSub = bus.on<UserSignedOut>().listen((_) => signedOut = true);

      await cubit.signOut();
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state, isA<AuthSignedOut>());
      expect(signedOut, isTrue);
      await busSub.cancel();
    });
  });
}
