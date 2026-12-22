import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/booking_admin_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// The specialties route over a real socket: the path and body each call
/// sends, and what the page gets back for a list, a create, a rename, a delete
/// that answers 204, and a delete the server refuses with 409.
void main() {
  late HttpServer server;
  late List<String> seen;
  late List<String> bodies;
  late HttpBookingAdminApi api;
  late Object? reply;
  late int status;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    seen = <String>[];
    bodies = <String>[];
    reply = const [];
    status = 200;
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}');
      bodies.add(await utf8.decoder.bind(req).join());
      req.response.statusCode = status;
      if (status == 204) {
        await req.response.close();
        return;
      }
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await req.response.close();
    });
    api = HttpBookingAdminApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
  });

  tearDown(() => server.close(force: true));

  test('the list is a bare array read by its published names', () async {
    reply = [
      {'id': 'sp1', 'name': 'قص شعر', 'position': 1},
      {'id': 'sp2', 'name': 'صبغة', 'position': 2},
    ];
    final list = await api.specialties('app-1');
    expect(seen.single, 'GET /api/v1/booking-admin/app-1/specialties');
    expect(list.map((s) => s.name), ['قص شعر', 'صبغة']);
    expect(list.first.position, 1);
  });

  test('a specialty the server left a field out of reads as empty', () async {
    reply = [
      {'id': 'sp3'},
    ];
    final list = await api.specialties('app-1');
    expect(list.single.name, '');
    expect(list.single.position, 0);
  });

  test('create sends only the name', () async {
    reply = {'id': 'sp4', 'name': 'مكياج', 'position': 3};
    status = 201;
    final made = await api.createSpecialty('app-1', name: 'مكياج');
    expect(seen.single, 'POST /api/v1/booking-admin/app-1/specialties');
    expect(jsonDecode(bodies.single), {'name': 'مكياج'});
    expect(made.id, 'sp4');
  });

  test('rename is a PUT on the one specialty', () async {
    reply = {'id': 'sp1', 'name': 'قص وتصفيف', 'position': 1};
    await api.renameSpecialty('app-1', 'sp1', name: 'قص وتصفيف');
    expect(seen.single, 'PUT /api/v1/booking-admin/app-1/specialties/sp1');
    expect(jsonDecode(bodies.single), {'name': 'قص وتصفيف'});
  });

  test('a delete that answers 204 with no body is a success', () async {
    status = 204;
    await api.deleteSpecialty('app-1', 'sp1');
    expect(seen.single, 'DELETE /api/v1/booking-admin/app-1/specialties/sp1');
  });

  test('venues come back with tags, distance and price', () async {
    reply = [
      {
        'id': 'v1',
        'name': 'فرع المهندسين',
        'tags': 'موقف · واي فاي',
        'distanceKm': 2.5,
        'priceFrom': 100,
        'position': 1,
      },
    ];
    final list = await api.venues('app-1');
    expect(seen.single, 'GET /api/v1/booking-admin/app-1/venues');
    expect(list.single.name, 'فرع المهندسين');
    expect(list.single.tags, 'موقف · واي فاي');
    expect(list.single.distanceKm, 2.5);
    expect(list.single.lat, isNull);
    expect(list.single.priceFrom, 100);
  });

  test('creating a venue sends its fields and the pin', () async {
    reply = {'id': 'v2', 'name': 'فرع الدقي', 'position': 2};
    status = 201;
    await api.createVenue(
      'app-1',
      name: 'فرع الدقي',
      tags: 'موقف',
      priceFrom: 80,
      lat: 30.0131,
      lon: 31.2089,
    );
    expect(seen.single, 'POST /api/v1/booking-admin/app-1/venues');
    expect(jsonDecode(bodies.single), {
      'name': 'فرع الدقي',
      'tags': 'موقف',
      'priceFrom': 80,
      'lat': 30.0131,
      'lon': 31.2089,
    });
  });

  test('creating a venue sends the address it was given', () async {
    reply = {'id': 'v3', 'name': 'فرع الدقي', 'position': 3};
    status = 201;
    await api.createVenue(
      'app-1',
      name: 'فرع الدقي',
      tags: 'موقف',
      address: '١٢ ش التحرير',
      priceFrom: 80,
    );
    expect(jsonDecode(bodies.single)['address'], '١٢ ش التحرير');
  });

  test('a venue without an address sends no address key', () async {
    reply = {'id': 'v4', 'name': 'فرع', 'position': 4};
    status = 201;
    await api.createVenue('app-1', name: 'فرع', tags: '', priceFrom: 50);
    expect(jsonDecode(bodies.single).containsKey('address'), isFalse);
  });

  test('a partial venue update sends only what changed', () async {
    reply = {'id': 'v1', 'name': 'فرع المهندسين', 'position': 1};
    await api.updateVenue('app-1', 'v1', priceFrom: 120);
    expect(seen.single, 'PUT /api/v1/booking-admin/app-1/venues/v1');
    expect(jsonDecode(bodies.single), {'priceFrom': 120});
  });

  test('clearing a dropped pin sends explicit nulls', () async {
    reply = {'id': 'v1', 'name': 'فرع', 'position': 1};
    await api.updateVenue('app-1', 'v1', clearPin: true);
    expect(jsonDecode(bodies.single), {'lat': null, 'lon': null});
  });

  test('a venue delete that answers 204 is a success', () async {
    status = 204;
    await api.deleteVenue('app-1', 'v1');
    expect(seen.single, 'DELETE /api/v1/booking-admin/app-1/venues/v1');
  });

  test('services come back with their branch and specialist ids', () async {
    reply = [
      {
        'id': 'sv1',
        'venueId': 'v1',
        'title': 'قص شعر',
        'priceFrom': 150,
        'durationMin': 45,
        'description': 'قص وتصفيف',
        'specialistId': 'p1',
      },
    ];
    final list = await api.services('app-1');
    expect(seen.single, 'GET /api/v1/booking-admin/app-1/services');
    expect(list.single.title, 'قص شعر');
    expect(list.single.venueId, 'v1');
    expect(list.single.durationMin, 45);
    expect(list.single.specialistId, 'p1');
  });

  test('creating a service sends its six fields', () async {
    reply = {'id': 'sv2', 'title': 'صبغة'};
    status = 201;
    await api.createService(
      'app-1',
      venueId: 'v1',
      title: 'صبغة',
      priceFrom: 200,
      durationMin: 60,
      description: 'صبغة كاملة',
      specialistId: 'p1',
    );
    expect(seen.single, 'POST /api/v1/booking-admin/app-1/services');
    expect(jsonDecode(bodies.single), {
      'venueId': 'v1',
      'title': 'صبغة',
      'priceFrom': 200,
      'durationMin': 60,
      'description': 'صبغة كاملة',
      'specialistId': 'p1',
    });
  });

  test('a partial service update sends only what changed', () async {
    reply = {'id': 'sv1', 'title': 'قص شعر'};
    await api.updateService('app-1', 'sv1', durationMin: 30);
    expect(seen.single, 'PUT /api/v1/booking-admin/app-1/services/sv1');
    expect(jsonDecode(bodies.single), {'durationMin': 30});
  });

  test('a service delete that answers 204 is a success', () async {
    status = 204;
    await api.deleteService('app-1', 'sv1');
    expect(seen.single, 'DELETE /api/v1/booking-admin/app-1/services/sv1');
  });

  test('specialists keep the rating the server sent and never write it', () async {
    reply = [
      {
        'id': 'p1',
        'name': 'سارة',
        'title': 'كوافيرة',
        'venueId': 'v1',
        'specialtyId': 'sp1',
        'rating': 4.8,
        'yearsExperience': 6,
      },
    ];
    final list = await api.specialists('app-1');
    expect(seen.single, 'GET /api/v1/booking-admin/app-1/specialists');
    expect(list.single.name, 'سارة');
    expect(list.single.rating, 4.8);
    expect(list.single.yearsExperience, 6);
  });

  test('a 409 keeps the server code and sentence', () async {
    status = 409;
    reply = {
      'message': 'التخصص عليه خدمات، مش هينفع يتمسح.',
      'code': 'SPECIALTY_IN_USE',
    };
    await expectLater(
      api.deleteSpecialty('app-1', 'sp1'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'SPECIALTY_IN_USE')
            .having((e) => e.statusCode, 'status', 409)
            .having((e) => e.message, 'message', contains('خدمات')),
      ),
    );
  });
}
