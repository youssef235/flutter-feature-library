import 'package:app_core/app_core.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts calls so a test can prove the preview never reaches the owner's
/// (backend) repository.
final class _OwnerRepo implements ProfileRepository {
  int fetches = 0;
  int updates = 0;

  @override
  Future<UserProfile> fetchProfile(String userId) async {
    fetches++;
    return UserProfile(
      userId: userId,
      displayName: 'Owner Real',
      email: 'owner@real.test',
    );
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    updates++;
    return profile;
  }
}

void main() {
  const owner = UserIdentity(
    userId: 'u_owner',
    email: 'owner@real.test',
    displayName: 'Owner Real',
  );
  const sample = UserIdentity(
    userId: 'preview-customer',
    email: 'preview@example.invalid',
    displayName: 'عميل المعاينة',
  );

  late EventBus bus;
  late _OwnerRepo repo;
  late ProfileFeature feature;

  setUp(() async {
    bus = EventBus();
    repo = _OwnerRepo();
    feature = ProfileFeature(repository: repo)
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    feature.onUserSignedIn(owner);
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() async => bus.dispose());

  test('a preview shows the sample customer, not the owner', () async {
    expect(feature.cubit.state.profile?.email, 'owner@real.test');
    feature.enterPreview(sample);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(feature.cubit.state.profile?.displayName, 'عميل المعاينة');
    expect(feature.cubit.state.profile?.email, 'preview@example.invalid');
    expect(repo.fetches, 1, reason: 'only the owner sign-in hit the backend');
  });

  test('editing inside a preview never reaches the owner repository', () async {
    feature.enterPreview(sample);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final edited = feature.cubit.state.profile!.copyWith(displayName: 'Edited');
    await feature.cubit.save(edited);
    expect(repo.updates, 0);
    expect(feature.cubit.state.profile?.displayName, 'Edited');
  });

  test('closing the preview brings the owner profile back', () async {
    feature.enterPreview(sample);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    feature.exitPreview();
    expect(feature.cubit.state.profile?.email, 'owner@real.test');
    expect(feature.cubit.state.profile?.displayName, 'Owner Real');
    // After exit, saving goes to the owner repository again.
    await feature.cubit.save(feature.cubit.state.profile!);
    expect(repo.updates, 1);
  });

  test('sign-out during a preview restores the owner repository', () async {
    feature.enterPreview(sample);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    feature.onUserSignedOut();
    feature.onUserSignedIn(owner);
    await Future<void>.delayed(Duration.zero);
    expect(feature.cubit.state.profile?.email, 'owner@real.test');
  });
}
