import '../entities/coupon.dart';

/// The user's coupon wallet plus the progress toward the next coupon.
final class CouponWallet {
  const CouponWallet({
    required this.active,
    required this.expired,
    this.progress,
  });

  final List<Coupon> active;

  /// Used and expired coupons, shown faded under منتهية.
  final List<Coupon> expired;

  /// The «قريب من كوبون جديد!» counter, or null when the server sends no
  /// progress block (a wallet that has none shows no card).
  final CouponProgress? progress;
}

/// Per-user coupon persistence. The catalog is server-owned.
abstract interface class CouponsRepository {
  Future<CouponWallet> wallet(String userId);

  /// Marks an active coupon used. Throws [CouponsException] for unknown,
  /// expired or already-used codes.
  Future<Coupon> use(String userId, String code);
}

/// Domain failure for the coupons feature; [message] is user-presentable.
final class CouponsException implements Exception {
  const CouponsException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CouponsException($code): $message';
}
