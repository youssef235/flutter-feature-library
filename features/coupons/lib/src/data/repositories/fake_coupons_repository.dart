import '../../domain/entities/coupon.dart';
import '../../domain/repositories/coupons_repository.dart';

/// In-memory default: previews and tests run without a backend. Mirrors the
/// design catalog (ro2) and the server rules: a coupon is used exactly
/// once, expired codes refuse.
final class FakeCouponsRepository implements CouponsRepository {
  final Map<String, Set<String>> _usedByUser = {};
  int deliveredOrders = 1; // design: "اطلب مرتين كمان" (2 of 3 remaining)

  static const List<Coupon> catalog = [
    Coupon(
      code: 'SHARQ25',
      title: 'خصم ٢٥٪ على أي طلب',
      terms: 'حد أقصى للخصم ١٠٠ ج — على كل المنيو',
      validityLabel: 'صالح حتى الخميس ٢٧ نوفمبر',
    ),
    Coupon(
      code: 'FREEDLVR',
      title: 'توصيل مجاني',
      terms: 'للطلبات فوق ٢٠٠ ج — كل المطاعم',
      validityLabel: 'صالح حتى نهاية الأسبوع',
    ),
    Coupon(
      code: 'SWEET2',
      title: '١ + ١ على الحلويات',
      terms: 'من مطعم الشرق فقط',
      validityLabel: 'صالح حتى ٣٠ نوفمبر',
    ),
    Coupon(
      code: 'FIRST40',
      title: 'خصم ٤٠٪ أول طلب',
      terms: 'انتهى في ٢٠ نوفمبر',
      validityLabel: 'انتهى في ٢٠ نوفمبر',
      state: CouponState.expired,
    ),
  ];

  static const int ordersPerCoupon = 3;

  @override
  Future<CouponWallet> wallet(String userId) async {
    final used = _usedByUser[userId] ?? const <String>{};
    final active = <Coupon>[];
    final expired = <Coupon>[];
    for (final coupon in catalog) {
      if (coupon.state == CouponState.expired || used.contains(coupon.code)) {
        expired.add(
          used.contains(coupon.code)
              ? coupon.copyWith(state: CouponState.used)
              : coupon,
        );
      } else {
        active.add(coupon);
      }
    }
    final intoCycle = deliveredOrders % ordersPerCoupon;
    final remaining = intoCycle == 0 && deliveredOrders > 0
        ? ordersPerCoupon
        : ordersPerCoupon - intoCycle;
    return CouponWallet(
      active: active,
      expired: expired,
      progress: CouponProgress(
        ordersRemaining: remaining,
        ordersRequired: ordersPerCoupon,
        rewardTitle: 'كوبون خصم ٣٠٪',
      ),
    );
  }

  @override
  Future<Coupon> use(String userId, String code) async {
    final coupon = catalog.where((c) => c.code == code).firstOrNull;
    if (coupon == null) {
      throw const CouponsException('not_found', 'هذا الكوبون غير موجود');
    }
    if (coupon.state == CouponState.expired) {
      throw const CouponsException('expired', 'هذا الكوبون منتهي');
    }
    final used = _usedByUser.putIfAbsent(userId, () => <String>{});
    if (!used.add(code)) {
      throw const CouponsException(
        'already_used',
        'استخدمت هذا الكوبون من قبل',
      );
    }
    return coupon.copyWith(state: CouponState.used);
  }
}
