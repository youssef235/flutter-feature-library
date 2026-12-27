import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:banna_app/site_api.dart';
import 'package:banna_app/ui/dash/site_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A client that answers the site endpoints the way the backend documents
/// them, so the page is tested against the contract and not a guess.
HttpApiClient _client({
  required http.Response Function(http.Request) onPost,
  required http.Response Function(http.Request) onGet,
}) =>
    HttpApiClient(
      baseUrl: 'https://api.test/api/v1/',
      client: MockClient((req) async {
        if (req.method == 'POST') return onPost(req);
        return onGet(req);
      }),
    );

http.Response _json(Object body, int status) => http.Response(
      jsonEncode(body),
      status,
      headers: {'content-type': 'application/json'},
    );

const _empty = {'appId': 'app-1', 'state': null, 'history': [], 'currentManifestHash': null};

Widget _host(HttpApiClient client) => MaterialApp(
      home: Scaffold(
        body: SitePage(
          api: SiteApi(client),
          userId: 'user-1',
          appId: 'app-1',
        ),
      ),
    );

void main() {
  testWidgets('an app with no site yet says so and offers the button',
      (tester) async {
    await tester.pumpWidget(_host(_client(
      onPost: (_) => _json({'code': 'x'}, 500),
      onGet: (_) => _json(_empty, 200),
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site.empty')), findsOneWidget);
    expect(find.text('ابنِ الموقع'), findsOneWidget);
  });

  testWidgets('a build that succeeds shows the link and the pages',
      (tester) async {
    var started = false;
    final client = _client(
      onPost: (_) {
        started = true;
        return _json({
          'buildId': 'b-1',
          'status': 'QUEUED',
          'manifestHash': 'h1',
          'stale': false,
          'previewUrl': null,
          'deployUrl': null,
          'pages': [],
        }, 202);
      },
      onGet: (_) => _json(started
          ? {
              'appId': 'app-1',
              'state': null,
              'currentManifestHash': 'h1',
              'history': [
                {
                  'buildId': 'b-1',
                  'status': 'SUCCESS',
                  'manifestHash': 'h1',
                  'stale': false,
                  'deployUrl': 'https://site.test/',
                  'pages': ['/', '/category/[id]'],
                  'current': true,
                }
              ],
            }
          : _empty, 200),
    );
    await tester.pumpWidget(_host(client));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('site.build')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site.link')), findsOneWidget);
    expect(find.text('https://site.test/'), findsOneWidget);
    expect(find.byKey(const Key('site.page./category/[id]')), findsOneWidget);
  });

  testWidgets('a stale site says it is out of date', (tester) async {
    await tester.pumpWidget(_host(_client(
      onPost: (_) => _json({'code': 'x'}, 500),
      onGet: (_) => _json({
        'appId': 'app-1',
        'state': null,
        'history': [
          {
            'buildId': 'b-1',
            'status': 'SUCCESS',
            'manifestHash': 'h1',
            'stale': true,
            'deployUrl': 'https://site.test/',
            'pages': ['/'],
          }
        ],
      }, 200),
    )));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site.stale')), findsOneWidget);
  });

  for (final c in <(String, int, String)>[
    ('SITE_BUILD_DISABLED', 409, 'بناء الموقع متوقف على هذا السيرفر.'),
    ('SITE_BUILD_RUNNING', 409, 'يوجد بناء موقع جارٍ لهذا التطبيق الآن. انتظر انتهاءه.'),
    ('SITE_BUILD_NOT_CONFIGURED', 503, 'بناء الموقع غير متاح على هذا السيرفر.'),
    ('APP_NOT_FOUND', 404, 'هذا التطبيق ليس تابعًا للحساب المسجّل به.'),
  ]) {
    testWidgets('${c.$1} is shown as its own sentence, not a spinner',
        (tester) async {
      await tester.pumpWidget(_host(_client(
        onPost: (_) => _json({'code': c.$1, 'message': 'server said so'}, c.$2),
        onGet: (_) => _json(_empty, 200),
      )));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('site.build')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('site.refusal')), findsOneWidget);
      expect(find.text(c.$3), findsOneWidget);
    });
  }
}
