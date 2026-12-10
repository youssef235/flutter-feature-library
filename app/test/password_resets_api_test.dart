import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/password_resets_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// The password-reset route over a real socket: the path each call sends, the
/// array the list really answers, and the one-time code the owner gets back.
void main() {
  late HttpServer server;
  late List<String> seen;
  late Object? reply;
  late int status;
  late PasswordResetsApi api;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    seen = <String>[];
    reply = const <Object>[];
    status = 200;
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}');
      await utf8.decoder.bind(req).join();
      req.response.statusCode = status;
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await req.response.close();
    });
    api = PasswordResetsApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
  });

  tearDown(() => server.close(force: true));

  test('the list is the array the server answers, not an envelope', () async {
    reply = [
      {
        'userId': 'au_1',
        'email': 'one@example.com',
        'requestedAt': '2026-12-10T01:00:21Z',
        'status': 'PENDING',
        'attempts': 0,
        'issuedBy': null,
        'issuedAt': null,
      },
      {
        'userId': 'au_2',
        'email': 'two@example.com',
        'status': 'DONE',
        'attempts': 3,
      },
    ];
    final items = await api.list('restaurant-admin', 'app-1');
    expect(items, hasLength(2));
    expect(items.first.email, 'one@example.com');
    expect(items.first.statusLabel, 'مستني كود');
    expect(items.first.canIssueCode, isTrue);
    expect(items.last.statusLabel, 'خلص');
    expect(items.last.canIssueCode, isFalse);
    expect(
      seen,
      ['GET /api/v1/restaurant-admin/app-1/password-resets'],
    );
  });

  test('issuing a code reads the code the server shows once', () async {
    reply = {'code': '482913', 'expiresAt': '2026-12-10T01:15:21Z'};
    final issued = await api.issueCode('restaurant-admin', 'app-1', 'au_1');
    expect(issued.code, '482913');
    expect(issued.expiresAt, '2026-12-10T01:15:21Z');
    expect(
      seen,
      ['POST /api/v1/restaurant-admin/app-1/password-resets/au_1/code'],
    );
  });

  test('a request the server no longer has keeps its own code', () async {
    status = 404;
    reply = {'code': 'REQUEST_NOT_FOUND', 'message': 'No such request'};
    await expectLater(
      api.issueCode('store-admin', 'app-1', 'au_9'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', 'REQUEST_NOT_FOUND'),
      ),
    );
  });

  test('the family follows the template', () {
    expect(PasswordResetsApi.familyFor('restaurant'), 'restaurant-admin');
    expect(PasswordResetsApi.familyFor('bookings'), 'booking-admin');
    expect(PasswordResetsApi.familyFor('store'), 'store-admin');
    expect(PasswordResetsApi.familyFor('blank'), 'store-admin');
  });
}
