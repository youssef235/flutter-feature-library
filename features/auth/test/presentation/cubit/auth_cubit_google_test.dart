import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';

/// The smallest key-value store the cubit needs.
final class InMemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  String? read(String key) => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// The Google door behaves like every other door: submitting, then signed in,
/// and the same failure shape when the token is not usable.
void main() {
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

  test('a Google ID token becomes a session', () async {
    final states = <Type>[];
    final sub = cubit.stream.listen((s) => states.add(s.runtimeType));
    AuthSession? published;
    final busSub = bus.on<UserSignedIn>().listen((e) => published = e.session);

    await cubit.signInWithGoogleIdToken('id-token-from-firebase');
    await Future<void>.delayed(Duration.zero);

    expect(states, [AuthSubmitting, AuthSignedIn]);
    expect((cubit.state as AuthSignedIn).session.email, 'user@banna.app');
    expect(published?.email, 'user@banna.app');
    await sub.cancel();
    await busSub.cancel();
  });

  test('the redirect marker is taken exactly once', () async {
    final store = InMemoryStore();
    final marked = AuthCubit(
      repository: FakeAuthRepository(latency: Duration.zero),
      eventBus: bus,
      store: store,
    );

    expect(await marked.takeGoogleRedirectPending(), isFalse);
    await marked.markGoogleRedirectPending();
    expect(await marked.takeGoogleRedirectPending(), isTrue,
        reason: 'the load that came back from Google');
    expect(await marked.takeGoogleRedirectPending(), isFalse,
        reason: 'an ordinary reload after that must stay silent');

    await marked.markGoogleRedirectPending();
    await marked.clearGoogleRedirectPending();
    expect(await marked.takeGoogleRedirectPending(), isFalse,
        reason: 'a popup that finished clears the marker');
    await marked.close();
  });

  test('an empty token leaves the person signed out with a message', () async {
    await cubit.signInWithGoogleIdToken('  ');

    expect(cubit.state, isA<AuthSignedOut>());
    expect((cubit.state as AuthSignedOut).errorMessage, isNotNull);
  });
}
