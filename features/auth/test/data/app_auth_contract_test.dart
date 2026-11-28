/// Contract test: the frontend parser reads the EXACT bodies the backend
/// returned from a MockMvc run of the BE-2 app-auth endpoints (token replaced
/// by `<jwt>`; `typ=app` is inside the JWT, not a body field). Fixtures:
/// test/fixtures/app_auth_preview.json and app_auth_login.json.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _fixture(String name) => File('test/fixtures/$name').readAsStringSync();

SpringBootAuthRepository _repo(String body, void Function(http.Request) seen) {
  final client = MockClient((request) async {
    seen(request);
    return http.Response(
      body,
      200,
      headers: {'content-type': 'application/json'},
    );
  });
  return SpringBootAuthRepository.forApp(
    apiClient: HttpApiClient(baseUrl: 'https://x.test', client: client),
    appId: 'tpl-store',
  );
}

void main() {
  test('login reads the real app-auth login body', () async {
    http.Request? req;
    final session = await _repo(
      _fixture('app_auth_login.json'),
      (r) => req = r,
    ).signIn(identifier: 'Sara@example.com', password: 'pw123456');
    expect(req!.url.path, '/api/v1/app-auth/tpl-store/login');
    expect(session.userId, 'au_537841a1-c77d-4030-a4f5-94e5dcc15be2');
    expect(session.email, 'sara@example.com');
    expect(session.displayName, 'Sara');
    expect(session.token, '<jwt>');
  });

  test(
    'the preview body parses the same way (unknown appId field ignored)',
    () async {
      final session = await _repo(
        _fixture('app_auth_preview.json'),
        (_) {},
      ).signIn(identifier: 'x@y.z', password: 'pw123456');
      expect(session.userId, startsWith('au_'));
      expect(session.email, 'preview@template.invalid');
      expect(session.displayName, 'Preview');
      expect(session.token, '<jwt>');
    },
  );
}
