import 'dart:convert';
import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:flutter_test/flutter_test.dart';

/// The three owner routes over a real socket: the path and query each call
/// sends, and the fields the pages read out of the answer. The routes are not
/// live yet, so a field the server has not named has to read as empty here
/// rather than throw on the page.
void main() {
  late HttpServer server;
  late List<String> seen;
  late HttpOwnerAdminApi api;
  late Object? reply;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    seen = <String>[];
    reply = const {};
    server.listen((req) async {
      seen.add('${req.method} ${req.uri.path}${req.uri.hasQuery ? '?${req.uri.query}' : ''}');
      req.response
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await req.response.close();
    });
    api = HttpOwnerAdminApi(
      HttpApiClient(baseUrl: 'http://127.0.0.1:${server.port}'),
    );
  });

  tearDown(() => server.close(force: true));

  test('bookings: the status filter is sent only when one is picked', () async {
    reply = {
      'items': [
        {
          'id': 'b1',
          'number': 'BK-1042',
          'userId': 'u9',
          'serviceName': 'قص شعر',
          'specialistName': 'سارة',
          'venueName': 'فرع المهندسين',
          'dateLabel': 'الخميس ٢٧ نوفمبر',
          'timeLabel': '١١:٣٠',
          'period': 'morning',
          'durationMin': 30,
          'priceEgp': 300,
          'payNowEgp': 75,
          'remainingEgp': 225,
          'paymentChoice': 'deposit',
          'status': 'confirmed',
          'createdAt': '2026-11-24T10:00:00Z',
        },
      ],
      'page': 0,
      'size': 20,
      'total': 1,
    };

    final all = await api.bookings('app1');
    expect(seen.last, 'GET /api/v1/booking-admin/app1/bookings?page=0&size=20');
    expect(all.total, 1);
    final b = all.items.single;
    expect(b.number, 'BK-1042');
    expect(b.state, BookingState.confirmed);
    // No name on the row: the customer column falls back to the account id.
    expect(b.customer, 'u9');
    expect(b.when, 'الخميس ٢٧ نوفمبر — ١١:٣٠ ص');
    expect(b.remainingEgp, 225);

    await api.bookings('app1', state: BookingState.canceled, page: 1, size: 10);
    expect(
      seen.last,
      'GET /api/v1/booking-admin/app1/bookings?page=1&size=10&status=canceled',
    );
  });

  test('a booking detail is read from its own route', () async {
    reply = {
      'id': 'b1',
      'number': 'BK-1042',
      'customerName': 'منة',
      'status': 'completed',
    };
    final b = await api.booking('app1', 'b1');
    expect(seen.single, 'GET /api/v1/booking-admin/app1/bookings/b1');
    expect(b.customer, 'منة');
    expect(b.state, BookingState.completed);
    // A field the answer does not carry reads as empty, not as a crash.
    expect(b.serviceName, '');
    expect(b.when, '—');
  });

  test('coupons: a bare list or an envelope both parse, with the use count',
      () async {
    reply = [
      {
        'code': 'SEASON30',
        'title': '٣٠٪ خصم',
        'terms': 'على كل الأحذية',
        'validityLabel': 'ينتهي ١٥ ديسمبر',
        'validUntil': '2026-12-15',
        'usageCount': 4,
      },
    ];
    var list = await api.coupons('app1');
    expect(seen.last, 'GET /api/v1/store-admin/app1/coupons');
    expect(list.single.code, 'SEASON30');
    expect(list.single.uses, 4);

    reply = {
      'items': [
        {'code': 'REF50', 'title': '٥٠ ج', 'uses': 2},
      ],
    };
    list = await api.coupons('app1');
    expect(list.single.uses, 2);
    expect(list.single.terms, '');
  });

  test('a coupon without a count shows no number', () async {
    reply = [
      {'code': 'FREESHIP', 'title': 'شحن مجاني'},
    ];
    final list = await api.coupons('app1');
    // Null, not zero: the page prints a dash for a count nobody sent.
    expect(list.single.uses, isNull);
  });

  test('coupon uses: the limit is sent, and both list shapes parse', () async {
    reply = {
      'items': [
        {'userId': 'u1', 'usedAt': '2026-11-20T09:00:00Z'},
      ],
    };
    var uses = await api.couponUses('app1', 'SEASON30', limit: 25);
    expect(
      seen.last,
      'GET /api/v1/store-admin/app1/coupons/SEASON30/uses?limit=25',
    );
    expect(uses.single.customerId, 'u1');

    reply = [
      {'customerId': 'u2', 'at': '2026-11-21'},
    ];
    uses = await api.couponUses('app1', 'REF50');
    expect(seen.last, 'GET /api/v1/store-admin/app1/coupons/REF50/uses?limit=50');
    expect(uses.single.customerId, 'u2');
  });

  test('loyalty members: paged, and the balance is read under either name',
      () async {
    reply = {
      'items': [
        {
          'userId': 'u1',
          'customerName': 'منة',
          'balance': 120,
          'lifetimePoints': 400,
          'tier': 'فضي',
          'updatedAt': '2026-12-01T10:00:00Z',
        },
      ],
      'page': 0,
      'size': 20,
      'total': 1,
    };
    final page = await api.members('app1');
    expect(seen.last, 'GET /api/v1/loyalty-admin/app1/members?page=0&size=20');
    final m = page.items.single;
    expect(m.points, 120);
    expect(m.lifetimePoints, 400);
    expect(m.tierLabel, 'فضي');
    expect(m.customer, 'منة');
  });

  test('a loyalty member detail is read from its own route', () async {
    reply = {'userId': 'u1', 'points': 7, 'lifetimePoints': 9};
    final m = await api.member('app1', 'u1');
    expect(seen.single, 'GET /api/v1/loyalty-admin/app1/members/u1');
    expect(m.points, 7);
    expect(m.customer, 'u1');
  });

  test('a status the endpoint does not accept is never sent', () {
    // The route answers 400 for anything but the three states, so an unknown
    // one has to stay off the wire.
    expect(BookingState.unknown.wire, isEmpty);
    expect(BookingState.parse('CONFIRMED'), BookingState.confirmed);
    expect(BookingState.parse('cancelled'), BookingState.canceled);
    expect(BookingState.parse('weird'), BookingState.unknown);
    expect(BookingState.parse(null), BookingState.unknown);
  });
}
