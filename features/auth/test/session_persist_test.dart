import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'a signed-in session survives a restart and sign-out clears it',
    () async {
      final store = InMemoryKeyValueStore();
      FeatureContext ctx() =>
          FeatureContext(eventBus: EventBus(), storage: store);
      final first = AuthFeature(
        repository: FakeAuthRepository(latency: Duration.zero),
      )..init(ctx());
      await first.cubit.signIn('user@banna.app', 'password123');
      expect(first.cubit.state, isA<AuthSignedIn>());

      final bus = EventBus();
      final second = AuthFeature(
        repository: FakeAuthRepository(latency: Duration.zero),
      )..init(FeatureContext(eventBus: bus, storage: store));
      var signedIn = 0;
      bus.on<UserSignedIn>().listen((_) => signedIn++);
      expect(await second.restoreSavedSession(), isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(second.cubit.state, isA<AuthSignedIn>());
      expect(signedIn, 1);

      await second.cubit.signOut();
      final third = AuthFeature(
        repository: FakeAuthRepository(latency: Duration.zero),
      )..init(ctx());
      expect(await third.restoreSavedSession(), isFalse);
    },
  );
}
