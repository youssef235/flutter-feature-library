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
      'converts a Spring error body into AuthException with its message',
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
            isA<AuthException>().having(
              (e) => e.message,
              'message',
              'Account disabled.',
            ),
          ),
        );
      },
    );
  });
}
