import 'package:feature_catalog/src/data/dto/menu_dto.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Map<String, dynamic> menu(Map<String, dynamic> item) => {
        'restaurant': {
          'id': 'r',
          'name': 'م',
          'cuisines': 'ك',
          'rating': 4.5,
          'ratingCount': 1,
          'deliveryTime': '30',
          'deliveryFee': 10,
        },
        'categories': [
          {'id': 'c', 'name': 'ق'},
        ],
        'items': [
          {
            'id': 'i',
            'categoryId': 'c',
            'name': 'ن',
            'description': 'و',
            'price': 50,
            ...item,
          },
        ],
      };

  test('menu item reads iconKey and imageUrl from the backend', () {
    final i = MenuDto.fromJson(
      menu({'iconKey': 'food', 'imageUrl': 'https://x/d.png'}),
    ).menu.items.single;
    expect(i.iconKey, 'food');
    expect(i.imageUrl, 'https://x/d.png');
  });

  test('missing fields stay null', () {
    final i = MenuDto.fromJson(menu({})).menu.items.single;
    expect(i.iconKey, isNull);
    expect(i.imageUrl, isNull);
  });
}
