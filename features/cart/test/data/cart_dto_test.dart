import 'package:feature_cart/feature_cart.dart';
import 'package:feature_cart/src/data/dto/cart_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend CartResponse field-for-field (camelCase).
void main() {
  group('CartDto', () {
    test('parses a full envelope', () {
      final dto = CartDto.fromJson({
        'entries': [
          {
            'itemId': 'item-classic-burger',
            'itemName': 'برجر كلاسيك',
            'sizeLabel': 'وسط',
            'extraLabels': ['جبنة زيادة'],
            'quantity': 2,
            'unitPrice': 107.0,
          },
        ],
        'coupon': {'code': 'SHARQ25', 'percentOff': 25},
      });

      expect(dto.entries.single.itemName, 'برجر كلاسيك');
      expect(dto.entries.single.sizeLabel, 'وسط');
      expect(dto.entries.single.extraLabels, ['جبنة زيادة']);
      expect(dto.entries.single.lineTotal, 214);
      expect(dto.coupon!.percentOff, 25);
    });

    test('parses an empty cart with a null coupon', () {
      final dto = CartDto.fromJson(const {'entries': [], 'coupon': null});
      expect(dto.entries, isEmpty);
      expect(dto.coupon, isNull);
    });

    test('serializes entries back to the wire shape', () {
      final json = CartDto.entryToJson(
        const CartEntry(
          itemId: 'i1',
          itemName: 'شاورما عربي',
          quantity: 1,
          unitPrice: 65,
        ),
      );
      expect(json['sizeLabel'], isNull);
      expect(json['extraLabels'], isEmpty);
      expect(json['unitPrice'], 65);
    });
  });
}
