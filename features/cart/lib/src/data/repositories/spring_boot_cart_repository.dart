import 'package:app_core/app_core.dart';

import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';
import '../dto/cart_dto.dart';

/// Cart repository against the platform backend (`/api/v1/cart/{userId}`).
final class SpringBootCartRepository implements CartRepository {
  const SpringBootCartRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<({List<CartEntry> entries, Coupon? coupon})> cartOf(
    String userId,
  ) async {
    final json = await _apiClient.getJson('cart/$userId');
    final dto = CartDto.fromJson(json);
    return (entries: dto.entries, coupon: dto.coupon);
  }

  @override
  Future<void> save(
    String userId,
    List<CartEntry> entries,
    Coupon? coupon,
  ) async {
    await _apiClient.putJson(
      'cart/$userId',
      body: {
        'entries': [for (final e in entries) CartDto.entryToJson(e)],
        'couponCode': coupon?.code,
      },
    );
  }

  @override
  Future<Coupon> validateCoupon(String userId, String code) async {
    try {
      final json = await _apiClient.postJson(
        'cart/$userId/coupon',
        body: {'code': code},
      );
      return Coupon(
        code: json['code'] as String,
        percentOff: json['percentOff'] as int,
      );
    } on ApiException catch (e) {
      throw CartException(
        e.statusCode == 400 ? 'coupon_unknown' : 'server',
        e.message,
      );
    }
  }

  @override
  Future<void> clear(String userId) => _apiClient.deleteJson('cart/$userId');
}
