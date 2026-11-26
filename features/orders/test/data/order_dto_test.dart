import 'package:feature_orders/feature_orders.dart';
import 'package:feature_orders/src/data/dto/order_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend OrderResponse field-for-field (camelCase).
void main() {
  group('OrderDto', () {
    test('parses the full order', () {
      final order = OrderDto.fromJson({
        'id': 1043,
        'orderNumber': '#1043',
        'restaurantName': 'مطعم الشرق',
        'lines': [
          {'itemName': 'برجر كلاسيك', 'quantity': 2},
          {'itemName': 'شاورما عربي', 'quantity': 1},
        ],
        'status': 'CONFIRMED',
        'statusLabel': 'تم التأكيد',
        'total': 305.0,
        'paymentLabel': 'فيزا ٤٢١٠',
        'addressLabel': 'المنزل — شارع التحرير، الدقي',
        'notes': null,
        'placedAt': '2026-11-26T21:58:00Z',
      }).order;

      expect(order.orderNumber, '#1043');
      expect(order.status, OrderStatus.confirmed);
      expect(order.status.arabicLabel, 'تم التأكيد');
      expect(order.itemCount, 3);
      expect(order.itemsSummary, 'برجر كلاسيك ×2، شاورما عربي');
      expect(order.total, 305);
    });

    test('parses the envelope newest first', () {
      final orders = OrderDto.listFromEnvelope({
        'orders': [
          {
            'id': 1044,
            'restaurantName': 'بيتزا روما',
            'lines': [
              {'itemName': 'بيتزا مشكلة', 'quantity': 1},
            ],
            'status': 'DELIVERED',
            'total': 210.0,
            'paymentLabel': 'كاش',
            'addressLabel': 'العمل',
            'notes': null,
            'placedAt': '2026-11-26T22:10:00Z',
          },
        ],
      });
      expect(orders.single.status, OrderStatus.delivered);
      expect(orders.single.status.isOngoing, isFalse);
    });

    test('rejects an unknown status', () {
      expect(
        () => OrderDto.fromJson({
          'id': 1,
          'restaurantName': 'x',
          'lines': [],
          'status': 'FLYING',
          'total': 0.0,
          'paymentLabel': 'x',
          'addressLabel': 'x',
          'placedAt': '2026-11-26T00:00:00Z',
        }),
        throwsArgumentError,
      );
    });
  });
}
