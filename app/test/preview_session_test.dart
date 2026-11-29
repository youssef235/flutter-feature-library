import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/preview_session.dart';

void main() {
  late HttpApiClient api;
  late bool expired;

  setUp(() {
    expired = false;
    api = HttpApiClient(baseUrl: 'https://x.test')
      ..bearerToken = 'owner'
      ..onSessionExpired = () => expired = true;
  });

  test('uses the app token while open and restores the owner token', () async {
    String? seen;
    await PreviewSession.run(
      api: api,
      appId: 'tpl-store',
      fetchToken: (_) async => 'appuser',
      open: () async => seen = api.bearerToken,
    );
    expect(seen, 'appuser');
    expect(api.bearerToken, 'owner');
  });

  test('restores the owner token when the preview throws', () async {
    await expectLater(
      PreviewSession.run(
        api: api,
        appId: 'tpl-store',
        fetchToken: (_) async => 'appuser',
        open: () async => throw StateError('boom'),
      ),
      throwsStateError,
    );
    expect(api.bearerToken, 'owner');
    api.onSessionExpired!();
    expect(expired, isTrue);
  });

  test(
    'a failed preview sign-in keeps the owner session and never opens',
    () async {
      var opened = false;
      await expectLater(
        PreviewSession.run(
          api: api,
          appId: 'tpl-store',
          fetchToken: (_) async => throw StateError('403'),
          open: () async => opened = true,
        ),
        throwsStateError,
      );
      expect(opened, isFalse);
      expect(api.bearerToken, 'owner');
    },
  );

  test('a 401 inside the preview does not sign the owner out', () async {
    await PreviewSession.run(
      api: api,
      appId: 'tpl-store',
      fetchToken: (_) async => 'appuser',
      open: () async => api.onSessionExpired?.call(),
    );
    expect(expired, isFalse);
    expect(api.onSessionExpired, isNotNull);
  });

  test('without a backend the preview just opens', () async {
    var opened = false;
    await PreviewSession.run(
      api: null,
      appId: 'tpl-store',
      open: () async => opened = true,
    );
    expect(opened, isTrue);
  });

  test('the live path posts to the app-auth preview route', () {
    expect(
      PreviewSession.previewPath('tpl-store'),
      '/api/v1/app-auth/tpl-store/preview',
    );
    expect(PreviewSession.needsSession('store'), isTrue);
    expect(PreviewSession.needsSession('restaurant'), isFalse);
  });

  test('the live path posts to the preview route and uses its token', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    String? route;
    server.listen((req) async {
      route = '${req.method} ${req.uri.path}';
      await req.drain<void>();
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'token': 'live-app-token'}));
      await req.response.close();
    });
    final live = HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}')
      ..bearerToken = 'owner';
    String? seen;
    await PreviewSession.run(
      api: live,
      appId: 'tpl-store',
      open: () async => seen = live.bearerToken,
    );
    expect(route, 'POST /api/v1/app-auth/tpl-store/preview');
    expect(seen, 'live-app-token');
    expect(live.bearerToken, 'owner');
  });

  test('the preview token is read from the real backend body', () async {
    final body = File('../docs/contracts/app-auth-preview.json')
        .readAsStringSync();
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      await req.drain<void>();
      req.response
        ..headers.contentType = ContentType.json
        ..write(body);
      await req.response.close();
    });
    final live = HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}')
      ..bearerToken = 'owner';
    String? seen;
    await PreviewSession.run(
      api: live,
      appId: 'tpl-store',
      open: () async => seen = live.bearerToken,
    );
    expect(seen, 'PLACEHOLDER.APP_TOKEN.SIGNATURE');
    expect(live.bearerToken, 'owner');
  });

  test('the au_ user of the preview reply is what the store paths carry '
      '(owner id would be 403)', () async {
    final body = File('../docs/contracts/app-auth-preview.json')
        .readAsStringSync();
    final paths = <String>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((req) async {
      await req.drain<void>();
      paths.add('${req.method} ${req.uri.path}');
      req.response.headers.contentType = ContentType.json;
      if (req.method == 'POST') {
        req.response.write(body);
      } else {
        req.response
          ..statusCode = 403
          ..write('{}');
      }
      await req.response.close();
    });
    final live = HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}')
      ..bearerToken = 'owner';
    final changes = <String?>[];
    PreviewSession.onUserChanged = () => changes.add(PreviewSession.userId);
    addTearDown(() => PreviewSession.onUserChanged = null);
    String? inside;
    await PreviewSession.run(
      api: live,
      appId: 'tpl-store',
      open: () async {
        inside = PreviewSession.userId;
        try {
          await live.getJson('store-cart/${inside!}');
        } on ApiException {
          // the 403 stub is irrelevant; only the path matters here
        }
      },
    );
    expect(inside, 'au_00000000-0000-0000-0000-000000000000');
    expect(
      paths.last,
      'GET /store-cart/au_00000000-0000-0000-0000-000000000000',
    );
    expect(PreviewSession.userId, isNull);
    expect(changes, ['au_00000000-0000-0000-0000-000000000000', null]);
  });

  test('scope runs the opened and closed hooks around the preview', () async {
    final calls = <String>[];
    PreviewSession.onPreviewOpened = () => calls.add('open');
    PreviewSession.onPreviewClosed = () => calls.add('close');
    addTearDown(() {
      PreviewSession.onPreviewOpened = null;
      PreviewSession.onPreviewClosed = null;
    });
    await PreviewSession.scope(() async => calls.add('inside'));
    expect(calls, ['open', 'inside', 'close']);
    // The closed hook also runs when the preview fails to open.
    calls.clear();
    await expectLater(
      PreviewSession.scope(() async => throw StateError('x')),
      throwsStateError,
    );
    expect(calls, ['open', 'close']);
  });
}
