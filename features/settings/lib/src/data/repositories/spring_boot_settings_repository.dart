import 'package:app_core/app_core.dart';

import '../../domain/entities/user_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../dto/user_settings_dto.dart';

/// Production repository against the platform's Spring Boot backend.
///
/// Endpoints (relative to the host-configured `ApiClient` base URL):
///  * `GET /api/v1/settings/{userId}`
///  * `PUT /api/v1/settings/{userId}` body [UserSettingsDto] (camelCase)
///
/// Both return the [UserSettingsDto] shape on success and a Spring error
/// body `{"message": ...}` on failure, which the core `ApiClient` already
/// surfaces.
final class SpringBootSettingsRepository implements SettingsRepository {
  SpringBootSettingsRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<UserSettings> getSettings(String userId) async {
    try {
      final json = await _apiClient.getJson('/api/v1/settings/$userId');
      return UserSettingsDto.fromJson(json).toDomain();
    } on ApiException catch (e) {
      throw SettingsException(e.message);
    }
  }

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async {
    try {
      final json = await _apiClient.putJson(
        '/api/v1/settings/${settings.userId}',
        body: UserSettingsDto.fromDomain(settings).toJson(),
      );
      return UserSettingsDto.fromJson(json).toDomain();
    } on ApiException catch (e) {
      throw SettingsException(e.message);
    }
  }
}
