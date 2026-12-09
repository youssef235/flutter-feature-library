import '../entities/cart.dart';

/// Per-user cart persistence.
abstract interface class CartRepository {
  Future<({List<CartEntry> entries, Coupon? coupon, CartTotals totals})> cartOf(
    String userId,
  );

  /// Persists the cart and returns the money the backend priced for it.
  /// Empty totals when the response carries none.
  Future<CartTotals> save(
    String userId,
    List<CartEntry> entries,
    Coupon? coupon,
  );

  /// Validates a promo code. Throws [CartException] `coupon_unknown`.
  Future<Coupon> validateCoupon(String userId, String code);

  Future<void> clear(String userId);
}

/// Domain failure for the cart feature; [message] is user-presentable.
final class CartException implements Exception {
  const CartException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CartException($code): $message';
}
