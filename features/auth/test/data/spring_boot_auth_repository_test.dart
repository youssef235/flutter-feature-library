import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('SpringBootAuthRepository', () {
    test('maps the login DTO to an AuthSession', () async {
      Uri? seen;
      String? seenBody;
      final repo = SpringBootAuthRepository(
        apiClient: HttpApiClient(
          baseUrl: 'https://api.example.com/',
          client: MockClient((request) async {
            seen = request.url;
            seenBody = request.body;
            return http.Response(
              jsonEncode({
                'userId': 'u-7',
                'email': 'user@banna.app',
                'displayName': 'Banna User',
                'token': 'jwt-123',
              }),
              200,
            );
          }),
        ),
      );

      final session = await repo.signIn(
        identifier: ' user@banna.app ',
        password: 'password123',
      );

      expect(seen?.path, '/api/v1/auth/login');
      expect(jsonDecode(seenBody!), {
        'email': 'user@banna.app',
        'password': 'password123',
      });
      expect(session.userId, 'u-7');
      expect(session.token, 'jwt-123');
    });

    Future<List<String>> paths(
      SpringBootAuthRepository Function(ApiClient) make,
    ) async {
      final seen = <String>[];
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/',
        client: MockClient((request) async {
          seen.add(request.url.path);
          return http.Response(
            jsonEncode({
              'userId': 'u-1',
              'email': 'a@b.c',
              'displayName': 'A',
              'token': 't',
            }),
            200,
          );
        }),
      );
      final repo = make(client);
      await repo.signIn(identifier: 'a@b.c', password: 'password123');
      await repo.register(
        displayName: 'A',
        identifier: 'a@b.c',
        password: 'password123',
      );
      return seen;
    }

    test('platform mode keeps the /api/v1/auth paths', () async {
      expect(await paths((c) => SpringBootAuthRepository(apiClient: c)), [
        '/api/v1/auth/login',
        '/api/v1/auth/register',
      ]);
    });

    test('app mode uses /api/v1/app-auth/{appId}', () async {
      expect(
        await paths(
          (c) => SpringBootAuthRepository.forApp(apiClient: c, appId: 'app-1'),
        ),
        ['/api/v1/app-auth/app-1/login', '/api/v1/app-auth/app-1/register'],
      );
    });

    test('forApp rejects an empty app id', () {
      final client = HttpApiClient(baseUrl: 'https://api.example.com/');
      expect(
        () => SpringBootAuthRepository.forApp(apiClient: client, appId: ''),
        throwsArgumentError,
      );
      expect(
        () => SpringBootAuthRepository.forApp(apiClient: client, appId: '  '),
        throwsArgumentError,
      );
      expect(
        () => SpringBootAuthRepository.appBasePath(''),
        throwsArgumentError,
      );
    });

    test('a custom base path tolerates a trailing slash', () async {
      expect(
        await paths(
          (c) => SpringBootAuthRepository(apiClient: c, basePath: '/x/auth/'),
        ),
        ['/x/auth/login', '/x/auth/register'],
      );
    });

    test(
      'rejects a malformed success body instead of a half-empty session',
      () {
        final repo = SpringBootAuthRepository(
          apiClient: HttpApiClient(
            baseUrl: 'https://api.example.com/',
            client: MockClient(
              (request) async => http.Response(
                jsonEncode({'userId': 'u-7', 'email': 'user@banna.app'}),
                200,
              ),
            ),
          ),
        );
        expect(
          () => repo.signIn(
            identifier: 'user@banna.app',
            password: 'password123',
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test(
      'converts a Spring error body into AuthException with Arabic copy',
      () {
        final repo = SpringBootAuthRepository(
          apiClient: HttpApiClient(
            baseUrl: 'https://api.example.com/',
            client: MockClient(
              (request) async => http.Response(
                jsonEncode({'message': 'Account disabled.'}),
                403,
              ),
            ),
          ),
        );
        expect(
          () => repo.register(
            displayName: 'A',
            identifier: 'a@b.c',
            password: 'password123',
          ),
          throwsA(
            // The server wrote English; the customer sees Arabic, and the
            // original words go to the log with the status code.
            isA<AuthException>().having(
              (e) => e.message,
              'message',
              genericServerMessage,
            ),
          ),
        );
      },
    );
  });
}
