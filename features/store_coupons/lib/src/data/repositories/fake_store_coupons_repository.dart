import '../../domain/entities/store_coupon.dart';
import '../../domain/repositories/store_coupons_repository.dart';

/// Offline store coupons seeded with the design so2's wallet:
/// SEASON30 / WELCOME100 / FREESHIP available, TECH20 expired, REF50
/// used. Mirrors the backend's STORE_CATALOG + REF50 seeding.
final class FakeStoreCouponsRepository implements StoreCouponsRepository {
  final Map<String, StoreCoupon> _catalog = {
    'SEASON30': const StoreCoupon(
      code: 'SEASON30',
      title: '٣٠٪ خصم',
      headline: 'تخفيضات نهاية الموسم',
      terms: 'على كل الأحذية — حد أقصى ٥٠٠ ج.م',
      validityLabel: 'ينتهي نهاية الموسم',
      state: StoreCouponState.active,
    ),
    'WELCOME100': const StoreCoupon(
      code: 'WELCOME100',
      title: '١٠٠ ج.م خصم',
      headline: 'هدية أول طلب',
      terms: 'على طلبات فوق ٨٠٠ ج.م — ينتهي ٣٠ نوفمبر',
      validityLabel: 'ينتهي ٣٠ نوفمبر',
      state: StoreCouponState.active,
    ),
    'FREESHIP': const StoreCoupon(
      code: 'FREESHIP',
      title: 'شحن مجاني',
      headline: 'شحن مجاني نهاية الأسبوع',
      terms: 'من الخميس للسبت — كل المحافظات',
      validityLabel: 'نهاية الأسبوع',
      state: StoreCouponState.active,
    ),
    'TECH20': const StoreCoupon(
      code: 'TECH20',
      title: '٢٠٪ خصم',
      headline: 'خصم الإلكترونيات',
      terms: 'انتهى ١٥ نوفمبر',
      validityLabel: 'انتهى ١٥ نوفمبر',
      state: StoreCouponState.expired,
    ),
    'REF50': const StoreCoupon(
      code: 'REF50',
      title: '٥٠ ج.م خصم',
      headline: 'مكافأة الإحالة',
      terms: 'استخدمت ٨ نوفمبر',
      validityLabel: 'اتستخدمت ٨ نوفمبر',
      state: StoreCouponState.used,
    ),
  };

  @override
  Future<List<StoreCoupon>> available(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _catalog.values
        .where((c) => c.state == StoreCouponState.active)
        .toList(growable: false);
  }

  @override
  Future<List<StoreCoupon>> history(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _catalog.values
        .where((c) => c.state != StoreCouponState.active)
        .toList(growable: false);
  }

  @override
  Future<StoreCoupon> use(String userId, String code) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final coupon = _catalog[code];
    if (coupon == null) {
      throw const StoreCouponsException('not_found', 'هذا الكوبون غير موجود');
    }
    if (coupon.state == StoreCouponState.used) {
      throw const StoreCouponsException(
        'already_used',
        'هذا الكوبون استُخدم من قبل',
      );
    }
    if (coupon.state == StoreCouponState.expired) {
      throw const StoreCouponsException('expired', 'هذا الكوبون انتهى');
    }
    final used = StoreCoupon(
      code: coupon.code,
      title: coupon.title,
      terms: coupon.terms,
      validityLabel: coupon.validityLabel,
      state: StoreCouponState.used,
    );
    _catalog[code] = used;
    return used;
  }
}
