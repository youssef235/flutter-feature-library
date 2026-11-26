import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../dto/user_settings_dto.dart';

/// In-memory repository for previews, previews and tests.
///
/// When [store] is provided, settings persist per user so an app survives
/// an app restart or browser reload; without it they live only for the
/// process lifetime.
final class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    Duration latency = const Duration(milliseconds: 300),
    KeyValueStore? store,
  })  : _latency = latency,
        _store = store {
    _restore();
  }

  static const String _storeKey = 'feature_settings.fake_settings.v1';

  final Duration _latency;
  final KeyValueStore? _store;
  final Map<String, UserSettings> _byUser = {};

  /// Test/offline seam: the next [saveSettings] call fails once with a
  /// [SettingsException], letting error paths be exercised.
  bool failNextSave = false;

  void _restore() {
    final raw = _store?.read(_storeKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        _byUser[entry.key] = UserSettingsDto.fromJson(
            entry.value as Map<String, dynamic>).toDomain();
      }
    } on FormatException {
      // Corrupted sample data: start fresh rather than crash the app.
    }
  }

  Future<void> _persist() async {
    final store = _store;
    if (store == null) return;
    final encoded = jsonEncode({
      for (final entry in _byUser.entries)
        entry.key: UserSettingsDto.fromDomain(entry.value).toJson(),
    });
    await store.write(_storeKey, encoded);
  }

  /// A zero latency stays on microtasks only, so widget tests (which run
  /// on a FakeAsync zone where timers never fire by themselves) can use
  /// `latency: Duration.zero` without hanging.
  Future<void> _simulateLatency() {
    if (_latency == Duration.zero) return Future<void>.value();
    return Future<void>.delayed(_latency);
  }

  @override
  Future<UserSettings> getSettings(String userId) async {
    await _simulateLatency();
    return _byUser[userId] ?? UserSettings.defaults(userId);
  }

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async {
    await _simulateLatency();
    if (failNextSave) {
      failNextSave = false;
      throw const SettingsException(
          'Settings could not be saved. Try again.');
    }
    if (settings.userId.trim().isEmpty) {
      throw const SettingsException('A signed-in user is required.');
    }
    _byUser[settings.userId] = settings;
    await _persist();
    return settings;
  }
}
