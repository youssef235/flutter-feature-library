import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' as http_parser;

import '../format/app_money.dart';
import 'server_messages.dart';

/// Failure returned by an [ApiClient] call.
final class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.rawMessage,
  });

  final String message;
  final int? statusCode;

  /// Machine-readable error code from the body (`code`, else `error`),
  /// e.g. SLOT_TAKEN. Null when the body carries none.
  final String? code;

  /// The server's own words, kept for the log. [message] is what a customer
  /// may see, so this is the only place the original text survives.
  final String? rawMessage;

  @override
  String toString() =>
      'ApiException(statusCode: $statusCode, message: $message)';
}

/// Networking contract for features that talk to a backend.
abstract interface class ApiClient {
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  });
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  });

  /// 204/empty bodies decode to an empty map.
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  });
}

/// Optional capability: multipart file upload (admin media). Kept apart
/// from [ApiClient] so existing implementers are unaffected.
abstract interface class MultipartApiClient {
  /// POSTs one file as `multipart/form-data` and decodes the JSON reply.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    required String contentType,
    Map<String, String>? fields,
  });
}

/// Optional capability: download a binary body (the app's signing key) with
/// the same bearer token every other call carries. Kept apart from
/// [ApiClient] so existing implementers are unaffected.
abstract interface class BinaryApiClient {
  /// GETs [path] and returns the raw bytes. A non-2xx answer is raised as an
  /// [ApiException] with its status and code, exactly like [ApiClient.getJson].
  Future<Uint8List> getBytes(String path, {Map<String, String>? headers});
}

/// `package:http` backed implementation. Features receive whichever
/// implementation the host configures; they never construct their own.
final class HttpApiClient
    implements ApiClient, MultipartApiClient, BinaryApiClient {
  HttpApiClient({
    required String baseUrl,
    http.Client? client,
    Duration? readTimeout,
    Duration? writeTimeout,
  }) : _baseUri = Uri.parse(baseUrl),
       _client = _GuardedClient(
         client ?? http.Client(),
         readTimeout: readTimeout,
         writeTimeout: writeTimeout,
       );

  final Uri _baseUri;
  final http.Client _client;

  /// Bearer token of the signed-in user, attached to every request as an
  /// `Authorization` header. The host sets it from the auth session on
  /// sign-in and clears it on sign-out; features never touch it.
  String? get bearerToken => _bearerToken;
  set bearerToken(String? value) {
    _bearerToken = value;
    _expiryReported = false;
  }

  String? _bearerToken;
  bool _expiryReported = false;

  /// Token of the app's owner, used only for the owner's own paths
  /// (`/api/v1/apps/...`). A preview signs the client in as one of the app's
  /// customers and keeps the owner's token here, so the admin calls the
  /// preview makes (start a build, read the builds) still run as the owner
  /// instead of being refused as a customer token. Null outside a preview.
  String? ownerToken;

  /// Called once per session when the backend answers 401 to a request that
  /// carried a bearer token: the session is over (expired or revoked). The
  /// host signs the user out and shows the sign-in screen.
  void Function()? onSessionExpired;

  /// How long to wait before a retry of a request that failed with a server
  /// fault. The backend's worker answers 503 while it warms up, and a
  /// customer opening the app read that as «حصل خطأ من السيرفر» on a first
  /// load a single retry fixes.
  static const Duration retryDelay = Duration(milliseconds: 700);

  /// The app token may have at most this many requests in flight on the
  /// backend. The app mounts a feature per screen area and each one loads at
  /// start, so the boot alone fired nine parallel calls and the server
  /// answered the extras 503 APP_BUSY. A small queue keeps the app under the
  /// limit instead of starting the app with an error screen.
  static const int maxInFlight = 6;

  int _active = 0;
  final List<Completer<void>> _waiting = [];

  Future<T> _limited<T>(Future<T> Function() run) async {
    while (_active >= maxInFlight) {
      final ticket = Completer<void>();
      _waiting.add(ticket);
      await ticket.future;
    }
    _active++;
    try {
      return await run();
    } finally {
      _active--;
      if (_waiting.isNotEmpty) _waiting.removeAt(0).complete();
    }
  }

  /// The machine code a failed answer carries, when it carries one.
  String? _errorCode(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body['code'] is String) return body['code'] as String;
    } catch (_) {
      // No JSON body (a deploy window answers with none): no code to read.
    }
    return null;
  }

  /// The wait the server asked for, in its own header, or null.
  Duration? _retryAfter(http.Response response) {
    final raw = response.headers['retry-after'];
    final seconds = raw == null ? null : int.tryParse(raw.trim());
    if (seconds == null) return null;
    return Duration(seconds: seconds);
  }

  /// Sends [send] and retries the answers worth retrying:
  ///
  /// * `503 APP_BUSY` means the app had too many requests in flight and the
  ///   server dropped this one before running it, so any method may try
  ///   again after the `Retry-After` it sent (up to twice).
  /// * Any other 5xx, or a connection failure, is retried once and only for
  ///   an idempotent read.
  /// * A 4xx is the server's own answer and is never retried.
  Future<http.Response> _withRetry(
    Future<http.Response> Function() send, {
    required bool idempotent,
  }) async {
    var busyRetries = 0;
    var faultRetries = 0;
    while (true) {
      http.Response response;
      try {
        response = await send();
      } catch (_) {
        if (!idempotent || faultRetries >= 1) rethrow;
        faultRetries++;
        await Future<void>.delayed(retryDelay);
        continue;
      }
      if (response.statusCode < 500) return response;
      if (_errorCode(response) == 'APP_BUSY' && busyRetries < 2) {
        busyRetries++;
        await Future<void>.delayed(_retryAfter(response) ?? retryDelay);
        continue;
      }
      if (idempotent && faultRetries < 1) {
        faultRetries++;
        await Future<void>.delayed(retryDelay);
        continue;
      }
      return response;
    }
  }

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.get(_resolve(path), headers: _headers(path, headers)),
        idempotent: true,
      ),
    );
    return _decode(response);
  }

  /// GET whose JSON body may be an array (list endpoints). Same error
  /// handling as [getJson], including the single retry on a server fault.
  Future<Object?> getJsonAny(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.get(_resolve(path), headers: _headers(path, headers)),
        idempotent: true,
      ),
    );
    return _decodeAny(response);
  }

  @override
  Future<Uint8List> getBytes(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.get(_resolve(path), headers: _headers(path, headers)),
        idempotent: true,
      ),
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Reuse the JSON error mapping so 410/SIGNING_LINK_INVALID keeps its
      // message and machine code; it always throws for a non-2xx answer.
      _decodeAny(response);
      throw ApiException(_genericMessage, statusCode: response.statusCode);
    }
    return response.bodyBytes;
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.post(
          _resolve(path),
          headers: _headers(path, {
            'content-type': 'application/json',
            ...?headers,
          }),
          body: jsonEncode(body ?? const <String, dynamic>{}),
        ),
        idempotent: false,
      ),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.put(
          _resolve(path),
          headers: _headers(path, {
            'content-type': 'application/json',
            ...?headers,
          }),
          body: jsonEncode(body ?? const <String, dynamic>{}),
        ),
        idempotent: false,
      ),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.patch(
          _resolve(path),
          headers: _headers(path, {
            'content-type': 'application/json',
            ...?headers,
          }),
          body: jsonEncode(body ?? const <String, dynamic>{}),
        ),
        idempotent: false,
      ),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _limited(
      () => _withRetry(
        () => _client.delete(_resolve(path), headers: _headers(path, headers)),
        idempotent: false,
      ),
    );
    if (response.statusCode == 204 || response.body.isEmpty) {
      return const <String, dynamic>{};
    }
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required String field,
    required String filename,
    required List<int> bytes,
    required String contentType,
    Map<String, String>? fields,
  }) async {
    final request = http.MultipartRequest('POST', _resolve(path))
      ..headers.addAll(_headers(path, null))
      ..fields.addAll(fields ?? const <String, String>{})
      ..files.add(
        http.MultipartFile.fromBytes(
          field,
          bytes,
          filename: filename,
          contentType: _mediaType(contentType),
        ),
      );
    final streamed = await _client.send(request);
    return _decode(await http.Response.fromStream(streamed));
  }

  static http_parser.MediaType _mediaType(String value) =>
      http_parser.MediaType.parse(value);

  Uri _resolve(String path) => _baseUri.resolve(path);

  Map<String, String> _headers(String path, Map<String, String>? headers) {
    final token = _tokenFor(path);
    if (token == null) return headers ?? const <String, String>{};
    return {'authorization': 'Bearer $token', ...?headers};
  }

  /// The token [path] is called with: the owner's for the owner's own
  /// `/api/v1/apps/...` routes while a preview holds an owner token, the
  /// signed-in token (the preview's customer) for everything else, including
  /// the app's own routes (`/api/v1/store-admin/...`, `/api/v1/bookings/...`).
  String? _tokenFor(String path) {
    final owner = ownerToken;
    if (owner == null || owner.isEmpty) return bearerToken;
    return _isOwnerPath(path) ? owner : bearerToken;
  }

  /// Whether [path] resolves to the owner's app routes. Callers pass paths
  /// both absolute (`/api/v1/apps/...`) and relative to a `.../api/v1/` base
  /// (`apps/{userId}/{appId}/builds`), so the check runs on the resolved path.
  bool _isOwnerPath(String path) {
    final resolved = _resolve(path).path;
    return resolved == '/api/v1/apps' || resolved.startsWith('/api/v1/apps/');
  }

  /// DELETE that answers 204 with no body: the status code alone is the
  /// answer, so an empty body is not read as an unreadable one. An error
  /// status still raises the server's own message and code.
  Future<void> deleteVoid(String path, {Map<String, String>? headers}) async {
    final response = await _client.delete(
      _resolve(path),
      headers: _headers(path, headers),
    );
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    _decodeAny(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final decoded = _decodeAny(response);
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ApiException('Expected a JSON object response');
  }

  Object? _decodeAny(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Spring Boot error bodies carry a human-readable `message` field;
      // surface it so repositories can hand users a real explanation.
      var message = _genericMessage;
      String? code;
      List<Object?>? violations;
      if (response.statusCode == 401 && bearerToken != null) {
        // An expired or revoked session is not a generic failure: the user
        // has to sign in again, and the host is told to do that once.
        if (!_expiryReported) {
          _expiryReported = true;
          onSessionExpired?.call();
        }
        throw ApiException(
          sessionExpiredMessage,
          statusCode: 401,
          code: 'SESSION_EXPIRED',
        );
      }
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) {
          if (body['message'] is String) message = body['message'] as String;
          final c = body['code'] ?? body['error'];
          if (c is String) code = c;
          final v = body['violations'];
          if (v is List) violations = v;
        }
      } catch (_) {
        // Non-JSON error body: keep the generic message.
      }
      // The server's English text never reaches a screen: the code decides the
      // Arabic line, and the original words go to the log with the code.
      // An English app reads the server's own words; an Arabic one gets the
      // app's sentence, built from the fields that failed when the body names
      // them.
      final shown = AppMoney.language.isArabic
          ? arabicErrorMessage(code, message, violations: violations)
          : (message.isEmpty ? genericServerMessage : message);
      if (shown != message) {
        logServerError(status: response.statusCode, code: code, raw: message);
      }
      throw ApiException(
        shown,
        statusCode: response.statusCode,
        code: code,
        rawMessage: message,
      );
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(_unreadableMessage);
    }
    return decoded;
  }
}

/// The lines this client writes itself, in the app's own language.
///
/// They were Arabic constants, so an English app answered every failure it
/// could not explain - a dead connection, a session that ended, a reply it
/// could not read - in Arabic (31 Dec 2026).
String _copy(String arabic, String english) =>
    AppMoney.language.isArabic ? arabic : english;

/// Shown when a signed-in request gets 401.
String get sessionExpiredMessage => _copy(
  'انتهت الجلسة. سجّل دخولك من جديد.',
  'Your session ended. Sign in again.',
);
String get _genericMessage =>
    _copy('حصل خطأ. جرّب مرة أخرى.', 'Something went wrong. Try again.');
String get _offlineMessage => _copy(
  'تعذّر الاتصال بالسيرفر. جرّب مرة أخرى.',
  'We could not reach the server. Try again.',
);
String get _unreadableMessage => _copy(
  'السيرفر رد برد غير مفهوم. جرّب مرة أخرى.',
  'The server sent a reply we could not read. Try again.',
);

/// Turns transport failures (no network, CORS block, DNS, timeout) into an
/// [ApiException] so every repository and cubit shows an error with a
/// retry instead of waiting forever. Status code stays null.
final class _GuardedClient extends http.BaseClient {
  _GuardedClient(this._inner, {Duration? readTimeout, Duration? writeTimeout})
    : _readTimeout = readTimeout ?? defaultReadTimeout,
      _writeTimeout = writeTimeout ?? defaultWriteTimeout;

  final http.Client _inner;
  final Duration _readTimeout;
  final Duration _writeTimeout;

  /// A read that hangs is worse than one that fails: the screen stays empty
  /// and the person cannot tell whether to wait. A read gives up after this
  /// and [_withRetry] tries it once more, so a dropped connection costs a few
  /// seconds instead of the half minute a browser takes to give up on its own.
  static const Duration defaultReadTimeout = Duration(seconds: 6);

  /// A write keeps the longer budget: an upload or a build request can
  /// legitimately take it, and cutting it short would fail work that was
  /// about to finish.
  static const Duration defaultWriteTimeout = Duration(seconds: 30);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final read = request.method == 'GET' || request.method == 'HEAD';
    try {
      return await _inner
          .send(request)
          .timeout(read ? _readTimeout : _writeTimeout);
    } on ApiException {
      rethrow;
    } on Object {
      throw ApiException(_offlineMessage);
    }
  }

  @override
  void close() => _inner.close();
}
