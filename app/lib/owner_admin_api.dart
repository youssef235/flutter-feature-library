import 'dart:typed_data';

import 'package:app_core/app_core.dart';

import 'apps_api.dart' show HttpAppsApi;
import 'apps_store.dart';
import 'store_admin_api.dart' show Paged;

/// The owner's read-only views over the app's own data: the orders it took,
/// its customers, its reviews, its numbers, its team and roles, its bookings,
/// its coupons and its loyalty members.
///
/// Every route is scoped to an app the caller owns; a route that is not the
/// owner's answers 403, and the pages say so instead of showing an empty table.
///
/// The field names here are the ones the backend published and a real call
/// returned, read by their exact name. A field the server leaves out reads as
/// empty and the row shows a dash; nothing is guessed from a second spelling.
abstract interface class OwnerAdminApi {
  /// `GET /api/v1/owner-admin/{appId}/orders` —
  /// `{items:[{source, id, number, status, total, userId, placedAt}], page, size, total}`.
  Future<Paged<OwnerOrder>> orders(
    String appId, {
    int page = 0,
    int size = 20,
  });

  /// `PATCH /api/v1/owner-admin/{appId}/orders/{orderId}/status` with
  /// `{"status": "PREPARING"|"ON_THE_WAY"|"DELIVERED"|"CANCELED"}`.
  /// Answers the order as the server now holds it. An order is a financial
  /// record: this is the only way its state changes, and there is no delete.
  Future<OwnerOrder> setOrderStatus(
    String appId,
    String orderId,
    OrderStatus status,
  );

  /// `GET /api/v1/store-admin/{appId}/orders/{orderId}/prescription` — the
  /// image the customer sent, as bytes behind the platform token. Read only
  /// when the owner opens it; the list carries [OwnerOrder.hasPrescription]
  /// and never an image.
  Future<Uint8List> orderPrescription(String appId, String orderId);

  /// `DELETE /api/v1/store-admin/{appId}/orders/{orderId}/prescription` — the
  /// owner removes the photo once the pharmacy is done with it. A prescription
  /// is health data: it does not sit on the server after it was used, and the
  /// server also deletes anything past its retention window.
  Future<void> deleteOrderPrescription(String appId, String orderId);

  /// `GET /api/v1/owner-admin/{appId}/customers` —
  /// `{items:[{userId, displayName, email}], page, size, total}`.
  Future<Paged<OwnerCustomer>> customers(
    String appId, {
    int page = 0,
    int size = 20,
  });

  /// `GET /api/v1/owner-admin/{appId}/reviews` — same envelope. The server
  /// has published no item fields yet, so a row keeps whatever it sent.
  Future<Paged<OwnerReview>> reviews(
    String appId, {
    int page = 0,
    int size = 20,
  });

  /// `PATCH /api/v1/booking-admin/{appId}/bookings/{id}/status` with
  /// `{status}`. A final booking (completed / canceled / no-show) answers
  /// 409 INVALID_TRANSITION, so nothing is offered out of it.
  Future<OwnerBooking> setBookingStatus(
    String appId,
    String bookingId,
    BookingState status,
  );

  /// `POST /api/v1/booking-admin/{appId}/reviews/{id}/reply` with `{reply}`.
  /// A booking review is identified by its booking's id.
  Future<OwnerReview> replyToReview(
    String appId,
    String reviewId,
    String text,
  );

  /// `GET /api/v1/owner-admin/{appId}/reports/summary` —
  /// `{customers, orders, bookings, reviews}`.
  Future<OwnerSummary> summary(String appId);

  /// `GET /api/v1/owner-admin/{appId}/team` — a bare array of
  /// `{id, email, displayName, role, createdAt}`.
  Future<List<OwnerTeamMember>> team(String appId);

  /// `GET /api/v1/owner-admin/{appId}/roles` — a bare array of
  /// `{id, label, assignable, note}`.
  Future<List<OwnerRole>> roles(String appId);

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

  /// `GET /api/v1/store-admin/{appId}/coupons` — a bare array.
  Future<List<OwnerCoupon>> coupons(String appId);

  /// `GET /api/v1/store-admin/{appId}/coupons/{code}/uses?limit=`.
  Future<List<CouponUse>> couponUses(
    String appId,
    String code, {
    int limit = 50,
  });

  /// `POST /api/v1/store-admin/{appId}/coupons` — creates one coupon.
  ///
  /// [kind] decides which app reads it (`store` / `food`); the server answers
  /// `food` when it is left out, and a store app then never shows the coupon.
  Future<OwnerCoupon> createCoupon(
    String appId, {
    required String code,
    required String title,
    required String kind,
    String? terms,
    String? validUntil,
    num? percentOff,
    num? maxDiscount,
  });

  /// `PUT /api/v1/store-admin/{appId}/coupons/{code}` — only the fields given.
  Future<OwnerCoupon> updateCoupon(
    String appId,
    String code, {
    String? title,
    String? kind,
    String? terms,
    String? validUntil,
    num? percentOff,
    num? maxDiscount,
  });

  /// `DELETE /api/v1/store-admin/{appId}/coupons/{code}` — 204 on success.
  Future<void> deleteCoupon(String appId, String code);

  /// `GET /api/v1/loyalty-admin/{appId}/members?page=&size=`.
  Future<Paged<LoyaltyMember>> members(
    String appId, {
    int page = 0,
    int size = 20,
  });

  /// `GET /api/v1/loyalty-admin/{appId}/members/{userId}`.
  Future<LoyaltyMember> member(String appId, String userId);

  /// `POST /api/v1/loyalty-admin/{appId}/members/{userId}/points` — the owner
  /// adds ([delta] positive) or deducts (negative) a member's points. The
  /// movement is written to their history. Answers the balance after it.
  Future<LoyaltyMember> addMemberPoints(
    String appId,
    String userId, {
    required int delta,
    String? note,
  });

  /// `GET /api/v1/store-admin/{appId}/shipping-cities` — a bare array of
  /// `{id, name, price, position}`, in the order the owner added them. An
  /// empty array means no city yet, and delivery then has no price to charge.
  Future<List<ShippingCity>> shippingCities(String appId);

  /// `POST /api/v1/store-admin/{appId}/shipping-cities` with
  /// `{"name": "الجيزة", "price": 30}` — 201 with the whole city, id included.
  Future<ShippingCity> createShippingCity(
    String appId, {
    required String name,
    required num price,
  });

  /// `PUT /api/v1/store-admin/{appId}/shipping-cities/{cityId}` — a partial
  /// body, 200 with the whole city after the change.
  Future<ShippingCity> updateShippingCity(
    String appId,
    String cityId, {
    String? name,
    num? price,
  });

  /// `DELETE /api/v1/store-admin/{appId}/shipping-cities/{cityId}` — 204, no
  /// body. Orders already placed keep the city name they were charged.
  Future<void> deleteShippingCity(String appId, String cityId);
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
  noShow('no_show', 'ماتحضرش'),
  unknown('', '—');

  const BookingState(this.wire, this.label);

  /// The value the endpoint accepts. Empty for [unknown]: never sent.
  final String wire;

  /// The word the table shows.
  final String label;

  /// The button that moves a booking into this state. A verb, not the state's
  /// own word: a button reading «ملغي» next to a chip reading «ملغي» says
  /// nothing about what the click does.
  String get actionLabel => switch (this) {
    completed => 'خلّص الحجز',
    noShow => 'ما حضرش',
    canceled => 'إلغاء الحجز',
    confirmed => 'تأكيد',
    unknown => '—',
  };

  /// A final state never changes again: the server answers 409, so the
  /// dashboard offers no action on a row that is already final.
  bool get isFinal =>
      this == completed || this == canceled || this == noShow;

  /// The actions an owner may take on a booking in this state, in the order
  /// the row shows them. A final booking offers none.
  List<BookingState> get actions => isFinal
      ? const []
      : const [BookingState.completed, BookingState.noShow, BookingState.canceled];

  static BookingState parse(Object? raw) => switch (raw) {
    String s => switch (s.trim().toLowerCase()) {
      'confirmed' => confirmed,
      'canceled' => canceled,
      'completed' => completed,
      'no_show' || 'noshow' => noShow,
      _ => unknown,
    },
    _ => unknown,
  };
}

/// One city the owner delivers to, with the price that goes with it. The
/// server owns the order: the list comes back in the order it was added and
/// there is no reordering route.
class ShippingCity {
  const ShippingCity({
    required this.id,
    required this.name,
    required this.price,
    required this.position,
  });

  final String id;
  final String name;

  /// Pounds, two decimals on screen. The server sends a number.
  final num price;
  final int position;

  /// `٣٠٫٠٠` — the price as the owner typed it, in Arabic digits.
  String get priceLabel => price.toStringAsFixed(2);

  static ShippingCity fromJson(Map<String, dynamic> j) => ShippingCity(
    id: _str(j, 'id'),
    name: _str(j, 'name'),
    price: _num(j, 'price'),
    position: _int(j, 'position'),
  );
}

/// The four states an order moves through, in the words the server accepts.
/// A new order starts [preparing]; [delivered] and [canceled] are final, so
/// nothing is ever offered out of them.
enum OrderStatus {
  // The customer's own word for PREPARING (the app's order card says
  // «قيد التحضير»): the owner must read the same status the buyer reads.
  preparing('PREPARING', 'قيد التحضير'),
  onTheWay('ON_THE_WAY', 'في الطريق'),
  delivered('DELIVERED', 'تم التسليم'),
  canceled('CANCELED', 'ملغية');

  const OrderStatus(this.wire, this.label);

  /// The value the endpoint accepts. Never a spelling of our own.
  final String wire;

  /// The word the row shows.
  final String label;

  static OrderStatus? parse(Object? raw) => switch (raw) {
    String s => switch (s.trim().toUpperCase()) {
      // The restaurant backend says CONFIRMED for an order it accepted and
      // is preparing; the store says PREPARING. Both are the customer's
      // «قيد التحضير», and features/orders maps them the same way, so the
      // owner never reads a raw English enum in the table.
      'CONFIRMED' || 'PREPARING' => preparing,
      'ON_THE_WAY' => onTheWay,
      'DELIVERED' => delivered,
      // The store spells the cancellation with one L, the restaurant with two.
      'CANCELED' || 'CANCELLED' => canceled,
      _ => null,
    },
    _ => null,
  };

  /// What the server accepts from this state. Empty means the order is
  /// finished and the row offers no action at all.
  List<OrderStatus> get next => switch (this) {
    preparing => const [onTheWay, canceled],
    onTheWay => const [delivered, canceled],
    delivered || canceled => const [],
  };
}

/// One order the app took, from either side of the platform (`store` or
/// `restaurant`).
class OwnerOrder {
  const OwnerOrder({
    required this.source,
    required this.id,
    required this.number,
    required this.status,
    required this.total,
    required this.customerId,
    required this.placedAt,
    this.customerName = '',
    this.customerPhone = '',
    this.hasPrescription = false,
  });

  /// `store` or `restaurant`.
  final String source;
  final String id;

  /// The number the customer quotes.
  final String number;
  final String status;
  final num total;

  /// The account id. Kept for links; the table shows the name.
  final String customerId;

  /// `customer: {name, phone}`. Empty when the server sends no customer block
  /// (an older server sends the id in `customer`, which is not a name).
  final String customerName;
  final String customerPhone;

  /// True when the customer sent a prescription with this order. The list
  /// carries the flag, never the image: the bytes are read only when the
  /// owner opens it.
  final bool hasPrescription;

  /// ISO instant, shown as the server sent it.
  final String placedAt;

  String get sourceLabel => switch (source) {
    'store' => 'متجر',
    'restaurant' => 'مطعم',
    _ => source.isEmpty ? '—' : source,
  };

  static OwnerOrder fromJson(Map<String, dynamic> j) => OwnerOrder(
    source: _str(j, 'source'),
    // The prescription route takes the composite id (userId:number), and the
    // lists do not all spell it the same way: `orderId` on the store-admin
    // list, `id` on the owner-admin one. Read whichever is there, never the
    // number the customer sees.
    id: _str(j, 'orderId').isNotEmpty ? _str(j, 'orderId') : _str(j, 'id'),
    number: _str(j, 'number'),
    status: _str(j, 'status'),
    total: _num(j, 'total'),
    customerId: _str(j, 'userId'),
    placedAt: _str(j, 'placedAt'),
    customerName: _str(_map(j, 'customer'), 'name'),
    customerPhone: _str(_map(j, 'customer'), 'phone'),
    hasPrescription: j['hasPrescription'] == true,
  );

  /// The PATCH answer: the same order under the names that route uses —
  /// `orderId` for the id, `placedOn` for the date, and no `source` at all.
  static OwnerOrder fromStatusJson(Map<String, dynamic> j) => OwnerOrder(
    source: _str(j, 'source'),
    id: _str(j, 'orderId'),
    number: _str(j, 'number'),
    status: _str(j, 'status'),
    total: _num(j, 'total'),
    customerId: _str(j, 'userId'),
    placedAt: _str(j, 'placedOn'),
    customerName: _str(_map(j, 'customer'), 'name'),
    customerPhone: _str(_map(j, 'customer'), 'phone'),
  );
}

/// One customer of the app.
class OwnerCustomer {
  const OwnerCustomer({
    required this.userId,
    required this.displayName,
    required this.email,
    this.phone = '',
  });

  final String userId;
  final String displayName;
  final String email;

  /// The number he signed up with, empty when he signed up with an email and
  /// left no number.
  final String phone;

  /// The name, else the email, else the id, else a dash.
  String get name {
    if (displayName.isNotEmpty) return displayName;
    if (email.isNotEmpty) return email;
    return userId.isEmpty ? '—' : userId;
  }

  /// The number, or a dash when there is none: the owner's screens show a
  /// dash, never a gap, so he can see the app simply has no number for him.
  String get phoneOrDash => phone.isEmpty ? '—' : phone;

  /// What a customer column shows: the name, then the number or a dash.
  String get label => '$name · $phoneOrDash';

  static OwnerCustomer fromJson(Map<String, dynamic> j) => OwnerCustomer(
    userId: _str(j, 'userId'),
    displayName: _str(j, 'displayName'),
    email: _str(j, 'email'),
    phone: _str(j, 'phone'),
  );
}

/// One review, kept exactly as the server sent it: the item's own fields have
/// not been published, so nothing here names them.
class OwnerReview {
  const OwnerReview(this.fields);

  /// The item's own keys and values, in the order the server sent them.
  final Map<String, String> fields;

  bool get isEmpty => fields.isEmpty;

  /// The review's own id. A booking review is identified by its booking, an
  /// order review by its order.
  String get id => fields['bookingId'] ?? fields['orderId'] ?? '';

  int get stars => int.tryParse(fields['stars'] ?? '') ?? 0;
  String get comment => fields['comment'] ?? '';

  /// The owner's own answer, empty until he writes one.
  String get reply => fields['reply'] ?? '';

  /// The tip the customer left, in pounds.
  num get tipEgp => num.tryParse(fields['tipEgp'] ?? '') ?? 0;

  String get userId => fields['userId'] ?? '';

  /// ISO instant, shown as the server sent it.
  String get createdAt => fields['createdAt'] ?? '';

  /// How long ago, written by the server for a store review. A store review
  /// has no stored instant (the rows carry none and no migration is coming),
  /// so the server sends the words instead of a date the dashboard cannot
  /// build. Empty on a booking review, which keeps its own instant.
  String get ago => fields['ago'] ?? '';

  bool get hidden => fields['hidden'] == 'true';

  static OwnerReview fromJson(Map<String, dynamic> j) => OwnerReview({
    for (final e in j.entries)
      if (e.value != null && e.value is! Map && e.value is! List)
        e.key: '${e.value}'.trim(),
  });
}

/// The four numbers the reports summary carries.
class OwnerSummary {
  const OwnerSummary({
    required this.customers,
    required this.orders,
    required this.bookings,
    required this.reviews,
  });

  final int customers;
  final int orders;
  final int bookings;
  final int reviews;

  static OwnerSummary fromJson(Map<String, dynamic> j) => OwnerSummary(
    customers: _int(j, 'customers'),
    orders: _int(j, 'orders'),
    bookings: _int(j, 'bookings'),
    reviews: _int(j, 'reviews'),
  );
}

/// One person on the owner's team.
class OwnerTeamMember {
  const OwnerTeamMember({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    required this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;

  /// The role id the member holds; the roles page turns it into its label.
  final String role;
  final String createdAt;

  String get name {
    if (displayName.isNotEmpty) return displayName;
    if (email.isNotEmpty) return email;
    return id.isEmpty ? '—' : id;
  }

  static OwnerTeamMember fromJson(Map<String, dynamic> j) => OwnerTeamMember(
    id: _str(j, 'id'),
    email: _str(j, 'email'),
    displayName: _str(j, 'displayName'),
    role: _str(j, 'role'),
    createdAt: _str(j, 'createdAt'),
  );
}

/// One role the owner can hand out.
class OwnerRole {
  const OwnerRole({
    required this.id,
    required this.label,
    required this.assignable,
    required this.note,
  });

  final String id;
  final String label;

  /// Whether this role can be given to someone; the server decides.
  final bool assignable;
  final String note;

  static OwnerRole fromJson(Map<String, dynamic> j) => OwnerRole(
    id: _str(j, 'id'),
    label: _str(j, 'label'),
    assignable: _bool(j, 'assignable'),
    note: _str(j, 'note'),
  );
}

/// One booking as the owner sees it.
class OwnerBooking {
  const OwnerBooking({
    required this.id,
    required this.customerId,
    required this.serviceId,
    required this.serviceName,
    required this.specialistName,
    required this.venueName,
    required this.dateId,
    required this.dateLabel,
    required this.timeLabel,
    required this.period,
    this.periodLabel = '',
    required this.durationMin,
    required this.priceEgp,
    required this.payNowEgp,
    required this.remainingEgp,
    required this.state,
    required this.createdAt,
    this.customerName = '',
    this.customerPhone = '',
  });

  final String id;

  /// The customer's account id. Kept for links; the table shows the name.
  final String customerId;

  /// The name and phone the server joins onto the booking for the owner,
  /// `customer: {name, phone}`. Empty when the server sends no customer block
  /// or leaves one of the two null; the table draws a dash for it.
  final String customerName;
  final String customerPhone;

  final String serviceId;
  final String serviceName;
  final String specialistName;
  final String venueName;

  /// The slot's own id, kept for the detail link.
  final String dateId;

  /// Ready Arabic labels from the server, the same ones the customer's app
  /// shows: `الخميس ٢٧ نوفمبر` and `١١:٣٠`.
  final String dateLabel;
  final String timeLabel;
  final String period;

  /// The server's own word for the half of the day («ظهرًا») when it sends
  /// one; empty means the app words [period] itself.
  final String periodLabel;

  final int durationMin;
  final int priceEgp;
  final int payNowEgp;
  final int remainingEgp;

  final BookingState state;

  /// ISO instant, shown as the server sent it.
  final String createdAt;

  /// `الخميس ٢٧ نوفمبر — ١١:٣٠ ص`, from the two labels the server sends.
  String get when {
    final label = periodLabel.trim();
    final suffix = label.isNotEmpty
        ? label
        : switch (period) {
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
    id: _str(j, 'id'),
    customerId: _str(j, 'userId'),
    serviceId: _str(j, 'serviceId'),
    serviceName: _str(j, 'serviceName'),
    specialistName: _str(j, 'specialistName'),
    venueName: _str(j, 'venueName'),
    dateId: _str(j, 'dateId'),
    dateLabel: _str(j, 'dateLabel'),
    timeLabel: _str(j, 'timeLabel'),
    period: _str(j, 'period'),
    periodLabel: _str(j, 'periodLabel'),
    durationMin: _int(j, 'durationMin'),
    priceEgp: _int(j, 'priceEgp'),
    payNowEgp: _int(j, 'payNowEgp'),
    remainingEgp: _int(j, 'remainingEgp'),
    state: BookingState.parse(j['status']),
    createdAt: _str(j, 'createdAt'),
    customerName: _str(_map(j, 'customer'), 'name'),
    customerPhone: _str(_map(j, 'customer'), 'phone'),
  );
}

/// One coupon the app offers, with how many times its code was used.
class OwnerCoupon {
  const OwnerCoupon({
    required this.code,
    required this.kind,
    required this.title,
    required this.terms,
    required this.validUntil,
    required this.validityLabel,
    required this.percentOff,
    required this.maxDiscount,
    required this.position,
    required this.uses,
  });

  final String code;

  /// `percent` / `amount`, as the coupon was created.
  final String kind;
  final String title;
  final String terms;

  /// `YYYY-MM-DD`, kept as the server sent it.
  final String validUntil;

  /// Ready Arabic line from the server: `صالح حتى الخميس ٢٧ نوفمبر`.
  final String validityLabel;

  final num percentOff;
  final num maxDiscount;
  final int position;
  final int uses;

  static OwnerCoupon fromJson(Map<String, dynamic> j) => OwnerCoupon(
    code: _str(j, 'code'),
    kind: _str(j, 'kind'),
    title: _str(j, 'title'),
    terms: _str(j, 'terms'),
    validUntil: _str(j, 'validUntil'),
    validityLabel: _str(j, 'validityLabel'),
    percentOff: _num(j, 'percentOff'),
    maxDiscount: _num(j, 'maxDiscount'),
    position: _int(j, 'position'),
    uses: _int(j, 'uses'),
  );
}

/// One recorded use of a coupon code.
class CouponUse {
  const CouponUse({required this.customerId, required this.usedAt});

  final String customerId;

  /// ISO instant or the server's label; shown, never parsed.
  final String usedAt;

  static CouponUse fromJson(Map<String, dynamic> j) => CouponUse(
    customerId: _str(j, 'userId'),
    usedAt: _str(j, 'usedAt'),
  );
}

/// One loyalty member: their balance and what they earned in total.
class LoyaltyMember {
  const LoyaltyMember({
    required this.customerId,
    required this.points,
    required this.lifetimePoints,
    this.displayName = '',
    this.email = '',
  });

  final String customerId;

  /// The balance they can spend.
  final int points;

  /// Everything they ever earned.
  final int lifetimePoints;

  /// The name the customer signed up with, and their email; both empty on a
  /// row the server sends without them.
  final String displayName;
  final String email;

  /// The name, else the email, else the account id, else a dash — the same
  /// order the customers table uses, so an owner reads a person's name here
  /// too and only falls back to the id when the app has no name.
  String get name {
    if (displayName.isNotEmpty) return displayName;
    if (email.isNotEmpty) return email;
    return customerId;
  }

  static LoyaltyMember fromJson(Map<String, dynamic> j) => LoyaltyMember(
    customerId: _str(j, 'userId'),
    points: _int(j, 'points'),
    lifetimePoints: _int(j, 'lifetimePoints'),
    displayName: _str(j, 'displayName'),
    email: _str(j, 'email'),
  );
}

/// The real client.
final class HttpOwnerAdminApi implements OwnerAdminApi {
  HttpOwnerAdminApi(this._client);

  final HttpApiClient _client;

  static String _base(String family, String appId) =>
      '/api/v1/$family/${Uri.encodeComponent(appId)}';

  @override
  Future<Paged<OwnerOrder>> orders(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    final body = await _client.getJson(
      '${_base('owner-admin', appId)}/orders?page=$page&size=$size',
    );
    return _page(body, OwnerOrder.fromJson, page, size);
  }

  @override
  Future<Uint8List> orderPrescription(String appId, String orderId) =>
      _client.getBytes(
        '${_base('store-admin', appId)}/orders/'
        '${Uri.encodeComponent(orderId)}/prescription',
      );

  @override
  Future<void> deleteOrderPrescription(String appId, String orderId) =>
      _client.deleteVoid(
        '${_base('store-admin', appId)}/orders/'
        '${Uri.encodeComponent(orderId)}/prescription',
      );

  @override
  Future<OwnerOrder> setOrderStatus(
    String appId,
    String orderId,
    OrderStatus status,
  ) async {
    final body = await _client.patchJson(
      '${_base('owner-admin', appId)}/orders/'
      '${Uri.encodeComponent(orderId)}/status',
      body: {'status': status.wire},
    );
    return OwnerOrder.fromStatusJson(body);
  }

  @override
  Future<Paged<OwnerCustomer>> customers(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    final body = await _client.getJson(
      '${_base('owner-admin', appId)}/customers?page=$page&size=$size',
    );
    return _page(body, OwnerCustomer.fromJson, page, size);
  }

  @override
  Future<Paged<OwnerReview>> reviews(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    final body = await _client.getJson(
      '${_base('owner-admin', appId)}/reviews?page=$page&size=$size',
    );
    return _page(body, OwnerReview.fromJson, page, size);
  }

  @override
  Future<OwnerBooking> setBookingStatus(
    String appId,
    String bookingId,
    BookingState status,
  ) async {
    final body = await _client.patchJson(
      '${_base('booking-admin', appId)}/bookings/'
      '${Uri.encodeComponent(bookingId)}/status',
      body: {'status': status.wire},
    );
    return OwnerBooking.fromJson(body);
  }

  @override
  Future<OwnerReview> replyToReview(
    String appId,
    String reviewId,
    String text,
  ) async {
    final body = await _client.postJson(
      '${_base('booking-admin', appId)}/reviews/'
      '${Uri.encodeComponent(reviewId)}/reply',
      body: {'reply': text},
    );
    return OwnerReview.fromJson(body);
  }

  @override
  Future<OwnerSummary> summary(String appId) async =>
      OwnerSummary.fromJson(
        await _client.getJson('${_base('owner-admin', appId)}/reports/summary'),
      );

  @override
  Future<List<OwnerTeamMember>> team(String appId) async => _bareList(
    await _client.getJsonAny('${_base('owner-admin', appId)}/team'),
    OwnerTeamMember.fromJson,
  );

  @override
  Future<List<OwnerRole>> roles(String appId) async => _bareList(
    await _client.getJsonAny('${_base('owner-admin', appId)}/roles'),
    OwnerRole.fromJson,
  );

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
  Future<List<OwnerCoupon>> coupons(String appId) async => _bareList(
    await _client.getJsonAny('${_base('store-admin', appId)}/coupons'),
    OwnerCoupon.fromJson,
  );

  @override
  Future<List<CouponUse>> couponUses(
    String appId,
    String code, {
    int limit = 50,
  }) async => _bareList(
    await _client.getJsonAny(
      '${_base('store-admin', appId)}/coupons/'
      '${Uri.encodeComponent(code)}/uses?limit=$limit',
    ),
    CouponUse.fromJson,
  );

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

  @override
  Future<LoyaltyMember> addMemberPoints(
    String appId,
    String userId, {
    required int delta,
    String? note,
  }) async {
    final trimmed = note?.trim() ?? '';
    return LoyaltyMember.fromJson(
      await _client.postJson(
        '${_base('loyalty-admin', appId)}/members/'
        '${Uri.encodeComponent(userId)}/points',
        body: {'delta': delta, if (trimmed.isNotEmpty) 'note': trimmed},
      ),
    );
  }

  @override
  Future<List<ShippingCity>> shippingCities(String appId) async => _bareList(
    await _client.getJsonAny('${_base('store-admin', appId)}/shipping-cities'),
    ShippingCity.fromJson,
  );

  @override
  Future<ShippingCity> createShippingCity(
    String appId, {
    required String name,
    required num price,
  }) async => ShippingCity.fromJson(
    await _client.postJson(
      '${_base('store-admin', appId)}/shipping-cities',
      body: {'name': name, 'price': price},
    ),
  );

  @override
  Future<ShippingCity> updateShippingCity(
    String appId,
    String cityId, {
    String? name,
    num? price,
  }) async => ShippingCity.fromJson(
    await _client.putJson(
      '${_base('store-admin', appId)}/shipping-cities/'
      '${Uri.encodeComponent(cityId)}',
      body: _partialCityBody(name: name, price: price),
    ),
  );

  @override
  Future<void> deleteShippingCity(String appId, String cityId) async =>
      _client.deleteVoid(
        '${_base('store-admin', appId)}/shipping-cities/'
        '${Uri.encodeComponent(cityId)}',
      );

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
  }) async => OwnerCoupon.fromJson(
    await _client.postJson(
      '${_base('store-admin', appId)}/coupons',
      body: {
        'code': code,
        'title': title,
        'kind': kind,
        ..._couponFields(
          terms: terms,
          validUntil: validUntil,
          percentOff: percentOff,
          maxDiscount: maxDiscount,
        ),
      },
    ),
  );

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
  }) async => OwnerCoupon.fromJson(
    await _client.putJson(
      '${_base('store-admin', appId)}/coupons/${Uri.encodeComponent(code)}',
      body: {
        'title': ?title,
        'kind': ?kind,
        ..._couponFields(
          terms: terms,
          validUntil: validUntil,
          percentOff: percentOff,
          maxDiscount: maxDiscount,
        ),
      },
    ),
  );

  @override
  Future<void> deleteCoupon(String appId, String code) async =>
      _client.deleteVoid(
        '${_base('store-admin', appId)}/coupons/${Uri.encodeComponent(code)}',
      );
}

/// Only the fields the owner actually changed: a partial PUT keeps the rest.
Map<String, Object?> _partialCityBody({String? name, num? price}) {
  final body = <String, Object?>{};
  if (name != null) body['name'] = name;
  if (price != null) body['price'] = price;
  return body;
}

/// The coupon fields that are optional: an empty box means «don't change».
Map<String, Object?> _couponFields({
  String? terms,
  String? validUntil,
  num? percentOff,
  num? maxDiscount,
}) {
  final body = <String, Object?>{};
  if (terms != null) body['terms'] = terms;
  if (validUntil != null) body['validUntil'] = validUntil;
  if (percentOff != null) body['percentOff'] = percentOff;
  if (maxDiscount != null) body['maxDiscount'] = maxDiscount;
  return body;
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

/// A bare array, which is what the team, roles and coupons routes return.
List<T> _bareList<T>(Object? body, T Function(Map<String, dynamic>) parse) {
  final raw = switch (body) {
    List l => l,
    Map<String, dynamic> m when m['items'] is List => m['items'] as List,
    _ => const <Object?>[],
  };
  return [
    for (final e in raw)
      if (e is Map<String, dynamic>) parse(e),
  ];
}

/// A nested object, or an empty one when the answer carries no such block.
Map<String, dynamic> _map(Map<String, dynamic> j, String key) =>
    switch (j[key]) {
      Map<String, dynamic> m => m,
      _ => const <String, dynamic>{},
    };

String _str(Map<String, dynamic> j, String key) => switch (j[key]) {
  String s => s.trim(),
  num n => '$n',
  bool b => b ? 'true' : 'false',
  _ => '',
};

int _int(Map<String, dynamic> j, String key) => switch (j[key]) {
  num n => n.toInt(),
  String s => int.tryParse(s.trim()) ?? 0,
  _ => 0,
};

num _num(Map<String, dynamic> j, String key) => switch (j[key]) {
  num n => n,
  String s => num.tryParse(s.trim()) ?? 0,
  _ => 0,
};

bool _bool(Map<String, dynamic> j, String key) => switch (j[key]) {
  bool b => b,
  String s => s.trim().toLowerCase() == 'true',
  _ => false,
};
