import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpApiClient', () {
    test('decodes a JSON object response', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          expect(request.url.path, '/v1/users');
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );
      expect(await client.getJson('users'), {'ok': true});
    });

    test('throws ApiException with the status code on failure', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async => http.Response('nope', 401)),
      );
      expect(
        client.postJson('login'),
        throwsA(isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 401)),
      );
    });

    test('surfaces the Spring Boot `message` field from error bodies',
        () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async => http.Response(
            jsonEncode({'message': 'Wrong email or password.'}), 401)),
      );
      expect(
        client.postJson('login'),
        throwsA(isA<ApiException>().having(
            (e) => e.message, 'message', 'Wrong email or password.')),
      );
    });
  });

  group('bearerToken', () {
    test('attaches the authorization header when set', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          expect(request.headers['authorization'], 'Bearer tok-123');
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      )..bearerToken = 'tok-123';

      await client.getJson('me');
    });

    test('sends no authorization header while signed out', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          expect(request.headers.containsKey('authorization'), isFalse);
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );

      await client.getJson('me');
    });
  });
}

