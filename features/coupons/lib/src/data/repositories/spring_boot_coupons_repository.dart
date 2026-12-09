import 'package:app_core/app_core.dart';

import '../../domain/entities/coupon.dart';
import '../../domain/repositories/coupons_repository.dart';
import '../dto/coupon_dto.dart';

/// Coupons repository against the platform backend
/// (`/api/v1/restaurant-coupons/{userId}`): the restaurant's own coupons, not
/// the platform's shared ones.
final class SpringBootCouponsRepository implements CouponsRepository {
  const SpringBootCouponsRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  CouponsException _failure(ApiException e) => switch (e.statusCode) {
    404 => const CouponsException('not_found', 'الكوبون ده مش موجود'),
    409 => const CouponsException('already_used', 'استخدمت الكوبون ده قبل كده'),
    410 => const CouponsException('expired', 'الكوبون ده منتهي'),
    _ => CouponsException('server', e.message),
  };

  @override
  Future<CouponWallet> wallet(String userId) async {
    try {
      final json = await _apiClient.getJson('restaurant-coupons/$userId');
      return CouponWalletDto.fromJson(json).wallet;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<Coupon> use(String userId, String code) async {
    try {
      final json = await _apiClient.postJson(
        'restaurant-coupons/$userId/$code/use',
      );
      return CouponDto.fromJson(json).coupon;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
