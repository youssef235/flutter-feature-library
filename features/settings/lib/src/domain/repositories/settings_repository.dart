import '../entities/user_settings.dart';

/// A rejected settings call. [message] is safe to show to the user.
final class SettingsException implements Exception {
  const SettingsException(this.message);
  final String message;

  @override
  String toString() => 'SettingsException: $message';
}

/// Where user preferences come from.
///
/// The contract mirrors the platform's Spring Boot backend
/// (`GET/PUT /api/v1/settings/{userId}`), so
/// [SpringBootSettingsRepository] is the production implementation and
/// [FakeSettingsRepository] keeps previews and tests backend-free.
abstract interface class SettingsRepository {
  /// Returns the user's saved settings, or [UserSettings.defaults] when
  /// they never saved any.
  Future<UserSettings> getSettings(String userId);

  /// Persists the full settings object (upsert semantics).
  Future<UserSettings> saveSettings(UserSettings settings);
}
