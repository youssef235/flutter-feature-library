import 'package:app_core/app_core.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../dto/user_profile_dto.dart';

/// Profile repository backed by the platform's Spring Boot API
/// (standing rules 3 and 11). Spring `{"message": ...}` error bodies are
/// surfaced by the core [ApiClient].
final class SpringBootProfileRepository implements ProfileRepository {
  SpringBootProfileRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<UserProfile> fetchProfile(String userId) async {
    final json = await _apiClient.getJson('/api/v1/profiles/$userId');
    return UserProfileDto.fromJson(json).toEntity();
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    final json = await _apiClient.putJson(
      '/api/v1/profiles/${profile.userId}',
      body: UserProfileDto.fromEntity(profile).toJson(),
    );
    return UserProfileDto.fromJson(json).toEntity();
  }
}
