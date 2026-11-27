import 'package:app_core/app_core.dart';

import '../../domain/repositories/auth_repository.dart';
import '../dto/auth_session_dto.dart';
import '../../domain/entities/auth_session.dart';

/// Production repository against the platform's Spring Boot backend.
///
/// Endpoints (relative to the host-configured `ApiClient` base URL):
///  * `POST {basePath}/login`    body `{email, password}`
///  * `POST {basePath}/register` body `{displayName, email, password}`
///
/// [basePath] defaults to the platform owners' `/api/v1/auth`. A generated
/// app's customers live in a separate pool: use [SpringBootAuthRepository.forApp]
/// (`/api/v1/app-auth/{appId}`).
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
  SpringBootAuthRepository({
    required ApiClient apiClient,
    String basePath = platformBasePath,
  }) : _apiClient = apiClient,
       _basePath = basePath.endsWith('/')
           ? basePath.substring(0, basePath.length - 1)
           : basePath;

  /// Customers of one generated app, isolated from platform owners.
  SpringBootAuthRepository.forApp({
    required ApiClient apiClient,
    required String appId,
  }) : this(apiClient: apiClient, basePath: appBasePath(appId));

  /// Path prefix for platform owners.
  static const platformBasePath = '/api/v1/auth';

  /// Path prefix for the customers of generated app [appId].
  ///
  /// Throws [ArgumentError] for an empty [appId], so a missing app id can
  /// never produce `/app-auth//login`.
  static String appBasePath(String appId) {
    if (appId.trim().isEmpty) {
      throw ArgumentError.value(appId, 'appId', 'must not be empty');
    }
    return '/api/v1/app-auth/${Uri.encodeComponent(appId)}';
  }

  final ApiClient _apiClient;
  final String _basePath;

  @override
  Future<AuthSession> signIn({
    required String identifier,
    required String password,
  }) => _post('$_basePath/login', {
    'email': identifier.trim().toLowerCase(),
    'password': password,
  });

  @override
  Future<AuthSession> register({
    required String displayName,
    required String identifier,
    required String password,
  }) => _post('$_basePath/register', {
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
