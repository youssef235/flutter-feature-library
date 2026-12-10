import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/app_admin_family.dart';
import 'package:banna_app/store_admin_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// The notification routes exist on every admin family. A page that names the
/// store family for a bookings app is refused by the server for a feature the
/// app never had, so the family has to follow the app's template.
void main() {
  late HttpServer server;
  late List<String> seen;
  late Object? reply;
  late StoreAdminApi api;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    seen = <String>[];
    reply = const <String, Object>{'items': <Object>[], 'total': 0};
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}');
      await utf8.decoder.bind(req).join();
      req.response.statusCode = 200;
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await req.response.close();
    });
    api = StoreAdminApi(HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'));
  });

  tearDown(() => server.close(force: true));

  test('a template maps to its own admin family', () {
    expect(adminFamilyFor('store'), 'store-admin');
    expect(adminFamilyFor('restaurant'), 'restaurant-admin');
    expect(adminFamilyFor('bookings'), 'booking-admin');
    // A blank/custom app keeps the store family: that is where the platform
    // keeps the shared routes.
    expect(adminFamilyFor('blank'), 'store-admin');
  });

  test('the history is read from the family the caller names', () async {
    await api.notifications('app-1', family: 'booking-admin');
    expect(seen, contains('GET /api/v1/booking-admin/app-1/notifications'));
    seen.clear();
    await api.notifications('app-1');
    expect(seen, contains('GET /api/v1/store-admin/app-1/notifications'));
  });

  test('a send goes to the family the caller names', () async {
    reply = const <String, Object>{'sent': true, 'count': 2};
    final result = await api.sendNotification(
      'app-1',
      title: 'عرض',
      body: 'خصم ١٠٪',
      family: 'restaurant-admin',
    );
    expect(seen, contains('POST /api/v1/restaurant-admin/app-1/notifications'));
    expect(result.count, 2);
  });
}
