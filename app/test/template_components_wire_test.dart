import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the templates endpoint answers, read off the wire. The preset
/// (`components`) is not the answer to "what will a save keep": a server that
/// predates `acceptedFeatures` must leave the screen's own rule in place
/// rather than narrow it to the preset.
void main() {
  late HttpServer server;
  late List<String> seen;

  Future<HttpAppsApi> serve(Map<String, dynamic> body) async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    seen = [];
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}');
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(body));
      await req.response.close();
    });
    return HttpAppsApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
  }

  test('reads acceptedFeatures and asks the template route', () async {
    final api = await serve({
      'template': 'store',
      'components': ['auth', 'store_catalog'],
      'acceptedFeatures': ['auth', 'store_catalog', 'theme_mode', 'banners'],
    });
    expect(await api.acceptedComponents('store'),
        ['auth', 'store_catalog', 'theme_mode', 'banners']);
    expect(seen, ['GET /apps/templates/store/components']);
  });

  test('an older answer is no answer, not the preset', () async {
    final api = await serve({
      'template': 'store',
      'components': ['auth', 'store_catalog'],
    });
    expect(await api.acceptedComponents('store'), isEmpty);
  });

  test('a template the server does not know is no answer either', () async {
    final api = await serve({'code': 'TEMPLATE_NOT_FOUND'});
    expect(await api.acceptedComponents('spaceship'), isEmpty);
  });
}
