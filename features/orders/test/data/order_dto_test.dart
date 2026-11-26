import 'package:feature_orders/feature_orders.dart';
import 'package:feature_orders/src/data/dto/order_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend OrderResponse field-for-field (camelCase).
Map<String, dynamic> orderJson({
  int id = 1043,
  String status = 'CONFIRMED',
  List<Map<String, dynamic>>? steps,
  Map<String, dynamic>? courier,
}) =>
    {
      'id': id,
      'orderNumber': '#١٠٤٣',
      'restaurantName': 'مطعم الشرق',
      'lines': [
        {
          'itemName': 'برجر كلاسيك',
          'quantity': 2,
          'customization': 'وسط + جبنة زيادة + بيكون',
          'unitPrice': 125.0,
          'lineTotal': 250.0,
        },
        {
          'itemName': 'شاورما عربي',
          'quantity': 1,
          'customization': 'ثومية زيادة',
          'unitPrice': 70.0,
          'lineTotal': 70.0,
        },
        {
          'itemName': 'ميلك شيك لوتس',
          'quantity': 1,
          'customization': 'كريمة زيادة',
          'unitPrice': 60.0,
          'lineTotal': 60.0,
        },
      ],
      'status': status,
      'statusLabel': 'في الطريق',
      'subtotal': 380.0,
      'discount': 95.0,
      'deliveryFee': 15.0,
      'serviceFee': 5.0,
      'total': 305.0,
      'couponCode': 'SHARQ25',
      'paymentLabel': 'فيزا تنتهي بـ ٤٢١٠',
      'addressLabel': 'المنزل — ١٢ شارع التحرير، الدقي',
      'notes': null,
      'placedAt': '2026-11-26T20:27:00Z',
      'placedLabel': 'الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م',
      'steps': steps ?? [],
      'courier': courier,
    };

void main() {
  group('OrderDto', () {
    test('parses the full order with the r11 breakdown', () {
      final order = OrderDto.fromJson(orderJson()).order;

      expect(order.orderNumber, '#١٠٤٣');
      expect(order.status, OrderStatus.confirmed);
      expect(order.itemCount, 4);
      expect(order.itemsSummary,
          'برجر كلاسيك ×2، شاورما عربي، ميلك شيك لوتس');
      expect(order.lines.first.customization, 'وسط + جبنة زيادة + بيكون');
      expect(order.lines.first.lineTotal, 250);
      expect(order.subtotal, 380);
      expect(order.discount, 95);
      expect(order.deliveryAndService, 20);
      expect(order.total, 305);
      expect(order.couponCode, 'SHARQ25');
      expect(order.placedLabel, 'الثلاثاء ٢٤ نوفمبر، ١٠:٢٧ م');
    });

    test('parses the tracking timeline and courier (r10)', () {
      final order = OrderDto.fromJson(orderJson(
        status: 'ON_THE_WAY',
        steps: [
          {'label': 'تم تأكيد الطلب', 'timeLabel': '٩:٥٨ م', 'state': 'DONE'},
          {'label': 'جاري التحضير', 'timeLabel': '١٠:٠٤ م', 'state': 'DONE'},
          {
            'label': 'الطيار في الطريق',
            'timeLabel': '١٠:١٣ م',
            'state': 'CURRENT'
          },
          {
            'label': 'تم التسليم',
            'timeLabel': 'متوقع ١٠:٢٥ م',
            'state': 'UPCOMING'
          },
        ],
        courier: {
          'name': 'محمد سامي',
          'rating': 4.9,
          'vehicleLabel': 'دراجة نارية رقم ٤٥٢١',
        },
      )).order;

      expect(order.steps, hasLength(4));
      expect(order.steps[2].state, TrackingStepState.current);
      expect(order.steps[3].timeLabel, 'متوقع ١٠:٢٥ م');
      expect(order.courier!.name, 'محمد سامي');
      expect(order.courier!.rating, 4.9);
    });

    test('parses the envelope newest first', () {
      final orders = OrderDto.listFromEnvelope({
        'orders': [orderJson(id: 1044, status: 'DELIVERED')],
      });
      expect(orders.single.status, OrderStatus.delivered);
      expect(orders.single.status.isOngoing, isFalse);
    });

    test('rejects an unknown status', () {
      expect(
        () => OrderDto.fromJson(orderJson(status: 'FLYING')),
        throwsArgumentError,
      );
    });
  });
}
