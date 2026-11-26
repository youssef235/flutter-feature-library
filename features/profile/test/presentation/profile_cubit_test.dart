import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const identity = UserIdentity(
    userId: 'u1',
    email: 'user@example.com',
    displayName: 'Test User',
  );

  late EventBus eventBus;
  late FakeProfileRepository repository;
  late ProfileCubit cubit;

  setUp(() {
    eventBus = EventBus();
    repository = FakeProfileRepository(
        store: InMemoryKeyValueStore(), latency: Duration.zero)
      ..registerIdentity(identity);
    cubit = ProfileCubit(repository: repository, eventBus: eventBus);
  });

  tearDown(() async {
    await cubit.close();
    await eventBus.dispose();
  });

  test('loadFor emits loading then ready with the seeded profile', () async {
    final states = <ProfileStatus>[];
    final subscription = cubit.stream.listen((s) => states.add(s.status));

    await cubit.loadFor(identity);
    // Cubit emissions reach stream listeners on later microtasks - flush
    // them before reading the captured sequence.
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    expect(states, [ProfileStatus.loading, ProfileStatus.ready]);
    expect(cubit.state.profile?.displayName, 'Test User');
  });

  test('save persists and emits ProfileUpdated on the shared bus', () async {
    await cubit.loadFor(identity);

    final updated = expectLater(
      eventBus.on<ProfileUpdated>(),
      emits(isA<ProfileUpdated>()),
    );

    await cubit.save(
        cubit.state.profile!.copyWith(displayName: 'Renamed'));
    await updated;

    expect(cubit.state.status, ProfileStatus.ready);
    expect(cubit.state.profile?.displayName, 'Renamed');
    expect((await repository.fetchProfile('u1')).displayName, 'Renamed');
  });

  test('a rejected save surfaces an error state, not a silent one', () async {
    await cubit.loadFor(identity);

    await cubit.save(cubit.state.profile!.copyWith(displayName: ' '));

    expect(cubit.state.status, ProfileStatus.error);
    expect(cubit.state.message, isNotEmpty);
  });

  test('clear wipes the previous user state on sign-out', () async {
    await cubit.loadFor(identity);

    cubit.clear();

    expect(cubit.state.status, ProfileStatus.initial);
    expect(cubit.state.profile, isNull);
  });
}
