import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpApiClient', () {
    test(
      'a transport failure becomes an ApiException without a status',
      () async {
        final client = HttpApiClient(
          baseUrl: 'https://api.example.com/v1/',
          client: MockClient((request) async {
            throw http.ClientException('Failed to fetch');
          }),
        );
        await expectLater(
          client.getJson('x'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', null),
          ),
        );
      },
    );

    test('401 with a token reports the expired session once', () async {
      var calls = 0;
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async => http.Response('', 401)),
      )..bearerToken = 't';
      client.onSessionExpired = () => calls++;
      for (var i = 0; i < 2; i++) {
        await expectLater(
          client.getJson('x'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 401)
                .having((e) => e.code, 'code', 'SESSION_EXPIRED')
                .having((e) => e.message, 'message', sessionExpiredMessage),
          ),
        );
      }
      expect(calls, 1);
      client.bearerToken = 't2';
      await expectLater(client.getJson('x'), throwsA(isA<ApiException>()));
      expect(calls, 2);
    });

    test('401 without a token keeps the backend message (bad login)', () async {
      var calls = 0;
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient(
          (request) async => http.Response(
            '{"message":"بيانات غلط"}',
            401,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      )..onSessionExpired = () => calls++;
      await expectLater(
        client.postJson('auth/login'),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', 'بيانات غلط'),
        ),
      );
      expect(calls, 0);
    });

    test('an error body without a message gets an Arabic message', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async => http.Response('', 500)),
      );
      await expectLater(
        client.getJson('x'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message.contains('Request failed'),
            'english',
            false,
          ),
        ),
      );
    });

    test('a 200 with a non-JSON body becomes an ApiException', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async => http.Response('<html>', 200)),
      );
      await expectLater(client.getJson('x'), throwsA(isA<ApiException>()));
    });

    test('patchJson sends PATCH with the JSON body', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          expect(request.method, 'PATCH');
          expect(request.url.path, '/v1/bookings/u/b');
          expect(jsonDecode(request.body), {'timeLabel': '٦:٠٠'});
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );
      expect(
        await client.patchJson('bookings/u/b', body: {'timeLabel': '٦:٠٠'}),
        {'ok': true},
      );
    });

    test('ApiException carries the body code (code, else error)', () async {
      for (final body in [
        {'message': 'm', 'code': 'SLOT_TAKEN'},
        {'message': 'm', 'error': 'SLOT_TAKEN'},
      ]) {
        final client = HttpApiClient(
          baseUrl: 'https://api.example.com/v1/',
          client: MockClient(
            (request) async => http.Response(jsonEncode(body), 409),
          ),
        );
        await expectLater(
          client.patchJson('x'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.code, 'code', 'SLOT_TAKEN')
                .having(
                  (e) => e.message,
                  'message',
                  serverErrorMessages['SLOT_TAKEN'],
                )
                .having((e) => e.rawMessage, 'rawMessage', 'm'),
          ),
        );
      }
    });

    test('a 503 on a GET is tried once more, and the second answer wins',
        () async {
      var calls = 0;
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          calls++;
          if (calls == 1) return http.Response('', 503);
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );
      // The worker answers 503 while it warms up; the customer opening the
      // app got «حصل خطأ من السيرفر» on a load one retry would have fixed.
      expect(await client.getJson('menu'), {'ok': true});
      expect(calls, 2);
    });

    test('503 APP_BUSY waits for Retry-After and tries again', () async {
      var calls = 0;
      final started = DateTime.now();
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          calls++;
          if (calls == 1) {
            return http.Response(
              '{"code":"APP_BUSY","message":"too many requests"}',
              503,
              headers: {'retry-after': '1'},
            );
          }
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );
      expect(await client.getJson('menu'), {'ok': true});
      expect(calls, 2);
      expect(
        DateTime.now().difference(started),
        greaterThanOrEqualTo(const Duration(seconds: 1)),
      );
    });

    test('a write is retried on APP_BUSY but never on another 5xx', () async {
      var busyCalls = 0;
      final busy = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          busyCalls++;
          if (busyCalls == 1) {
            return http.Response('{"code":"APP_BUSY"}', 503);
          }
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      );
      expect(await busy.postJson('points'), {'ok': true});
      expect(busyCalls, 2);

      var faultCalls = 0;
      final fault = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          faultCalls++;
          return http.Response('', 500);
        }),
      );
      await expectLater(fault.postJson('points'), throwsA(isA<ApiException>()));
      expect(faultCalls, 1);
    });

    test('a 4xx is the server\'s answer, so a GET is not retried', () async {
      var calls = 0;
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient((request) async {
          calls++;
          return http.Response('{"code":"FORBIDDEN"}', 403);
        }),
      );
      await expectLater(client.getJson('menu'), throwsA(isA<ApiException>()));
      expect(calls, 1);
    });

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
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test(
      'an English body message never reaches the screen; it is kept raw',
      () async {
        final client = HttpApiClient(
          baseUrl: 'https://api.example.com/v1/',
          client: MockClient(
            (request) async => http.Response(
              jsonEncode({'message': 'Wrong email or password.'}),
              401,
            ),
          ),
        );
        expect(
          client.postJson('login'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.message, 'message', genericServerMessage)
                .having(
                  (e) => e.rawMessage,
                  'rawMessage',
                  'Wrong email or password.',
                ),
          ),
        );
      },
    );

    test('an Arabic body message is shown as the server wrote it', () async {
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/v1/',
        client: MockClient(
          (request) async =>
              http.Response(
                jsonEncode({'message': 'الرقم مسجل قبل كده'}),
                409,
                headers: {'content-type': 'application/json; charset=utf-8'},
              ),
        ),
      );
      expect(
        client.postJson('signup'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.message, 'message', 'الرقم مسجل قبل كده'),
        ),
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

  group('ownerToken', () {
    test('owner paths run as the owner, app routes as the app user', () async {
      final seen = <(String, String?)>[];
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/api/v1/',
        client: MockClient((request) async {
          seen.add((request.url.path, request.headers['authorization']));
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      )
        ..bearerToken = 'app-token'
        ..ownerToken = 'owner-token';

      await client.getJson('apps/u1/a1/builds');
      await client.postJson('/api/v1/apps/u1/a1/build');
      await client.postJson('/api/v1/store-admin/a1/products');
      await client.getJson('/api/v1/bookings/a1');

      expect(seen, [
        ('/api/v1/apps/u1/a1/builds', 'Bearer owner-token'),
        ('/api/v1/apps/u1/a1/build', 'Bearer owner-token'),
        ('/api/v1/store-admin/a1/products', 'Bearer app-token'),
        ('/api/v1/bookings/a1', 'Bearer app-token'),
      ]);
    });

    test('with no owner token every call stays on the app user', () async {
      final seen = <String?>[];
      final client = HttpApiClient(
        baseUrl: 'https://api.example.com/api/v1/',
        client: MockClient((request) async {
          seen.add(request.headers['authorization']);
          return http.Response(jsonEncode({'ok': true}), 200);
        }),
      )..bearerToken = 'app-token';

      await client.getJson('apps/u1/a1/builds');

      expect(seen, ['Bearer app-token']);
    });
  });

  test('a read that hangs is cut short and tried once more', () async {
    var calls = 0;
    final client = HttpApiClient(
      baseUrl: 'https://api.example.com/v1/',
      // A read gives up after the short budget, so the retry lands in
      // milliseconds instead of after the browser's own half minute.
      readTimeout: const Duration(milliseconds: 30),
      client: MockClient((request) async {
        calls++;
        if (calls == 1) await Future<void>.delayed(const Duration(seconds: 1));
        return http.Response('{"ok":true}', 200);
      }),
    );
    final body = await client.getJson('x');
    expect(body['ok'], isTrue);
    expect(calls, 2, reason: 'one hung read, one retry, no more');
  });

  test('a write keeps the long budget and is not retried on a hang', () async {
    var calls = 0;
    final client = HttpApiClient(
      baseUrl: 'https://api.example.com/v1/',
      readTimeout: const Duration(milliseconds: 20),
      writeTimeout: const Duration(milliseconds: 20),
      client: MockClient((request) async {
        calls++;
        await Future<void>.delayed(const Duration(seconds: 1));
        return http.Response('{"ok":true}', 200);
      }),
    );
    await expectLater(client.postJson('x', body: {}), throwsA(isA<ApiException>()));
    expect(calls, 1);
  });
}
