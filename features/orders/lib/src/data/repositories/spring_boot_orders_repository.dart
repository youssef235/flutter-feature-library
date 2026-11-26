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
    required double total,
    required String paymentLabel,
    required String addressLabel,
    String? notes,
  }) async {
    try {
      final json = await _apiClient.postJson('orders/$userId', body: {
        'restaurantName': restaurantName,
        'lines': [
          for (final l in lines)
            {'itemName': l.itemName, 'quantity': l.quantity},
        ],
        'total': total,
        'paymentLabel': paymentLabel,
        'addressLabel': addressLabel,
        'notes': notes,
      });
      return OrderDto.fromJson(json).order;
    } on ApiException catch (e) {
      throw OrdersException('server', e.message);
    }
  }

  @override
  Future<List<Order>> myOrders(String userId) async {
    final json = await _apiClient.getJson('orders/$userId');
    return OrderDto.listFromEnvelope(json);
  }
}
