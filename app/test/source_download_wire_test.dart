import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the HTTP client asks download-source-link of the build', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final seen = <String>[];
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}');
      req.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'url': 'https://r2.example/src.zip',
            'fileName': 'a.zip',
          }),
        );
      await req.response.close();
    });
    final api = HttpAppsApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    final link = await api.downloadSourceLink('u1', 'a1', 'b-9');
    expect(seen, ['GET /apps/u1/a1/builds/b-9/download-source-link']);
    expect(link.url, 'https://r2.example/src.zip');
    expect(link.fileName, 'a.zip');
  });

  test(
    'a reply without an https url is rejected, a missing name gets a default',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      var n = 0;
      server.listen((req) async {
        final body = n++ == 0
            ? {'url': 'http://insecure.example/x.zip'}
            : {'url': 'https://r2.example/x.zip'};
        req.response
          ..headers.contentType = ContentType.json
          ..write(jsonEncode(body));
        await req.response.close();
      });
      final api = HttpAppsApi(
        HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
      );
      await expectLater(
        api.downloadSourceLink('u1', 'a1', 'b'),
        throwsA(isA<ApiException>()),
      );
      expect(
        (await api.downloadSourceLink('u1', 'a1', 'b')).fileName,
        'source.zip',
      );
    },
  );
}
