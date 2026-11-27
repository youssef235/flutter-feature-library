import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const identity = UserIdentity(
    userId: 'u1',
    email: 'user@example.com',
    displayName: 'Test User',
  );

  late InMemoryKeyValueStore store;
  late FakeProfileRepository repository;

  setUp(() {
    store = InMemoryKeyValueStore();
    repository = FakeProfileRepository(store: store, latency: Duration.zero)
      ..registerIdentity(identity);
  });

  test('first fetch seeds the profile from the signed-in identity', () async {
    final profile = await repository.fetchProfile('u1');

    expect(profile.userId, 'u1');
    expect(profile.displayName, 'Test User');
    expect(profile.email, 'user@example.com');
  });

  test('updates persist across repository instances (host storage)', () async {
    final edited = (await repository.fetchProfile(
      'u1',
    )).copyWith(displayName: 'New Name', phone: '01000000000');
    await repository.updateProfile(edited);

    final reloaded = FakeProfileRepository(
      store: store,
      latency: Duration.zero,
    );
    expect((await reloaded.fetchProfile('u1')).displayName, 'New Name');
    expect((await reloaded.fetchProfile('u1')).phone, '01000000000');
  });

  test('updating with an empty display name is rejected', () async {
    final profile = await repository.fetchProfile('u1');

    expect(
      () => repository.updateProfile(profile.copyWith(displayName: '  ')),
      throwsArgumentError,
    );
  });

  test('profiles of different users never mix', () async {
    const other = UserIdentity(
      userId: 'u2',
      email: 'other@example.com',
      displayName: 'Other',
    );
    repository.registerIdentity(other);

    await repository.updateProfile(
      (await repository.fetchProfile('u1')).copyWith(displayName: 'First'),
    );

    expect((await repository.fetchProfile('u2')).displayName, 'Other');
    expect((await repository.fetchProfile('u1')).displayName, 'First');
  });
}
