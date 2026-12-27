import 'package:app_core/app_core.dart';

import 'presets/presets.dart';

/// The preview could not get a session for the app, and the reason it
/// shows instead. A refused session is an error state, never a reason to
/// show the template's sample data in place of the app's own.
class PreviewSessionRefused implements Exception {
  const PreviewSessionRefused(this.reason);
  final String reason;
  @override
  String toString() => 'PreviewSessionRefused: $reason';
}

/// Platform-side preview of a template that is backed by an app pool
/// (FE-7). The owner is signed in with a platform token; the store routes
/// only accept an app token, so a preview signs in an anonymous customer of
/// the template app (`POST /api/v1/app-auth/{appId}/preview`), uses that
/// token while the preview is open and restores the owner's token on exit,
/// also when the preview or the sign-in fails.
///
/// The owner's token is not thrown away while the preview is open: it moves
/// to [HttpApiClient.ownerToken], which the client uses for the owner's own
/// `/api/v1/apps/...` routes. Without that, every admin call made from the
/// preview (start a build, read the builds) ran as the customer token and
/// the backend refused it with WRONG_TOKEN_TYPE.
class PreviewSession {
  const PreviewSession._();

  /// The shared client, set by the host. Null means the in-memory fakes.
  static HttpApiClient? client;

  /// Test seam: replaces the live preview sign-in. Null in the app.
  static Future<String> Function(String appId)? debugFetchToken;

  /// Preset ids whose preview needs an app session, mapped to the template
  /// app id. Read from the presets (`previewAppId` in docs/presets/*.json).
  static Map<String, String> get appIds => Presets.appIds;

  /// Test seam: the app-user id a seamed [debugFetchToken] sign-in returns.
  static String? debugUserId;

  /// The app user (`au_...`) of the open preview, from the preview response.
  /// The store routes only accept paths that carry this id, never the
  /// owner's platform id. Null outside a preview.
  static String? userId;

  /// Called when [userId] is set or cleared, so the host reloads the
  /// per-user data of the previewed template with the right id.
  static void Function()? onUserChanged;

  /// Called when any template preview opens and closes, so per-owner data
  /// that has no app-user id (the profile) shows a sample customer instead
  /// of the owner while the preview is open.
  static void Function()? onPreviewOpened;
  static void Function()? onPreviewClosed;

  /// Runs [open] (the pushed preview route) between the two hooks above.
  static Future<void> scope(Future<void> Function() open) async {
    onPreviewOpened?.call();
    try {
      await open();
    } finally {
      onPreviewClosed?.call();
    }
  }

  static bool needsSession(String templateId) => appIds.containsKey(templateId);

  /// Path of the preview endpoint for [appId].
  static String previewPath(String appId) =>
      '/api/v1/app-auth/${Uri.encodeComponent(appId)}/preview';

  /// Runs [open] with an app-user token for [appId], then restores the
  /// owner's token and expiry handler. [fetchToken] defaults to the live
  /// preview endpoint; it is a parameter so tests need no network.
  ///
  /// While the preview is open a 401 does not sign the owner out: the
  /// owner session is not the one that expired.
  static Future<void> run({
    required HttpApiClient? api,
    required String appId,
    required Future<void> Function() open,
    Future<String> Function(String appId)? fetchToken,
  }) async {
    if (api == null) {
      await open();
      return;
    }
    final ownerToken = api.bearerToken;
    final previousOwner = api.ownerToken;
    final ownerExpired = api.onSessionExpired;
    try {
      await start(api: api, appId: appId, fetchToken: fetchToken);
      await open();
    } finally {
      api.bearerToken = ownerToken;
      api.ownerToken = previousOwner;
      api.onSessionExpired = ownerExpired;
      if (userId != null) {
        userId = null;
        onUserChanged?.call();
      }
    }
  }

  /// Signs the preview in as an anonymous customer of the template app
  /// [appId] on [api]: stamps its token, sets [userId] and tells the host.
  /// The embedded preview calls this on its own client, which never held
  /// the owner's token, and never restores one. A 401 on it signs nobody out.
  static Future<void> start({
    required HttpApiClient api,
    required String appId,
    Future<String> Function(String appId)? fetchToken,
  }) async {
    // The token this client carries now is the owner's: the preview keeps it
    // for the owner's own routes and runs as the app's customer everywhere
    // else.
    final owner = api.bearerToken;
    final seam = fetchToken ?? debugFetchToken;
    final String token;
    final String? uid;
    if (seam != null) {
      token = await seam(appId);
      uid = debugUserId;
    } else {
      final login = await _fetch(api, appId);
      token = login.$1;
      uid = login.$2;
    }
    api.bearerToken = token;
    if (owner != null && owner.isNotEmpty) api.ownerToken = owner;
    api.onSessionExpired = null;
    userId = uid;
    onUserChanged?.call();
  }

  /// The app's preview session, fetched here with the owner's own token.
  /// The owner token never leaves this side: what comes back is a customer
  /// token for that app, and that is what the preview receives.
  ///
  /// A failed sign-in comes back with [reason] and no token, so the preview
  /// can say what went wrong instead of falling back to the template.
  static Future<
    ({String? token, String? userId, String? appId, String? reason})
  >
  sessionFor(String appId) async {
    final api = client;
    if (api == null) {
      return (
        token: null,
        userId: null,
        appId: null,
        reason: 'لا يوجد اتصال بالسيرفر',
      );
    }
    try {
      final (token, uid) = await _fetch(api, appId);
      return (token: token, userId: uid, appId: appId, reason: null);
    } catch (e) {
      return (token: null, userId: null, appId: null, reason: reasonFor(e));
    }
  }

  /// A short Arabic reason for a failed preview sign-in. No stack, no body.
  static String reasonFor(Object error) {
    if (error is PreviewSessionRefused) return error.reason;
    if (error is ApiException) {
      final s = error.statusCode;
      if (s == 401 || s == 403) return 'السيرفر رفض فتح جلسة المعاينة (رمز $s)';
      if (s != null && s >= 500) return 'السيرفر بيرجّع خطأ (رمز $s)';
      if (s == null) return 'لا يوجد اتصال بالسيرفر';
      return 'السيرفر رد برمز $s';
    }
    return 'لا يوجد اتصال بالسيرفر';
  }

  /// Stamps a session the page handed the preview on its own client.
  static void applySession({
    required HttpApiClient api,
    required ({String token, String? userId, String? appId}) session,
  }) {
    api.bearerToken = session.token;
    api.onSessionExpired = null;
    userId = session.userId;
    onUserChanged?.call();
  }

  static Future<(String, String?)> _fetch(
    HttpApiClient api,
    String appId,
  ) async {
    final json = await api.postJson(previewPath(appId), body: const {});
    final token = json['token'];
    if (token is! String || token.isEmpty) {
      throw const FormatException('preview response has no token');
    }
    // docs/contracts/app-auth-preview.json: top-level `userId` (au_...).
    final id = json['userId'];
    return (token, id is String && id.isNotEmpty ? id : null);
  }
}
