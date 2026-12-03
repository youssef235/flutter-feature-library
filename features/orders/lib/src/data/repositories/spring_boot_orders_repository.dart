import 'package:app_core/app_core.dart';

import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../dto/order_dto.dart';

/// Orders repository against the platform backend
/// (`/api/v1/orders/{userId}`).
final class SpringBootOrdersRepository implements OrdersRepository {
  const SpringBootOrdersRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<Order> place({
    required String userId,
    required String restaurantName,
    required List<OrderLine> lines,
    required double discount,
    required double deliveryFee,
    required double serviceFee,
    String? couponCode,
    required String paymentLabel,
    required String addressLabel,
    String? notes,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'orders/$userId',
        body: {
          'restaurantName': restaurantName,
          'lines': [
            for (final l in lines)
              {
                'itemName': l.itemName,
                'quantity': l.quantity,
                'customization': l.customization,
                'unitPrice': l.unitPrice,
              },
          ],
          'discount': discount,
          'deliveryFee': deliveryFee,
          'serviceFee': serviceFee,
          'couponCode': couponCode,
          'paymentLabel': paymentLabel,
          'addressLabel': addressLabel,
          'notes': notes,
        },
      );
      return OrderDto.fromJson(json).order;
    } on ApiException catch (e) {
      throw OrdersException('server', e.message);
    }
  }

  @override
  Future<List<Order>> myOrders(String userId) async {
    try {
      final json = await _apiClient.getJson('orders/$userId');
      return OrderDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw OrdersException('server', e.message);
    }
  }
}
