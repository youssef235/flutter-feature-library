import 'package:app_core/app_core.dart';

import 'apps_api.dart' show HttpAppsApi;
import 'apps_store.dart';
import 'store_admin_api.dart' show Paged;

/// The owner's read-only views over the app's own data: the bookings it took,
/// the coupons it offers, and the loyalty members it has.
///
/// Three separate endpoint families (`booking-admin`, `store-admin` coupons,
/// `loyalty-admin`), one client and one session token. Every route is scoped to
/// an app the caller owns; a route that is not the owner's answers 403, and the
/// pages say so instead of showing an empty table.
///
/// The pages are built before the backend routes are live, so a field the
/// server has not named yet reads as empty here instead of throwing: the row
/// shows a dash, and nothing is invented for it.
abstract interface class OwnerAdminApi {
  /// `GET /api/v1/booking-admin/{appId}/bookings?status=&page=&size=`.
  /// [state] is one of confirmed / canceled / completed; null asks for all of
  /// them (no `status` parameter at all, because anything else is a 400).
  Future<Paged<OwnerBooking>> bookings(
    String appId, {
    BookingState? state,
    int page = 0,
    int size = 20,
  });

  /// `GET /api/v1/booking-admin/{appId}/bookings/{bookingId}`.
  Future<OwnerBooking> booking(String appId, String bookingId);

  /// `GET /api/v1/store-admin/{appId}/coupons`: every coupon with the number of
  /// times its code was used.
  Future<List<OwnerCoupon>> coupons(String appId);

  /// `GET /api/v1/store-admin/{appId}/coupons/{code}/uses?limit=`.
  Future<List<CouponUse>> couponUses(
    String appId,
    String code, {
    int limit = 50,
  });

  /// `GET /api/v1/loyalty-admin/{appId}/members?page=&size=`, highest points
  /// first.
  Future<Paged<LoyaltyMember>> members(
    String appId, {
    int page = 0,
    int size = 20,
  });

  /// `GET /api/v1/loyalty-admin/{appId}/members/{userId}`.
  Future<LoyaltyMember> member(String appId, String userId);
}

/// The admin endpoints over the dashboard's own client, so they carry the same
/// session token. Null when the store has no HTTP api (a memory-only store in a
/// test), so a page can say so instead of throwing.
OwnerAdminApi? ownerApiOf(AppsStore store) {
  final api = store.api;
  return api is HttpAppsApi ? HttpOwnerAdminApi(api.client) : null;
}

/// The three states `booking-admin` accepts in `status`. Anything else is a
/// 400, so nothing else is ever sent.
enum BookingState {
  confirmed('confirmed', 'مؤكد'),
  canceled('canceled', 'ملغي'),
  completed('completed', 'مكتمل'),
  unknown('', '—');

  const BookingState(this.wire, this.label);

  /// The value the endpoint accepts. Empty for [unknown]: never sent.
  final String wire;

  /// The word the table shows.
  final String label;

  static BookingState parse(Object? raw) => switch (raw) {
    String s => switch (s.trim().toLowerCase()) {
      'confirmed' => confirmed,
      'canceled' || 'cancelled' => canceled,
      'completed' => completed,
      _ => unknown,
    },
    _ => unknown,
  };
}

/// One booking as the owner sees it: who booked, what, with whom and when, and
/// what is left to collect.
class OwnerBooking {
  const OwnerBooking({
    required this.id,
    required this.number,
    required this.customerId,
    required this.customerName,
    required this.serviceName,
    required this.specialistName,
    required this.venueName,
    required this.dateLabel,
    required this.timeLabel,
    required this.period,
    required this.durationMin,
    required this.priceEgp,
    required this.payNowEgp,
    required this.remainingEgp,
    required this.paymentChoice,
    required this.state,
    required this.createdAt,
  });

  final String id;

  /// The number the customer quotes, e.g. `BK-1042`.
  final String number;

  /// The customer's account id. Shown as-is when the server sends no name.
  final String customerId;
  final String customerName;

  final String serviceName;
  final String specialistName;
  final String venueName;

  /// Ready Arabic labels from the server, the same ones the customer's app
  /// shows: `الخميس ٢٧ نوفمبر` and `١١:٣٠`.
  final String dateLabel;
  final String timeLabel;
  final String period;

  final int durationMin;
  final int priceEgp;
  final int payNowEgp;
  final int remainingEgp;

  /// `deposit` / `full` / `on_site`, as the booking recorded it.
  final String paymentChoice;
  final BookingState state;

  /// ISO instant, or the server's own label. Shown, never parsed into a date.
  final String createdAt;

  /// Who to show in the customer column: the name, else the id, else a dash.
  String get customer {
    if (customerName.isNotEmpty) return customerName;
    if (customerId.isNotEmpty) return customerId;
    return '—';
  }

  /// `الخميس ٢٧ نوفمبر — ١١:٣٠ ص`, from the two labels the server sends.
  String get when {
    final suffix = switch (period) {
      'morning' => 'ص',
      'evening' || 'afternoon' => 'م',
      _ => '',
    };
    final time = suffix.isEmpty ? timeLabel : '$timeLabel $suffix';
    if (dateLabel.isEmpty) return time.isEmpty ? '—' : time;
    if (time.isEmpty) return dateLabel;
    return '$dateLabel — $time';
  }

  static OwnerBooking fromJson(Map<String, dynamic> j) => OwnerBooking(
    id: _s(j, ['id', 'bookingId']),
    number: _s(j, ['number', 'bookingNumber', 'code']),
    customerId: _s(j, ['userId', 'customerId', 'clientId']),
    customerName: _s(j, ['customerName', 'userName', 'clientName', 'name']),
    serviceName: _s(j, ['serviceName', 'service']),
    specialistName: _s(j, ['specialistName', 'specialist']),
    venueName: _s(j, ['venueName', 'venue', 'branchName']),
    dateLabel: _s(j, ['dateLabel', 'date']),
    timeLabel: _s(j, ['timeLabel', 'time']),
    period: _s(j, ['period']),
    durationMin: _i(j, ['durationMin', 'duration']),
    priceEgp: _i(j, ['priceEgp', 'price']),
    payNowEgp: _i(j, ['payNowEgp', 'paidEgp']),
    remainingEgp: _i(j, ['remainingEgp', 'dueEgp']),
    paymentChoice: _s(j, ['paymentChoice', 'payment']),
    state: BookingState.parse(_at(j, ['status', 'state'])),
    createdAt: _s(j, ['createdAt', 'created']),
  );
}

/// One coupon the app offers, with how many times its code was used.
class OwnerCoupon {
  const OwnerCoupon({
    required this.code,
    required this.title,
    required this.terms,
    required this.validityLabel,
    required this.validUntil,
    required this.uses,
  });

  final String code;
  final String title;
  final String terms;

  /// Ready Arabic line from the server: `صالح حتى الخميس ٢٧ نوفمبر`.
  final String validityLabel;

  /// `YYYY-MM-DD`, kept as the server sent it.
  final String validUntil;

  /// How many times the code was used, or null when the server did not send a
  /// count: the page shows a dash rather than a zero it did not read.
  final int? uses;

  static OwnerCoupon fromJson(Map<String, dynamic> j) => OwnerCoupon(
    code: _s(j, ['code', 'couponCode']),
    title: _s(j, ['title', 'name']),
    terms: _s(j, ['terms', 'description']),
    validityLabel: _s(j, ['validityLabel', 'validity']),
    validUntil: _s(j, ['validUntil', 'expiresAt']),
    uses: _optI(j, [
      'uses',
      'usageCount',
      'usedCount',
      'timesUsed',
      'useCount',
      'count',
    ]),
  );
}

/// One recorded use of a coupon code.
class CouponUse {
  const CouponUse({required this.customerId, required this.usedAt});

  final String customerId;

  /// ISO instant or the server's label; shown, never parsed.
  final String usedAt;

  static CouponUse fromJson(Map<String, dynamic> j) => CouponUse(
    customerId: _s(j, ['userId', 'customerId', 'clientId']),
    usedAt: _s(j, ['usedAt', 'at', 'createdAt', 'date']),
  );
}

/// One loyalty member: their balance and what they earned in total.
class LoyaltyMember {
  const LoyaltyMember({
    required this.customerId,
    required this.customerName,
    required this.points,
    required this.lifetimePoints,
    required this.tierLabel,
    required this.updatedAt,
  });

  final String customerId;
  final String customerName;

  /// The balance they can spend.
  final int points;

  /// Everything they ever earned, which is what the tier is based on.
  final int lifetimePoints;

  /// The server's own tier name, empty when it sends none.
  final String tierLabel;
  final String updatedAt;

  String get customer {
    if (customerName.isNotEmpty) return customerName;
    if (customerId.isNotEmpty) return customerId;
    return '—';
  }

  static LoyaltyMember fromJson(Map<String, dynamic> j) => LoyaltyMember(
    customerId: _s(j, ['userId', 'customerId', 'id']),
    customerName: _s(j, ['customerName', 'userName', 'name']),
    points: _i(j, ['points', 'balance', 'currentPoints']),
    lifetimePoints: _i(j, ['lifetimePoints', 'totalPoints', 'earnedPoints']),
    tierLabel: _s(j, ['tierLabel', 'tier', 'tierName']),
    updatedAt: _s(j, ['updatedAt', 'lastActivityAt', 'createdAt']),
  );
}

/// The real client.
final class HttpOwnerAdminApi implements OwnerAdminApi {
  HttpOwnerAdminApi(this._client);

  final HttpApiClient _client;

  static String _base(String family, String appId) =>
      '/api/v1/$family/${Uri.encodeComponent(appId)}';

  @override
  Future<Paged<OwnerBooking>> bookings(
    String appId, {
    BookingState? state,
    int page = 0,
    int size = 20,
  }) async {
    final status = state == null || state.wire.isEmpty
        ? ''
        : '&status=${Uri.encodeComponent(state.wire)}';
    final body = await _client.getJson(
      '${_base('booking-admin', appId)}/bookings?page=$page&size=$size$status',
    );
    return _page(body, OwnerBooking.fromJson, page, size);
  }

  @override
  Future<OwnerBooking> booking(String appId, String bookingId) async =>
      OwnerBooking.fromJson(
        await _client.getJson(
          '${_base('booking-admin', appId)}/bookings/'
          '${Uri.encodeComponent(bookingId)}',
        ),
      );

  @override
  Future<List<OwnerCoupon>> coupons(String appId) async {
    final body = await _client.getJsonAny('${_base('store-admin', appId)}/coupons');
    return _list(body, OwnerCoupon.fromJson, ['items', 'coupons']);
  }

  @override
  Future<List<CouponUse>> couponUses(
    String appId,
    String code, {
    int limit = 50,
  }) async {
    final body = await _client.getJsonAny(
      '${_base('store-admin', appId)}/coupons/'
      '${Uri.encodeComponent(code)}/uses?limit=$limit',
    );
    return _list(body, CouponUse.fromJson, ['items', 'uses']);
  }

  @override
  Future<Paged<LoyaltyMember>> members(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    final body = await _client.getJson(
      '${_base('loyalty-admin', appId)}/members?page=$page&size=$size',
    );
    return _page(body, LoyaltyMember.fromJson, page, size);
  }

  @override
  Future<LoyaltyMember> member(String appId, String userId) async =>
      LoyaltyMember.fromJson(
        await _client.getJson(
          '${_base('loyalty-admin', appId)}/members/'
          '${Uri.encodeComponent(userId)}',
        ),
      );
}

/// `{items, page, size, total}`, the envelope every paged admin route returns.
Paged<T> _page<T>(
  Map<String, dynamic> body,
  T Function(Map<String, dynamic>) parse,
  int page,
  int size,
) {
  final raw = body['items'];
  final items = <T>[
    if (raw is List)
      for (final e in raw)
        if (e is Map<String, dynamic>) parse(e),
  ];
  return Paged<T>(
    items: items,
    page: body['page'] is num ? (body['page'] as num).toInt() : page,
    size: body['size'] is num ? (body['size'] as num).toInt() : size,
    total: body['total'] is num ? (body['total'] as num).toInt() : items.length,
  );
}

/// A bare list, or a list inside the named envelope keys. The coupon routes
/// are not paged, and which shape they use is not settled yet.
List<T> _list<T>(
  Object? body,
  T Function(Map<String, dynamic>) parse,
  List<String> keys,
) {
  final raw = switch (body) {
    List l => l,
    Map<String, dynamic> m => () {
      for (final k in keys) {
        final v = m[k];
        if (v is List) return v;
      }
      return const <Object?>[];
    }(),
    _ => const <Object?>[],
  };
  return [
    for (final e in raw)
      if (e is Map<String, dynamic>) parse(e),
  ];
}

Object? _at(Map<String, dynamic> j, List<String> keys) {
  for (final k in keys) {
    final v = j[k];
    if (v != null) return v;
  }
  return null;
}

String _s(Map<String, dynamic> j, List<String> keys) => switch (_at(j, keys)) {
  String s => s.trim(),
  num n => '$n',
  _ => '',
};

int _i(Map<String, dynamic> j, List<String> keys) => _optI(j, keys) ?? 0;

int? _optI(Map<String, dynamic> j, List<String> keys) => switch (_at(j, keys)) {
  num n => n.toInt(),
  String s => int.tryParse(s.trim()),
  _ => null,
};
