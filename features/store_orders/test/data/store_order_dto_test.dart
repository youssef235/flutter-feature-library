import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a list card parses from the wire payload', () {
    final dto = StoreOrderDto.fromJson(const {
      'number': 'SO-2841',
      'status': 'ON_THE_WAY',
      'statusLabel': 'في الطريق',
      'badgeStyle': 'way',
      'etaLabel': 'التوصيل المتوقع ٢٨ نوفمبر',
      'itemsSummary': '٤ منتجات',
      'itemCount': 4,
      'total': 4292,
      'productIds': ['sp-air-runner', 'sp-oversize-tee'],
    });
    expect(dto.order.number, 'SO-2841');
    expect(dto.order.status, StoreOrderStatus.onTheWay);
    expect(dto.order.itemCount, 4);
    expect(dto.order.total, 4292);
    expect(dto.order.productIds, hasLength(2));
  });

  test('productImageUrls parse with nulls and default to empty', () {
    const base = {
      'number': 'SO-1',
      'productIds': ['a', 'b'],
    };
    final withUrls = StoreOrderDto.fromJson({
      ...base,
      'productImageUrls': ['https://x/a.jpg', null],
    });
    expect(withUrls.order.productImageUrls, ['https://x/a.jpg', null]);
    expect(StoreOrderDto.fromJson(base).order.productImageUrls, isEmpty);
  });

  test('the detail parses lines, steps and totals', () {
    final dto = StoreOrderDetailDto.fromJson(const {
      'number': 'SO-2841',
      'status': 'ON_THE_WAY',
      'statusLabel': 'في الطريق',
      'etaLabel': 'التوصيل ٢٨ نوفمبر',
      'courier': 'أرامكس',
      'trackingNumber': '٤٤٧٨٢١٩٣٠',
      'lines': [
        {
          'productId': 'sp-oversize-tee',
          'name': 'تيشيرت أوفرسايز',
          'optionsLabel': 'مقاس L — أسود',
          'quantity': 2,
          'unitPrice': 350,
        },
      ],
      'steps': [
        {
          'title': 'تم تأكيد الطلب',
          'subtitle': '',
          'atLabel': 'النهاردة ١٠:٢٤ ص',
          'state': 'DONE',
        },
        {
          'title': 'في الطريق إليك',
          'subtitle': 'وصل مركز توزيع القاهرة',
          'atLabel': '٦:٤٥ م',
          'state': 'CURRENT',
        },
      ],
      'subtotal': 5098,
      'seasonDiscount': 851,
      'shippingCost': 45,
      'total': 4292,
    });
    expect(dto.detail.lines.single.lineTotal, 700);
    expect(dto.detail.steps[1].state, StoreOrderStepState.current);
    expect(dto.detail.total, 4292);
  });
}
