import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the view dto decodes the backend payload', () {
    final dto = StoreCartViewDto.fromJson({
      'entries': [
        {
          'id': 'sce-1',
          'productId': 'sp-air-runner',
          'name': 'سنيكرز إير رانر',
          'sizeLabel': '٤٢',
          'colorLabel': 'بنفسجي ليلي',
          'unitPrice': 1499.0,
          'oldUnitPrice': 2200.0,
          'quantity': 1,
          'lineTotal': 1499.0,
        },
      ],
      'itemCount': 1,
      'subtotal': 1499.0,
      'seasonDiscount': 701.0,
      'shippingMethod': 'ARAMEX',
      'shippingLabel': 'أرامكس',
      'shippingCost': 45.0,
      'total': 843.0,
      'freeShippingThreshold': 5000.0,
      'remainingForFreeShipping': 4202.0,
    });
    expect(dto.view.entries, hasLength(1));
    expect(dto.view.entries.single.sizeLabel, '٤٢');
    expect(dto.view.shippingMethod, ShippingMethod.delivery);
    expect(dto.view.total, 843);
    expect(dto.view.remainingForFreeShipping, 4202);
  });

  test('the checkout dto decodes the confirm payload', () {
    final dto = StoreCheckoutDto.fromJson({
      'orderNumber': 'SO-1001',
      'itemCount': 4,
      'total': 4097.0,
      'shippingMethod': 'PICKUP',
      'shippingLabel': 'استلام من الفرع',
      'addressLabel': 'المنزل',
      'paymentLabel': 'فيزا ٤٢١٠',
    });
    expect(dto.result.orderNumber, 'SO-1001');
    expect(dto.result.shippingMethod, ShippingMethod.pickup);
    expect(dto.result.itemCount, 4);
  });

  test('ShippingMethod.parse reads pickup and treats the rest as delivery', () {
    expect(ShippingMethod.parse(null), ShippingMethod.delivery);
    expect(ShippingMethod.parse('PICKUP'), ShippingMethod.pickup);
    expect(ShippingMethod.parse('BOSTA'), ShippingMethod.delivery);
  });
}
