import 'package:feature_favorites/src/data/dto/favorite_dto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Mirrors the backend FavoriteResponse field-for-field (camelCase).
void main() {
  group('FavoriteDto', () {
    test('parses the envelope and round-trips the add body', () {
      final items = FavoriteDto.listFromEnvelope({
        'favorites': [
          {
            'itemId': 'fav-burger',
            'itemName': 'برجر كلاسيك',
            'price': 85.0,
            'rating': 4.8,
          },
        ],
      });

      expect(items.single.itemId, 'fav-burger');
      expect(items.single.itemName, 'برجر كلاسيك');
      expect(items.single.price, 85);
      expect(items.single.rating, 4.8);

      final body = FavoriteDto.fromJson(const {
        'itemId': 'fav-mango',
        'itemName': 'عصير مانجو طازج',
        'price': 30.0,
        'rating': 4.5,
      }).toJson();
      expect(body, {
        'itemId': 'fav-mango',
        'itemName': 'عصير مانجو طازج',
        'price': 30.0,
        'rating': 4.5,
      });
    });
  });
}
