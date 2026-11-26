import 'package:feature_catalog/src/data/dto/menu_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend MenuResponse field-for-field (camelCase).
void main() {
  group('MenuDto', () {
    final json = <String, dynamic>{
      'restaurant': {
        'id': 'rest-sharq',
        'name': 'مطعم الشرق',
        'cuisines': 'برجر وشاورما',
        'rating': 4.7,
        'ratingCount': 2300,
        'deliveryTime': '٢٥-٣٥ دقيقة',
        'deliveryFee': 15.0,
      },
      'categories': [
        {'id': 'cat-burger', 'name': 'برجر'},
      ],
      'items': [
        {
          'id': 'item-classic-burger',
          'categoryId': 'cat-burger',
          'name': 'برجر كلاسيك',
          'description': 'وصف',
          'price': 85.0,
          'badge': 'الأكثر مبيعًا',
          'rating': 4.8,
          'ratingCount': 860,
          'calories': 540,
          'sizes': [
            {'id': 'size-s', 'label': 'صغير', 'price': 85.0},
          ],
          'extras': [
            {'id': 'extra-cheese', 'label': 'جبنة شيدر زيادة', 'price': 12.0},
          ],
        },
        {
          'id': 'item-plain',
          'categoryId': 'cat-burger',
          'name': 'ساندوتش',
          'description': 'بسيط',
          'price': 40.0,
          'badge': null,
          'rating': null,
          'ratingCount': null,
          'calories': null,
          'sizes': [],
          'extras': [],
        },
      ],
    };

    test('parses the full envelope', () {
      final menu = MenuDto.fromJson(json).menu;

      expect(menu.restaurant.name, 'مطعم الشرق');
      expect(menu.restaurant.ratingCount, 2300);
      expect(menu.restaurant.deliveryFee, 15);
      expect(menu.categories.single.name, 'برجر');
      expect(menu.items, hasLength(2));
      final burger = menu.items.first;
      expect(burger.price, 85);
      expect(burger.badge, 'الأكثر مبيعًا');
      expect(burger.calories, 540);
      expect(burger.sizes.single.label, 'صغير');
      expect(burger.extras.single.price, 12);
    });

    test('null optional fields parse as null', () {
      final plain = MenuDto.fromJson(json).menu.items.last;
      expect(plain.badge, isNull);
      expect(plain.rating, isNull);
      expect(plain.calories, isNull);
      expect(plain.sizes, isEmpty);
    });
  });
}
