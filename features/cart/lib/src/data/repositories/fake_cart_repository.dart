import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';

/// In-memory cart for offline runs and tests. Zero-latency fakes keep the
/// composition harness deterministic. Honors the same coupon the backend's
/// CouponPolicy seeds: SHARQ25 = 25% off.
final class FakeCartRepository implements CartRepository {
  FakeCartRepository();

  static const sampleCoupon = Coupon(code: 'SHARQ25', percentOff: 25);

  final Map<String, List<CartEntry>> _entries = {};
  final Map<String, Coupon?> _coupons = {};

  @override
  Future<({List<CartEntry> entries, Coupon? coupon, CartTotals totals})>
  cartOf(String userId) => Future.value((
    entries: List<CartEntry>.unmodifiable(
      _entries[userId] ?? const <CartEntry>[],
    ),
    coupon: _coupons[userId],
    totals: CartTotals.none,
  ));

  @override
  Future<CartTotals> save(
    String userId,
    List<CartEntry> entries,
    Coupon? coupon,
  ) {
    _entries[userId] = List.of(entries);
    _coupons[userId] = coupon;
    return Future.value(CartTotals.none);
  }

  @override
  Future<Coupon> validateCoupon(String userId, String code) {
    if (code.trim().toUpperCase() == sampleCoupon.code) {
      return Future.value(sampleCoupon);
    }
    throw const CartException('coupon_unknown', 'كود الخصم هذا غير صحيح.');
  }

  @override
  Future<void> clear(String userId) {
    _entries.remove(userId);
    _coupons.remove(userId);
    return Future.value();
  }
}
