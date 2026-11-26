import 'package:app_core/app_core.dart';

import '../../domain/repositories/auth_repository.dart';
import '../dto/auth_session_dto.dart';
import '../../domain/entities/auth_session.dart';

/// Production repository against the platform's Spring Boot backend.
///
/// Endpoints (relative to the host-configured `ApiClient` base URL):
///  * `POST /api/v1/auth/login`    body `{email, password}`
///  * `POST /api/v1/auth/register` body `{displayName, email, password}`
///
/// Both return the [AuthSessionDto] shape on success and a Spring error
/// body `{"message": ...}` on failure, which the core `ApiClient` already
/// surfaces.
///
/// The backend contract is email-shaped today: whatever identifier the
/// mounted mode collects is sent under the `email` key. Non-email
/// identifier modes need matching backend endpoints before this adapter
/// can serve them.
final class SpringBootAuthRepository implements AuthRepository {
  SpringBootAuthRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
  }) =>
      _post('/api/v1/auth/login', {
        'email': identifier.trim().toLowerCase(),
        'password': password,
      });

  @override
  Future<AuthSession> register({
    required String displayName,
    required String identifier,
    required String password,
  }) =>
      _post('/api/v1/auth/register', {
        'displayName': displayName.trim(),
        'email': identifier.trim().toLowerCase(),
        'password': password,
      });

  @override
  Future<void> signOut() async {
    // Stateless JWT backend: dropping the session client-side is enough.
  }

  Future<AuthSession> _post(String path, Map<String, dynamic> body) async {
    try {
      final json = await _apiClient.postJson(path, body: body);
      return AuthSessionDto.fromJson(json).toSession();
    } on ApiException catch (e) {
      throw AuthException(e.message);
    }
  }
}
