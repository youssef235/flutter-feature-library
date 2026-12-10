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
    expect(b.id, 'b1');
    expect(b.state, BookingState.confirmed);
    // The row carries the account id; the customers page joins the name in.
    expect(b.customerId, 'u9');
    expect(b.when, 'الخميس ٢٧ نوفمبر — ١١:٣٠ ص');
    expect(b.remainingEgp, 225);

    await api.bookings('app1', state: BookingState.canceled, page: 1, size: 10);
    expect(
      seen.last,
      'GET /api/v1/booking-admin/app1/bookings?page=1&size=10&status=canceled',
    );
  });

  test('a booking carries the customer name and phone the server joins in',
      () async {
    reply = {
      'items': [
        {
          'id': 'b1',
          'userId': 'u9',
          'status': 'confirmed',
          'customer': {'name': 'يوسف نادر', 'phone': '+201122118779'},
        },
        {
          'id': 'b2',
          'userId': 'u10',
          'status': 'confirmed',
          'customer': {'name': null, 'phone': null},
        },
      ],
      'page': 0,
      'size': 20,
      'total': 2,
    };

    final all = await api.bookings('app1');
    final named = all.items.first;
    expect(named.customerId, 'u9');
    expect(named.customerName, 'يوسف نادر');
    expect(named.customerPhone, '+201122118779');
    // A null name or phone reads as empty, so the table draws a dash for it
    // instead of an account id or a blank cell.
    final blank = all.items.last;
    expect(blank.customerName, '');
    expect(blank.customerPhone, '');
  });

  test('an order carries the customer name and phone the server joins in',
      () async {
    reply = {
      'items': [
        {
          'id': 'o1',
          'number': '#1001',
          'source': 'store',
          'status': 'placed',
          'total': 250,
          'userId': 'u9',
          'placedAt': '2026-12-01T20:15:00Z',
          'customer': {'name': 'يوسف نادر', 'phone': '+201122118779'},
        },
        {
          'id': 'o2',
          'number': '#1002',
          'source': 'restaurant',
          'status': 'placed',
          'total': 90,
          'userId': 'u10',
          'placedAt': '2026-12-01T21:00:00Z',
          // An older server sends the account id here, not a customer block.
          'customer': 'au_u10',
        },
      ],
      'page': 0,
      'size': 20,
      'total': 2,
    };

    final all = await api.orders('app1');
    final named = all.items.first;
    expect(named.customerId, 'u9');
    expect(named.customerName, 'يوسف نادر');
    expect(named.customerPhone, '+201122118779');
    // A bare id in `customer` is not a name: it reads empty, so the table
    // draws a dash instead of an account id.
    final legacy = all.items.last;
    expect(legacy.customerId, 'u10');
    expect(legacy.customerName, '');
    expect(legacy.customerPhone, '');
  });

  test('a booking detail is read from its own route', () async {
    reply = {
      'id': 'b1',
      'userId': 'u9',
      'status': 'completed',
    };
    final b = await api.booking('app1', 'b1');
    expect(seen.single, 'GET /api/v1/booking-admin/app1/bookings/b1');
    expect(b.customerId, 'u9');
    expect(b.state, BookingState.completed);
    // A field the answer does not carry reads as empty, not as a crash.
    expect(b.serviceName, '');
    expect(b.customerName, '');
    expect(b.customerPhone, '');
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
        'uses': 4,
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

  test('a coupon with no uses field reads zero, never a guess', () async {
    reply = [
      {'code': 'FREESHIP', 'title': 'شحن مجاني'},
    ];
    final list = await api.coupons('app1');
    expect(list.single.uses, 0);
    expect(list.single.kind, '');
    expect(list.single.percentOff, 0);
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
      {'userId': 'u2', 'usedAt': '2026-11-21'},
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
          'points': 120,
          'lifetimePoints': 400,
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
    expect(m.customerId, 'u1');
  });

  test('a loyalty member detail is read from its own route', () async {
    reply = {'userId': 'u1', 'points': 7, 'lifetimePoints': 9};
    final m = await api.member('app1', 'u1');
    expect(seen.single, 'GET /api/v1/loyalty-admin/app1/members/u1');
    expect(m.points, 7);
    expect(m.customerId, 'u1');
  });

  test('a status the endpoint does not accept is never sent', () {
    // The route answers 400 for anything but the three states, so an unknown
    // one has to stay off the wire.
    expect(BookingState.unknown.wire, isEmpty);
    expect(BookingState.parse('CONFIRMED'), BookingState.confirmed);
    // Only the exact wire values are accepted; a second spelling stays off
    // the wire rather than being guessed at.
    expect(BookingState.parse('cancelled'), BookingState.unknown);
    expect(BookingState.parse('weird'), BookingState.unknown);
    expect(BookingState.parse(null), BookingState.unknown);
  });

  test('the five owner-admin reads hit their published routes', () async {
    reply = {
      'items': [
        {
          'source': 'restaurant',
          'id': 'o1',
          'number': '1042',
          'status': 'delivered',
          'total': 275,
          'userId': 'u1',
          'placedAt': '2026-12-01T20:15:00Z',
        },
      ],
      'page': 0,
      'size': 20,
      'total': 1,
    };
    final orders = await api.orders('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/orders?page=0&size=20');
    final o = orders.items.single;
    expect(o.source, 'restaurant');
    expect(o.number, '1042');
    expect(o.total, 275);
    expect(o.sourceLabel, 'مطعم');

    reply = {
      'items': [
        {'userId': 'u1', 'displayName': 'منة', 'email': 'm@example.com'},
        {'userId': 'u2', 'displayName': '', 'email': 'x@example.com'},
      ],
      'page': 0,
      'size': 20,
      'total': 2,
    };
    final customers = await api.customers('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/customers?page=0&size=20');
    expect(customers.items.first.name, 'منة');
    // No name: the email is the name, not an invented label.
    expect(customers.items.last.name, 'x@example.com');

    reply = {'customers': 12, 'orders': 30, 'bookings': 4, 'reviews': 7};
    final summary = await api.summary('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/reports/summary');
    expect(summary.customers, 12);
    expect(summary.orders, 30);
    expect(summary.bookings, 4);
    expect(summary.reviews, 7);

    reply = [
      {
        'id': 't1',
        'email': 'a@example.com',
        'displayName': 'أحمد',
        'role': 'manager',
        'createdAt': '2026-11-01T09:00:00Z',
      },
    ];
    final team = await api.team('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/team');
    expect(team.single.name, 'أحمد');
    expect(team.single.role, 'manager');

    reply = [
      {'id': 'manager', 'label': 'مدير', 'assignable': true, 'note': ''},
      {'id': 'owner', 'label': 'مالك', 'assignable': false, 'note': 'واحد بس'},
    ];
    final roles = await api.roles('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/roles');
    expect(roles.first.assignable, isTrue);
    expect(roles.last.assignable, isFalse);
    expect(roles.last.label, 'مالك');
  });

  test('a booking status change is a PATCH on the booking route, and the '
      'answer is read as a booking', () async {
    reply = {
      'id': 'b1',
      'userId': 'u9',
      'serviceName': 'قص شعر',
      'dateLabel': 'الخميس ٢٧ نوفمبر',
      'timeLabel': '١١:٣٠',
      'period': 'morning',
      'status': 'completed',
      'priceEgp': 300,
      'remainingEgp': 225,
    };
    final booking = await api.setBookingStatus(
      'app1',
      'b1',
      BookingState.completed,
    );
    expect(
      seen.last,
      'PATCH /api/v1/booking-admin/app1/bookings/b1/status',
    );
    expect(booking.state, BookingState.completed);
    expect(booking.id, 'b1');
  });

  test('no_show is the word the server takes, and a final state offers no '
      'action', () async {
    reply = {'id': 'b1', 'status': 'no_show'};
    final booking = await api.setBookingStatus(
      'app1',
      'b1',
      BookingState.noShow,
    );
    expect(BookingState.noShow.wire, 'no_show');
    expect(booking.state, BookingState.noShow);
    expect(booking.state.actions, isEmpty);
    expect(BookingState.completed.actions, isEmpty);
    expect(BookingState.canceled.actions, isEmpty);
    expect(BookingState.confirmed.actions, isNotEmpty);
  });

  test('a reply is posted to the review route under its booking id', () async {
    reply = {
      'userId': 'u9',
      'bookingId': 'bk1',
      'stars': 2,
      'comment': '',
      'tipEgp': 0,
      'createdAt': '2026-12-09T18:24:10Z',
      'reply': 'شكرًا لتقييمك',
    };
    final review = await api.replyToReview('app1', 'bk1', 'شكرًا لتقييمك');
    expect(
      seen.last,
      'POST /api/v1/booking-admin/app1/reviews/bk1/reply',
    );
    expect(review.reply, 'شكرًا لتقييمك');
    expect(review.id, 'bk1');
    expect(review.stars, 2);
  });

  test('reviews keep whatever the server sent, and name nothing itself',
      () async {
    reply = {
      'items': [
        {'anything': 'value', 'stars': 5, 'nested': {'a': 1}},
      ],
      'page': 0,
      'size': 20,
      'total': 1,
    };
    final page = await api.reviews('app1');
    expect(seen.last, 'GET /api/v1/owner-admin/app1/reviews?page=0&size=20');
    final r = page.items.single;
    // Scalars are kept under the server's own keys; a nested object is not
    // flattened into an invented label.
    expect(r.fields['anything'], 'value');
    expect(r.fields['stars'], '5');
    expect(r.fields.containsKey('nested'), isFalse);
  });

  test('a restaurant CONFIRMED reads as the customer word, never raw English',
      () async {
    // The restaurant backend answers CONFIRMED for an order it accepted and is
    // preparing; the store answers PREPARING. The owner's table shows the same
    // word the buyer sees in both cases (features/orders maps them alike).
    expect(OrderStatus.parse('CONFIRMED'), OrderStatus.preparing);
    expect(OrderStatus.parse('confirmed')?.label, 'قيد التحضير');
    expect(OrderStatus.parse('PREPARING')?.label, 'قيد التحضير');
    // The restaurant spells the cancellation with two Ls.
    expect(OrderStatus.parse('CANCELLED'), OrderStatus.canceled);
    expect(OrderStatus.parse('CANCELED'), OrderStatus.canceled);
    // The value sent back to the endpoint stays the endpoint's own spelling.
    expect(OrderStatus.preparing.wire, 'PREPARING');
    expect(OrderStatus.canceled.wire, 'CANCELED');
    // Anything else is still unknown, so the row falls back to what the
    // server sent instead of inventing a status.
    expect(OrderStatus.parse('SOMETHING_NEW'), isNull);
  });
}
