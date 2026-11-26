import '../../domain/entities/auth_session.dart';

/// Wire format of the Spring Boot auth endpoints. Kept separate from the
/// domain model so backend changes touch exactly one file.
///
/// Expected response body of `POST /api/v1/auth/login` and `/register`:
/// ```json
/// {"userId": "u-1", "email": "a@b.c", "displayName": "A", "token": "jwt"}
/// ```
final class AuthSessionDto {
  const AuthSessionDto({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.token,
  });

  factory AuthSessionDto.fromJson(Map<String, dynamic> json) {
    String require(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      throw FormatException(
          'Malformed auth response: missing or empty `$key`.');
    }

    return AuthSessionDto(
      userId: require('userId'),
      email: require('email'),
      displayName: require('displayName'),
      token: require('token'),
    );
  }

  final String userId;
  final String email;
  final String displayName;
  final String token;

  AuthSession toSession() => AuthSession(
        userId: userId,
        email: email,
        displayName: displayName,
        token: token,
      );
}
