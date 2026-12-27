import 'dart:typed_data';
import 'package:app_core/app_core.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/store_admin_api.dart' show Paged;
import 'package:banna_app/ui/dash/admin_pages.dart';
import 'package:banna_app/ui/dash/owner_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

/// A page over a fake: what it asks for, what it shows, and what a failure
/// reads like. The real routes are not live yet, so the page's own behaviour is
/// what is proven here.
class _FakeApi implements OwnerAdminApi {
  List<ShippingCity> cities = const [];

  @override
  Future<Uint8List> orderPrescription(String appId, String orderId) async =>
      Uint8List.fromList([1, 2, 3]);

  @override
  Future<List<ShippingCity>> shippingCities(String appId) async => cities;

  @override
  Future<ShippingCity> createShippingCity(
    String appId, {
    required String name,
    required num price,
  }) async => throw UnimplementedError();

  @override
  Future<ShippingCity> updateShippingCity(
    String appId,
    String cityId, {
    String? name,
    num? price,
  }) async => throw UnimplementedError();

  @override
  Future<void> deleteShippingCity(String appId, String cityId) async =>
      throw UnimplementedError();

  final List<String> calls = [];

  Paged<OwnerBooking> bookingsPage = const Paged(
    items: [],
    page: 0,
    size: 20,
    total: 0,
  );
  Paged<LoyaltyMember> membersPage = const Paged(
    items: [],
    page: 0,
    size: 20,
    total: 0,
  );
  List<OwnerCoupon> couponsList = const [];
  List<CouponUse> uses = const [];
  OwnerBooking? detail;

  /// Thrown by every call when set.
  Object? error;

  /// Thrown by [setBookingStatus] only, so a test can fail one write while
  /// the list it acts on still loads.
  Object? statusError;

  void _maybeThrow() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<Paged<OwnerBooking>> bookings(
    String appId, {
    BookingState? state,
    int page = 0,
    int size = 20,
  }) async {
    calls.add('bookings:${state?.wire ?? 'all'}:$page');
    _maybeThrow();
    return bookingsPage;
  }

  @override
  Future<OwnerBooking> booking(String appId, String bookingId) async {
    calls.add('booking:$bookingId');
    _maybeThrow();
    return detail ?? bookingsPage.items.first;
  }

  Paged<OwnerOrder> ordersPage = const Paged(
    items: [],
    page: 0,
    size: 20,
    total: 0,
  );
  Paged<OwnerCustomer> customersPage = const Paged(
    items: [],
    page: 0,
    size: 20,
    total: 0,
  );
  Paged<OwnerReview> reviewsPage = const Paged(
    items: [],
    page: 0,
    size: 20,
    total: 0,
  );
  OwnerSummary summaryValue = const OwnerSummary(
    customers: 0,
    orders: 0,
    bookings: 0,
    reviews: 0,
  );
  List<OwnerTeamMember> teamList = const [];
  List<OwnerRole> rolesList = const [];

  @override

  Future<void> deleteOrderPrescription(String appId, String orderId) async {}


  @override
  Future<OwnerOrder> setOrderStatus(
    String appId,
    String orderId,
    OrderStatus status,
  ) async {
    calls.add('setOrderStatus:$orderId:${status.wire}');
    _maybeThrow();
    throw UnimplementedError('setOrderStatus is not used by these page tests');
  }

  @override
  Future<OwnerBooking> setBookingStatus(
    String appId,
    String bookingId,
    BookingState status,
  ) async {
    calls.add('setBookingStatus:$bookingId:${status.wire}');
    _maybeThrow();
    final refused = statusError;
    if (refused != null) throw refused;
    return detail ?? bookingsPage.items.first;
  }

  @override
  Future<OwnerReview> replyToReview(
    String appId,
    String reviewId,
    String text,
  ) async {
    calls.add('replyToReview:$reviewId:$text');
    _maybeThrow();
    return reviewsPage.items.isEmpty
        ? const OwnerReview(<String, String>{})
        : reviewsPage.items.first;
  }

  @override
  Future<Paged<OwnerOrder>> orders(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    calls.add('orders:$page');
    _maybeThrow();
    return ordersPage;
  }

  @override
  Future<Paged<OwnerCustomer>> customers(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    calls.add('customers:$page');
    _maybeThrow();
    return customersPage;
  }

  @override
  Future<Paged<OwnerReview>> reviews(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    calls.add('reviews:$page');
    _maybeThrow();
    return reviewsPage;
  }

  @override
  Future<OwnerSummary> summary(String appId) async {
    calls.add('summary');
    _maybeThrow();
    return summaryValue;
  }

  @override
  Future<List<OwnerTeamMember>> team(String appId) async {
    calls.add('team');
    _maybeThrow();
    return teamList;
  }

  @override
  Future<List<OwnerRole>> roles(String appId) async {
    calls.add('roles');
    _maybeThrow();
    return rolesList;
  }

  @override
  Future<List<OwnerCoupon>> coupons(String appId) async {
    calls.add('coupons');
    _maybeThrow();
    return couponsList;
  }

  @override
  Future<List<CouponUse>> couponUses(
    String appId,
    String code, {
    int limit = 50,
  }) async {
    calls.add('uses:$code');
    _maybeThrow();
    return uses;
  }

  @override
  Future<OwnerCoupon> createCoupon(
    String appId, {
    required String code,
    required String title,
    required String kind,
    String? terms,
    String? validUntil,
    num? percentOff,
    num? maxDiscount,
  }) async {
    calls.add('createCoupon:$code:$kind');
    _maybeThrow();
    final coupon = OwnerCoupon(
      code: code,
      kind: kind,
      title: title,
      terms: terms ?? '',
      validUntil: validUntil ?? '',
      validityLabel: '',
      percentOff: percentOff ?? 0,
      maxDiscount: maxDiscount ?? 0,
      position: couponsList.length,
      uses: 0,
    );
    couponsList = [...couponsList, coupon];
    return coupon;
  }

  @override
  Future<OwnerCoupon> updateCoupon(
    String appId,
    String code, {
    String? title,
    String? kind,
    String? terms,
    String? validUntil,
    num? percentOff,
    num? maxDiscount,
  }) async {
    calls.add('updateCoupon:$code');
    _maybeThrow();
    final old = couponsList.firstWhere((c) => c.code == code);
    final coupon = OwnerCoupon(
      code: old.code,
      kind: kind ?? old.kind,
      title: title ?? old.title,
      terms: terms ?? old.terms,
      validUntil: validUntil ?? old.validUntil,
      validityLabel: old.validityLabel,
      percentOff: percentOff ?? old.percentOff,
      maxDiscount: maxDiscount ?? old.maxDiscount,
      position: old.position,
      uses: old.uses,
    );
    couponsList = [
      for (final c in couponsList) c.code == code ? coupon : c,
    ];
    return coupon;
  }

  @override
  Future<void> deleteCoupon(String appId, String code) async {
    calls.add('deleteCoupon:$code');
    _maybeThrow();
    couponsList = [
      for (final c in couponsList)
        if (c.code != code) c,
    ];
  }

  @override
  Future<Paged<LoyaltyMember>> members(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    calls.add('members:$page');
    _maybeThrow();
    return membersPage;
  }

  @override
  Future<LoyaltyMember> member(String appId, String userId) async {
    calls.add('member:$userId');
    _maybeThrow();
    return membersPage.items.first;
  }

  /// The member as the points call left them.
  LoyaltyMember? pointsResult;

  @override
  Future<LoyaltyMember> addMemberPoints(
    String appId,
    String userId, {
    required int delta,
    String? note,
  }) async {
    calls.add('points:$userId:$delta:${note ?? ''}');
    _maybeThrow();
    return pointsResult ?? membersPage.items.first;
  }
}

AppProject _app() => AppProject(
  id: 'app-1234',
  name: 'متجر ورد',
  templateId: 'store',
  // 'auth' is the accounts feature: the customers list the reviews page joins
  // a reviewer's name from is only the app's to call when it is there.
  components: const ['auth', 'store_catalog', 'store_cart', 'loyalty'],
  createdAt: 0,
);

OwnerBooking _booking({
  String customerId = 'u9',
  String customerName = 'منى',
  String customerPhone = '01000000009',
  BookingState state = BookingState.confirmed,
  int remaining = 225,
}) => OwnerBooking(
  id: 'b1',
  customerId: customerId,
  customerName: customerName,
  customerPhone: customerPhone,
  serviceId: 's1',
  serviceName: 'قص شعر',
  specialistName: 'سارة',
  venueName: 'فرع المهندسين',
  dateId: 'd1',
  dateLabel: 'الخميس ٢٧ نوفمبر',
  timeLabel: '١١:٣٠',
  period: 'morning',
  durationMin: 30,
  priceEgp: 300,
  payNowEgp: 75,
  remainingEgp: remaining,
  state: state,
  createdAt: '2026-11-24T10:00:00Z',
);

/// A page inside a scrollable body, with the dashboard's own tokens.
Widget _host(Widget Function(BuildContext) build) => MaterialApp(
  theme: Midnight.theme(MidnightTint.platform),
  home: Scaffold(
    body: SingleChildScrollView(
      child: Builder(builder: (ctx) => build(ctx)),
    ),
  ),
);

AppsStore _store() {
  final store = AppsStore.memory(api: MemoryAppsApi());
  addTearDown(store.dispose);
  return store;
}

void main() {
  testWidgets('the bookings table shows a row per booking, and a filter asks '
      'the server for that state', (tester) async {
    final fake = _FakeApi()
      ..bookingsPage = Paged(
        items: [_booking()],
        page: 0,
        size: 20,
        total: 1,
      );
    tester.view.physicalSize = const Size(1100, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        (ctx) => DashOwnerBookingsPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: fake,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('b1'), findsOneWidget);
    // The owner reads the customer's name, never the account id.
    expect(find.text('منى'), findsOneWidget);
    expect(find.text('01000000009'), findsOneWidget);
    expect(find.text('u9'), findsNothing);
    expect(find.text('قص شعر'), findsOneWidget);
    expect(find.text('الخميس ٢٧ نوفمبر — ١١:٣٠ ص'), findsOneWidget);
    expect(find.text('مؤكد'), findsWidgets);
    expect(fake.calls, ['bookings:all:0']);

    // «ملغي» asks the server for that one state, not for everything.
    await tester.tap(find.text('ملغي'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(fake.calls, ['bookings:all:0', 'bookings:canceled:0']);
  });

  testWidgets('a confirmed booking offers the three status actions, and one '
      'saves and reloads the row', (tester) async {
    final fake = _FakeApi()
      ..bookingsPage = Paged(
        items: [_booking()],
        page: 0,
        size: 20,
        total: 1,
      );
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        (ctx) => DashOwnerBookingsPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: fake,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // The verbs, not the state's own word: a button reading «ملغي» beside a
    // chip reading «ملغي» would not say what the click does.
    expect(find.text('خلّص الحجز'), findsOneWidget);
    expect(find.text('ما حضرش'), findsOneWidget);
    expect(find.text('إلغاء الحجز'), findsOneWidget);

    await tester.tap(find.text('خلّص الحجز'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(fake.calls, [
      'bookings:all:0',
      'setBookingStatus:b1:completed',
      'bookings:all:0',
    ]);
  });

  testWidgets('a final booking offers no status action at all', (tester) async {
    final fake = _FakeApi()
      ..bookingsPage = Paged(
        items: [_booking(state: BookingState.completed)],
        page: 0,
        size: 20,
        total: 1,
      );
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        (ctx) => DashOwnerBookingsPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: fake,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('حالة نهائية'), findsOneWidget);
    expect(find.text('خلّص الحجز'), findsNothing);
    expect(find.text('إلغاء الحجز'), findsNothing);
  });

  testWidgets('a refused status change shows the server\'s own words and '
      'keeps the table', (tester) async {
    final fake = _FakeApi()
      ..bookingsPage = Paged(
        items: [_booking()],
        page: 0,
        size: 20,
        total: 1,
      )
      ..statusError = const ApiException(
        'A completed booking can no longer change to canceled.',
        statusCode: 409,
        code: 'INVALID_TRANSITION',
      );
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        (ctx) => DashOwnerBookingsPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: fake,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('إلغاء الحجز'));
    await tester.pump(const Duration(milliseconds: 50));

    // The server's refusal is said in Arabic the owner can act on, and the
    // table stays where it is instead of vanishing behind an error screen.
    expect(
      find.text('هذه الحالة نهائية ولا يمكن تغييرها مجددًا. حدّث الصفحة واطّلع على الحالة الحالية.'),
      findsOneWidget,
    );
    expect(find.text('b1'), findsOneWidget);
  });

  testWidgets('the reviews page shows stars, tip, text and reply, and a reply '
      'is sent for the booking it belongs to', (tester) async {
    final fake = _FakeApi()
      ..reviewsPage = Paged(
        items: [
          const OwnerReview(<String, String>{
            'userId': 'u9',
            'stars': '2',
            'tipEgp': '5',
            'comment': 'خدمة حلوة',
            'createdAt': '2026-12-09T18:24:10Z',
            'bookingId': 'bk1',
            'reply': '',
          }),
        ],
        page: 0,
        size: 50,
        total: 1,
      )
      ..customersPage = const Paged(
        items: [
          OwnerCustomer(
            userId: 'u9',
            displayName: 'منى',
            email: 'mona@example.invalid',
          ),
        ],
        page: 0,
        size: 100,
        total: 1,
      );
    tester.view.physicalSize = const Size(1500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _host(
        (ctx) => DashReviewsAdminPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: fake,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('منى'), findsOneWidget);
    expect(find.text('٢ من ٥'), findsOneWidget);
    expect(find.text('٥ ج'), findsOneWidget);
    expect(find.text('خدمة حلوة'), findsOneWidget);
    expect(find.text('رد'), findsOneWidget);

    await tester.tap(find.text('رد'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.enterText(find.byType(TextField), 'شكرًا لتقييمك');
    await tester.pump();
    await tester.tap(find.text('حفظ الرد'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(fake.calls, contains('replyToReview:bk1:شكرًا لتقييمك'));
  });

  testWidgets('an app with no bookings says so instead of showing a table', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        (ctx) => DashOwnerBookingsPage(
          t: Dash.of(ctx),
          app: _app(),
          store: _store(),
          api: _FakeApi(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('لا توجد حجوزات على هذا التطبيق حتى الآن.'), findsOneWidget);
  });

  testWidgets('a booking opens in full from its own route', (tester) async {
    final fake = _FakeApi()
      ..bookingsPage = Paged(
        items: [_booking()],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerBookingsPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('b1'));
    await tester.pump(const Duration(milliseconds: 50));

    expect(fake.calls, contains('booking:b1'));
    expect(find.text('حجز b1'), findsOneWidget);
    expect(find.text('فرع المهندسين'), findsOneWidget);
    expect(find.text('٢٢٥ ج'), findsWidgets);
  });

  testWidgets('the coupons table shows the use count, and a coupon opens its '
      'uses', (tester) async {
    final fake = _FakeApi()
      ..couponsList = const [
        OwnerCoupon(
          code: 'SEASON30',
          title: '٣٠٪ خصم',
          terms: 'على كل الأحذية',
          validityLabel: 'ينتهي ١٥ ديسمبر',
          validUntil: '2026-12-15',
          kind: 'percent',
          percentOff: 30,
          maxDiscount: 100,
          position: 1,
          uses: 4,
        ),
        OwnerCoupon(
          code: 'FREESHIP',
          title: 'شحن مجاني',
          terms: '',
          validityLabel: '',
          validUntil: '',
          kind: 'amount',
          percentOff: 0,
          maxDiscount: 0,
          position: 2,
          uses: 0,
        ),
      ]
      ..uses = const [
        CouponUse(customerId: 'u1', usedAt: '2026-11-20T09:00:00Z'),
      ];
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerCouponsPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('SEASON30'), findsOneWidget);
    expect(find.text('٤'), findsOneWidget);
    // A coupon with no count in the answer prints a dash, never a zero.
    expect(find.text('—'), findsWidgets);

    // The row itself is no longer the tap target: the uses button is, so the
    // row can also carry its own edit and delete actions.
    await tester.tap(find.byKey(const Key('coupon.uses.SEASON30')));
    await tester.pump(const Duration(milliseconds: 50));
    // The dialog opens on its spinner, then draws what the route returned.
    await tester.pump(const Duration(milliseconds: 50));
    expect(fake.calls, contains('uses:SEASON30'));
    expect(find.text('u1'), findsOneWidget);
    expect(find.text('2026-11-20'), findsOneWidget);
  });

  testWidgets('the loyalty table shows each member with their balance', (
    tester,
  ) async {
    final fake = _FakeApi()
      ..membersPage = const Paged(
        items: [
          LoyaltyMember(
            customerId: 'u1',
            points: 120,
            lifetimePoints: 400,
          ),
        ],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerLoyaltyPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    // The row shows the account id the endpoint sends; no tier field exists.
    expect(find.text('u1'), findsOneWidget);
    expect(find.text('١٢٠'), findsOneWidget);
    expect(find.text('٤٠٠'), findsOneWidget);
    expect(fake.calls, ['members:0']);
  });

  testWidgets('a loyalty row shows the customer\'s name, not the account id', (
    tester,
  ) async {
    final fake = _FakeApi()
      ..membersPage = const Paged(
        items: [
          LoyaltyMember(
            customerId: 'au_123',
            points: 40,
            lifetimePoints: 40,
            displayName: 'منى',
            email: 'mona@example.com',
          ),
          LoyaltyMember(customerId: 'au_456', points: 0, lifetimePoints: 0),
        ],
        page: 0,
        size: 20,
        total: 2,
      );
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerLoyaltyPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('منى'), findsOneWidget);
    expect(find.text('au_123'), findsNothing);
    // No name and no email: the id is all there is to show.
    expect(find.text('au_456'), findsOneWidget);
  });

  testWidgets('the owner adds points to a member from the sheet', (
    tester,
  ) async {
    final fake = _FakeApi()
      ..membersPage = const Paged(
        items: [
          LoyaltyMember(customerId: 'u1', points: 120, lifetimePoints: 400),
        ],
        page: 0,
        size: 20,
        total: 1,
      )
      ..pointsResult = const LoyaltyMember(
        customerId: 'u1',
        points: 170,
        lifetimePoints: 450,
      );
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerLoyaltyPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.text('u1'));
    await tester.pump(const Duration(milliseconds: 50));

    await tester.enterText(
      find.byKey(const Key('owner.loyalty.amount')),
      '50',
    );
    await tester.enterText(
      find.byKey(const Key('owner.loyalty.note')),
      'مكافأة',
    );
    await tester.tap(find.byKey(const Key('owner.loyalty.add')));
    await tester.pump(const Duration(milliseconds: 50));

    expect(fake.calls, contains('points:u1:50:مكافأة'));
    // The balance on screen is the one the server answered with.
    expect(find.text('تمت الإضافة. الرصيد بقى ١٧٠.'), findsOneWidget);

    // A deduction goes out as a negative delta on the same route.
    await tester.enterText(find.byKey(const Key('owner.loyalty.amount')), '30');
    await tester.tap(find.byKey(const Key('owner.loyalty.deduct')));
    await tester.pump(const Duration(milliseconds: 50));
    expect(fake.calls, contains('points:u1:-30:مكافأة'));
  });

  testWidgets('a refused route shows the server\'s own words and retries', (
    tester,
  ) async {
    final fake = _FakeApi()
      ..error = const ApiException(
        'التطبيق ده مش ملكك.',
        statusCode: 403,
        code: 'FORBIDDEN',
      );
    await tester.pumpWidget(
      MaterialApp(
        theme: Midnight.theme(MidnightTint.platform),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (ctx) => DashOwnerBookingsPage(
                t: Dash.of(ctx),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: fake,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('التطبيق ده مش ملكك.'), findsOneWidget);

    fake.error = null;
    fake.bookingsPage = Paged(
      items: [_booking()],
      page: 0,
      size: 20,
      total: 1,
    );
    await tester.tap(find.text('حاول مجددًا'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(fake.calls.length, 2);
    expect(find.text('b1'), findsOneWidget);
  });
}
