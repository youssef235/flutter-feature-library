import 'package:app_core/app_core.dart';

import '../../domain/entities/store_coupon.dart';
import '../../domain/repositories/store_coupons_repository.dart';
import '../dto/store_coupon_dto.dart';

/// Store coupons against the platform backend
/// (`/api/v1/store-coupons/...`).
final class SpringBootStoreCouponsRepository
    implements StoreCouponsRepository {
  const SpringBootStoreCouponsRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreCouponsException _failure(ApiException e) => switch (e.statusCode) {
        404 => const StoreCouponsException(
            'not_found', 'الكوبون ده مش موجود'),
        409 => const StoreCouponsException(
            'already_used', 'الكوبون ده اتستخدم قبل كده'),
        410 => const StoreCouponsException('expired', 'الكوبون ده انتهى'),
        _ => StoreCouponsException('server', e.message),
      };

  Future<StoreCouponWalletDto> _wallet(String userId) async {
    final json = await _apiClient
        .getJson('store-coupons/${Uri.encodeComponent(userId)}');
    return StoreCouponWalletDto.fromJson(json);
  }

  @override
  Future<List<StoreCoupon>> available(String userId) async {
    try {
      return (await _wallet(userId)).available;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreCoupon>> history(String userId) async {
    try {
      return (await _wallet(userId)).history;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreCoupon> use(String userId, String code) async {
    try {
      final json = await _apiClient.postJson(
          'store-coupons/${Uri.encodeComponent(userId)}'
          '/${Uri.encodeComponent(code)}/use');
      return StoreCouponDto.fromJson(json).coupon;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
