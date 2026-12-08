import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the HTTP client posts the abi and the local engine', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final seen = <String>[];
    server.listen((req) async {
      final raw = await utf8.decoder.bind(req).join();
      seen.add('${req.method} ${req.uri.path} $raw');
      req.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({'buildId': 'b-1', 'appId': 'a1', 'status': 'QUEUED'}),
        );
      await req.response.close();
    });
    final api = HttpAppsApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
    for (final abi in ApkAbi.values) {
      await api.startBuild('u1', 'a1', abi: abi);
    }
    await api.startBuild('u1', 'a1');
    await api.startBuild('u1', 'a1', target: BuildTarget.ios);
    // The engine is always named: a build without it used to fall through to
    // the cloud builder, which has its own monthly limit.
    expect(seen, [
      'POST /apps/u1/a1/build {"engine":"local","abi":"arm"}',
      'POST /apps/u1/a1/build {"engine":"local","abi":"emulator"}',
      'POST /apps/u1/a1/build {"engine":"local","abi":"universal"}',
      'POST /apps/u1/a1/build {"engine":"local","abi":"arm"}',
      'POST /apps/u1/a1/build {"engine":"local","abi":"arm","platform":"ios"}',
    ]);
  });
}
