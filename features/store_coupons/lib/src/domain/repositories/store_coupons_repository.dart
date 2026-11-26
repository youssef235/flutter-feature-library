import '../entities/store_coupon.dart';

/// The store template's coupon wallet (design so2).
abstract interface class StoreCouponsRepository {
  /// Available coupons (متاحة ليك).
  Future<List<StoreCoupon>> available(String userId);

  /// Used/expired coupons (اتستخدمتها قبل كده).
  Future<List<StoreCoupon>> history(String userId);

  /// The استخدام tap: one-shot — reused/expired codes fail loudly.
  Future<StoreCoupon> use(String userId, String code);
}

/// Domain failure for the store coupons feature; [message] is
/// user-presentable.
final class StoreCouponsException implements Exception {
  const StoreCouponsException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreCouponsException($code): $message';
}
