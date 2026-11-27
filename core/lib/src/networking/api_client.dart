import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// Failure returned by an [ApiClient] call.
final class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.code});

  final String message;
  final int? statusCode;

  /// Machine-readable error code from the body (`code`, else `error`),
  /// e.g. SLOT_TAKEN. Null when the body carries none.
  final String? code;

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

/// `package:http` backed implementation. Features receive whichever
/// implementation the host configures; they never construct their own.
final class HttpApiClient implements ApiClient {
  HttpApiClient({required String baseUrl, http.Client? client})
    : _baseUri = Uri.parse(baseUrl),
      _client = _GuardedClient(client ?? http.Client());

  final Uri _baseUri;
  final http.Client _client;

  /// Bearer token of the signed-in user, attached to every request as an
  /// `Authorization` header. The host sets it from the auth session on
  /// sign-in and clears it on sign-out; features never touch it.
  String? bearerToken;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _client.get(
      _resolve(path),
      headers: _headers(headers),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _client.post(
      _resolve(path),
      headers: _headers({'content-type': 'application/json', ...?headers}),
      body: jsonEncode(body ?? const <String, dynamic>{}),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _client.put(
      _resolve(path),
      headers: _headers({'content-type': 'application/json', ...?headers}),
      body: jsonEncode(body ?? const <String, dynamic>{}),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> patchJson(
    String path, {
    Object? body,
    Map<String, String>? headers,
  }) async {
    final response = await _client.patch(
      _resolve(path),
      headers: _headers({'content-type': 'application/json', ...?headers}),
      body: jsonEncode(body ?? const <String, dynamic>{}),
    );
    return _decode(response);
  }

  @override
  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    final response = await _client.delete(
      _resolve(path),
      headers: _headers(headers),
    );
    if (response.statusCode == 204 || response.body.isEmpty) {
      return const <String, dynamic>{};
    }
    return _decode(response);
  }

  Uri _resolve(String path) => _baseUri.resolve(path);

  Map<String, String> _headers(Map<String, String>? headers) {
    final token = bearerToken;
    if (token == null) return headers ?? const <String, String>{};
    return {'authorization': 'Bearer $token', ...?headers};
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      // Spring Boot error bodies carry a human-readable `message` field;
      // surface it so repositories can hand users a real explanation.
      var message = 'Request failed';
      String? code;
      try {
        final body = jsonDecode(response.body);
        if (body is Map<String, dynamic>) {
          if (body['message'] is String) message = body['message'] as String;
          final c = body['code'] ?? body['error'];
          if (c is String) code = c;
        }
      } catch (_) {
        // Non-JSON error body: keep the generic message.
      }
      throw ApiException(message, statusCode: response.statusCode, code: code);
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException(_unreadableMessage);
    }
    if (decoded is Map<String, dynamic>) return decoded;
    throw const ApiException('Expected a JSON object response');
  }
}

const _offlineMessage = 'تعذّر الاتصال بالسيرفر. جرّب مرة تانية.';
const _unreadableMessage = 'السيرفر رد برد غير مفهوم. جرّب مرة تانية.';

/// Turns transport failures (no network, CORS block, DNS, timeout) into an
/// [ApiException] so every repository and cubit shows an error with a
/// retry instead of waiting forever. Status code stays null.
final class _GuardedClient extends http.BaseClient {
  _GuardedClient(this._inner);

  final http.Client _inner;

  static const _timeout = Duration(seconds: 30);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    try {
      return await _inner.send(request).timeout(_timeout);
    } on ApiException {
      rethrow;
    } on Object {
      throw const ApiException(_offlineMessage);
    }
  }

  @override
  void close() => _inner.close();
}
