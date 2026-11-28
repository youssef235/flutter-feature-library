/// Contract test: the frontend parser reads the golden bodies written by the
/// backend's AppAuthContractFixturesTest (docs/contracts/app-auth-*.json;
/// token and user id are fixed placeholders; `typ=app` is inside the JWT).
/// The same files, with the same sha256, live in the backend repo.
library;

import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String _golden(String name) =>
    File('../../docs/contracts/$name').readAsStringSync();

({SpringBootAuthRepository repo, List<http.Request> seen}) _repo(
  String body, {
  int status = 200,
}) {
  final seen = <http.Request>[];
  final client = MockClient((request) async {
    seen.add(request);
    return http.Response(
      body,
      status,
      headers: {'content-type': 'application/json'},
    );
  });
  return (
    repo: SpringBootAuthRepository.forApp(
      apiClient: HttpApiClient(baseUrl: 'https://x.test', client: client),
      appId: 'tpl-store',
    ),
    seen: seen,
  );
}

void _expectPlaceholderSession(
  AuthSession s, {
  required String email,
  required String name,
}) {
  expect(s.userId, 'au_00000000-0000-0000-0000-000000000000');
  expect(s.email, email);
  expect(s.displayName, name);
  expect(s.token, 'PLACEHOLDER.APP_TOKEN.SIGNATURE');
}

void main() {
  test('login reads the golden login body', () async {
    final r = _repo(_golden('app-auth-login.json'));
    final s = await r.repo.signIn(
      identifier: 'Sara@example.com',
      password: 'pw123456',
    );
    expect(r.seen.single.url.path, '/api/v1/app-auth/tpl-store/login');
    _expectPlaceholderSession(s, email: 'contract@example.com', name: 'Sara');
  });

  test('register reads the golden register body', () async {
    final r = _repo(_golden('app-auth-register.json'), status: 201);
    final s = await r.repo.register(
      displayName: 'Sara',
      identifier: 'contract@example.com',
      password: 'pw123456',
    );
    expect(r.seen.single.url.path, '/api/v1/app-auth/tpl-store/register');
    _expectPlaceholderSession(s, email: 'contract@example.com', name: 'Sara');
  });

  test('the golden preview body parses (extra appId field ignored)', () async {
    final r = _repo(_golden('app-auth-preview.json'));
    final s = await r.repo.signIn(identifier: 'x@y.z', password: 'pw123456');
    _expectPlaceholderSession(
      s,
      email: 'preview@template.invalid',
      name: 'Preview',
    );
  });
}
