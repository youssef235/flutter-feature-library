import 'package:feature_store_cart/src/data/dto/store_cart_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('cart entry reads iconKey and imageUrl; absent stays null', () {
    Map<String, dynamic> entry(Map<String, dynamic> extra) => {
      'id': 'e',
      'productId': 'p',
      'name': 'ن',
      'unitPrice': 10,
      'quantity': 1,
      ...extra,
    };
    final v = StoreCartViewDto.fromJson({
      'subtotal': 10,
      'seasonDiscount': 0,
      'shippingCost': 0,
      'total': 10,
      'entries': [
        entry({'iconKey': 'bag', 'imageUrl': 'https://x/i.png'}),
        entry({}),
      ],
    }).view;
    expect(v.entries[0].iconKey, 'bag');
    expect(v.entries[0].imageUrl, 'https://x/i.png');
    expect(v.entries[1].iconKey, isNull);
  });
}
