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
