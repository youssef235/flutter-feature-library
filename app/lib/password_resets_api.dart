import 'package:app_core/app_core.dart';

/// One customer's password-reset request, as the app's own admin endpoint
/// lists it: `GET /api/v1/{store|restaurant|booking}-admin/{appId}/password-resets`.
///
/// The customer asks from the app (`app-auth/{appId}/reset-request`); the
/// owner is the one who reads the code out, because the platform sends no
/// mail. The field names are the ones a real call returned.
class PasswordResetRequest {
  const PasswordResetRequest({
    required this.userId,
    required this.email,
    this.requestedAt,
    this.status,
    this.attempts = 0,
    this.issuedBy,
    this.issuedAt,
  });

  factory PasswordResetRequest.fromJson(Map<String, dynamic> json) =>
      PasswordResetRequest(
        userId: '${json['userId'] ?? ''}',
        email: '${json['email'] ?? ''}',
        requestedAt: json['requestedAt'] is String
            ? json['requestedAt'] as String
            : null,
        status: json['status'] is String ? json['status'] as String : null,
        attempts: json['attempts'] is int ? json['attempts'] as int : 0,
        issuedBy: json['issuedBy'] is String ? json['issuedBy'] as String : null,
        issuedAt: json['issuedAt'] is String ? json['issuedAt'] as String : null,
      );

  final String userId;
  final String email;
  final String? requestedAt;
  final String? status;
  final int attempts;
  final String? issuedBy;
  final String? issuedAt;

  /// Whether a code can be issued now: a request that is done has nothing
  /// left to hand out.
  bool get canIssueCode => status != 'DONE';

  /// The state in the owner's words. An unknown code shows as itself rather
  /// than as a wrong guess.
  String get statusLabel => switch (status) {
    'PENDING' => 'مستني كود',
    'CODE_ISSUED' => 'الكود اتسلّم',
    'LOCKED' => 'مقفول بعد محاولات غلط',
    'DONE' => 'خلص',
    _ => status ?? '—',
  };
}

/// The code the server shows exactly once. The page keeps it only while its
/// dialog is open.
class IssuedResetCode {
  const IssuedResetCode({required this.code, this.expiresAt});

  final String code;
  final String? expiresAt;
}

/// The password-reset endpoints of one app's admin family.
final class PasswordResetsApi {
  const PasswordResetsApi(this._client);

  final HttpApiClient _client;

  /// Which admin family an app's data lives on, by template.
  static String familyFor(String template) => switch (template) {
    'restaurant' => 'restaurant-admin',
    'bookings' => 'booking-admin',
    _ => 'store-admin',
  };

  static String _base(String family, String appId) =>
      '/api/v1/$family/${Uri.encodeComponent(appId)}';

  Future<List<PasswordResetRequest>> list(String family, String appId) async {
    final body = await _client.getJsonAny(
      '${_base(family, appId)}/password-resets',
    );
    final raw = body is List ? body : (body is Map ? body['items'] : null);
    return [
      if (raw is List)
        for (final e in raw)
          if (e is Map<String, dynamic>) PasswordResetRequest.fromJson(e),
    ];
  }

  /// `POST .../password-resets/{userId}/code` — 200 with the code once, or
  /// 404 REQUEST_NOT_FOUND when the request is gone.
  Future<IssuedResetCode> issueCode(
    String family,
    String appId,
    String userId,
  ) async {
    final body = await _client.postJson(
      '${_base(family, appId)}/password-resets/'
      '${Uri.encodeComponent(userId)}/code',
    );
    return IssuedResetCode(
      code: body['code'] is String ? body['code'] as String : '',
      expiresAt: body['expiresAt'] is String
          ? body['expiresAt'] as String
          : null,
    );
  }
}
