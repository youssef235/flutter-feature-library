import 'dart:typed_data';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/store_admin_api.dart' show Paged;
class FakeOwnerAdminApi implements OwnerAdminApi {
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

  /// What the owner would see for an order: the bytes the customer sent.
  Uint8List prescriptionBytes = Uint8List.fromList([1, 2, 3]);

  @override
  Future<Uint8List> orderPrescription(String appId, String orderId) async {
    calls.add('orderPrescription:$orderId');
    _maybeThrow();
    return prescriptionBytes;
  }

  @override
  Future<void> deleteOrderPrescription(String appId, String orderId) async {
    calls.add('deleteOrderPrescription:$orderId');
    _maybeThrow();
    deletedPrescriptions.add(orderId);
  }

  /// The orders whose photo a test deleted, so a reload can drop the flag.
  final Set<String> deletedPrescriptions = <String>{};

  @override
  Future<OwnerOrder> setOrderStatus(
    String appId,
    String orderId,
    OrderStatus status,
  ) async {
    calls.add('setOrderStatus:$orderId:${status.wire}');
    _maybeThrow();
    final order = ordersPage.items.firstWhere((o) => o.id == orderId);
    final updated = OwnerOrder(
      source: order.source,
      id: order.id,
      number: order.number,
      status: status.wire,
      total: order.total,
      customerId: order.customerId,
      placedAt: order.placedAt,
    );
    ordersPage = Paged(
      items: [
        for (final o in ordersPage.items) o.id == orderId ? updated : o,
      ],
      page: ordersPage.page,
      size: ordersPage.size,
      total: ordersPage.total,
    );
    return updated;
  }

  @override
  Future<OwnerBooking> setBookingStatus(
    String appId,
    String bookingId,
    BookingState status,
  ) async {
    calls.add('setBookingStatus:$bookingId:${status.wire}');
    _maybeThrow();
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
    return pointsResult ??
        LoyaltyMember(
          customerId: userId,
          points: membersPage.items.first.points + delta,
          lifetimePoints: membersPage.items.first.lifetimePoints,
        );
  }

  List<ShippingCity> citiesList = const [];

  @override
  Future<List<ShippingCity>> shippingCities(String appId) async {
    calls.add('shippingCities');
    _maybeThrow();
    return citiesList;
  }

  @override
  Future<ShippingCity> createShippingCity(
    String appId, {
    required String name,
    required num price,
  }) async {
    calls.add('createCity:$name:$price');
    _maybeThrow();
    final city = ShippingCity(
      id: 'cty-${citiesList.length + 1}',
      name: name,
      price: price,
      position: citiesList.length,
    );
    citiesList = [...citiesList, city];
    return city;
  }

  @override
  Future<ShippingCity> updateShippingCity(
    String appId,
    String cityId, {
    String? name,
    num? price,
  }) async {
    calls.add('updateCity:$cityId:${name ?? '-'}:${price ?? '-'}');
    _maybeThrow();
    final old = citiesList.firstWhere((c) => c.id == cityId);
    final city = ShippingCity(
      id: old.id,
      name: name ?? old.name,
      price: price ?? old.price,
      position: old.position,
    );
    citiesList = [
      for (final c in citiesList) c.id == cityId ? city : c,
    ];
    return city;
  }

  @override
  Future<void> deleteShippingCity(String appId, String cityId) async {
    calls.add('deleteCity:$cityId');
    _maybeThrow();
    citiesList = [
      for (final c in citiesList)
        if (c.id != cityId) c,
    ];
  }
}
