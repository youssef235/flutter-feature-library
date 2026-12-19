import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../../domain/entities/user_identity.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../dto/user_profile_dto.dart';

/// Offline profile repository: persists profiles into the host-provided
/// [KeyValueStore] so sample data survives restarts, and seeds a profile from
/// the signed-in identity the first time one is requested.
final class FakeProfileRepository
    implements ProfileRepository, SeededProfileRepository {
  FakeProfileRepository({required KeyValueStore store, Duration? latency})
    : _store = store,
      _latency = latency ?? const Duration(milliseconds: 150);

  final KeyValueStore _store;
  final Duration _latency;

  /// Seeds handed over by the host when it forwards the auth feature's
  /// sign-in event - the only way identities enter this repository.
  final Map<String, UserIdentity> _knownIdentities = {};

  static String _key(String userId) => 'profile.$userId';

  /// Registers the identity behind a fresh sign-in. Called by
  /// `ProfileFeature.onUserSignedIn`.
  @override
  void registerIdentity(UserIdentity identity) {
    _knownIdentities[identity.userId] = identity;
  }

  @override
  Future<UserProfile> fetchProfile(String userId) async {
    await _simulateLatency();
    final stored = _store.read(_key(userId));
    if (stored != null) {
      return UserProfileDto.fromJson(
        jsonDecode(stored) as Map<String, dynamic>,
      ).toEntity();
    }
    final identity = _knownIdentities[userId];
    final seeded = UserProfile(
      userId: userId,
      displayName: identity?.displayName ?? '',
      email: identity?.email ?? '',
    );
    await _persist(seeded);
    return seeded;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _simulateLatency();
    if (profile.displayName.trim().isEmpty) {
      throw ArgumentError('displayName must not be empty');
    }
    await _persist(profile);
    return profile;
  }

  /// A zero latency stays on microtasks only, so widget tests (which run
  /// on a FakeAsync zone where timers never fire by themselves) can use
  /// `latency: Duration.zero` without hanging.
  Future<void> _simulateLatency() {
    if (_latency == Duration.zero) return Future<void>.value();
    return Future<void>.delayed(_latency);
  }

  Future<void> _persist(UserProfile profile) => _store.write(
    _key(profile.userId),
    jsonEncode(UserProfileDto.fromEntity(profile).toJson()),
  );
}
