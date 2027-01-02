import '../entities/store_cart.dart';

/// Store cart persistence + checkout, per user. The backend resolves
/// prices server-side; the client never sends a price.
abstract interface class StoreCartRepository {
  /// [cityId] prices the delivery for that city; without one the server
  /// answers with `needsCity` and no delivery price.
  Future<StoreCartView> view(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  });

  /// `GET /api/v1/store-shipping/cities` — the cities this app delivers to.
  /// An empty list means the owner has not added one, and delivery cannot be
  /// priced at all.
  Future<List<StoreShippingCity>> cities();

  /// `GET /api/v1/addresses/{userId}` — the addresses this user saved.
  Future<List<StoreAddress>> addresses(String userId);

  /// `POST /api/v1/addresses/{userId}` with the street line, the number the
  /// courier calls and the city it belongs to. The server keeps it, so the
  /// next checkout can pick it.
  Future<StoreAddress> saveAddress(
    String userId, {
    required String details,
    required String phone,
    String? cityId,
  });

  Future<StoreCartView> add(
    String userId, {
    required String productId,
    required int quantity,
    String? sizeLabel,
    String? colorLabel,
    required ShippingMethod shipping,
    String? cityId,
  });

  /// Quantity 0 removes the line.
  Future<StoreCartView> changeQuantity(
    String userId,
    String entryId,
    int quantity,
    ShippingMethod shipping, {
    String? cityId,
  });

  Future<StoreCartView> remove(
    String userId,
    String entryId,
    ShippingMethod shipping, {
    String? cityId,
  });

  /// `POST /api/v1/store-cart/{userId}/coupon?city={cityId}` with the code the
  /// customer typed. The server checks it and answers the cart with its own
  /// `couponDiscount`; an unknown code is a [StoreCartException].
  Future<StoreCartView> applyCoupon(
    String userId,
    String code,
    ShippingMethod shipping, {
    String? cityId,
  });

  /// `DELETE` the same route: the cart goes back to its undiscounted total.
  Future<StoreCartView> removeCoupon(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  });

  Future<StoreCartView> clear(
    String userId,
    ShippingMethod shipping, {
    String? cityId,
  });

  Future<StoreCheckoutResult> checkout(
    String userId, {
    required String addressLabel,
    required ShippingMethod shipping,
    String? paymentLabel,
    String? cityId,
  });
}

/// Domain failure for the store cart; [message] is user-presentable.
final class StoreCartException implements Exception {
  const StoreCartException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreCartException($code): $message';
}
