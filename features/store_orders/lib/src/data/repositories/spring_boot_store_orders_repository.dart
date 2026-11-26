import 'package:app_core/app_core.dart';

import '../../domain/entities/store_order.dart';
import '../../domain/repositories/store_orders_repository.dart';
import '../dto/store_order_dto.dart';

/// Store orders repository against the platform backend
/// (`/api/v1/store-orders/...`).
final class SpringBootStoreOrdersRepository implements StoreOrdersRepository {
  const SpringBootStoreOrdersRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreOrdersException _failure(ApiException e) => switch (e.statusCode) {
        404 => const StoreOrdersException('not_found', 'الطلب ده مش موجود'),
        400 => StoreOrdersException('invalid', e.message),
        _ => StoreOrdersException('server', e.message),
      };

  @override
  Future<List<StoreOrder>> orders(String userId, String tab) async {
    try {
      final json = await _apiClient.getJson(
          'store-orders/${Uri.encodeComponent(userId)}?tab=$tab');
      return StoreOrderListDto.fromJson(json).orders;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreOrderDetail> order(String userId, String number) async {
    try {
      final json = await _apiClient.getJson(
          'store-orders/${Uri.encodeComponent(userId)}'
          '/${Uri.encodeComponent(number)}');
      return StoreOrderDetailDto.fromJson(json).detail;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
