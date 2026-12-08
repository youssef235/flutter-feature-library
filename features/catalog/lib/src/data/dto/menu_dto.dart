import '../../domain/entities/menu.dart';

/// Wire shape of `GET /api/v1/catalog/restaurants/{id}/menu`, mirrored
/// field-for-field with the backend's MenuResponse (camelCase).
final class MenuDto {
  const MenuDto._(this.menu);

  final RestaurantMenu menu;

  factory MenuDto.fromJson(Map<String, dynamic> json) {
    final restaurant = json['restaurant'] as Map<String, dynamic>;
    return MenuDto._(
      RestaurantMenu(
        restaurant: Restaurant(
          id: restaurant['id'] as String,
          name: restaurant['name'] as String,
          cuisines: restaurant['cuisines'] as String,
          rating: (restaurant['rating'] as num).toDouble(),
          ratingCount: restaurant['ratingCount'] as int,
          deliveryTime: restaurant['deliveryTime'] as String,
          deliveryFee: (restaurant['deliveryFee'] as num).toDouble(),
        ),
        categories: [
          for (final c in json['categories'] as List<dynamic>)
            MenuCategory(
              id: (c as Map<String, dynamic>)['id'] as String,
              name: c['name'] as String,
            ),
        ],
        items: [
          for (final i in json['items'] as List<dynamic>)
            _item(i as Map<String, dynamic>),
        ],
      ),
    );
  }

  static MenuItem _item(Map<String, dynamic> json) => MenuItem(
    id: json['id'] as String,
    categoryId: json['categoryId'] as String,
    name: json['name'] as String,
    description: json['description'] as String,
    price: (json['price'] as num).toDouble(),
    originalPrice: (json['originalPrice'] as num?)?.toDouble(),
    badge: json['badge'] as String?,
    rating: (json['rating'] as num?)?.toDouble(),
    ratingCount: json['ratingCount'] as int?,
    calories: json['calories'] as int?,
    iconKey: json['iconKey'] as String?,
    imageUrl: json['imageUrl'] as String?,
    sizes: [for (final s in _options(json, 'sizes')) _size(s)],
    extras: [for (final e in _options(json, 'extras')) _extra(e)],
  );

  static List<Map<String, dynamic>> _options(
    Map<String, dynamic> json,
    String key,
  ) => (json[key] as List<dynamic>? ?? const []).cast<Map<String, dynamic>>();

  static SizeOption _size(Map<String, dynamic> json) => SizeOption(
    id: json['id'] as String,
    label: json['label'] as String,
    price: (json['price'] as num).toDouble(),
  );

  static ExtraOption _extra(Map<String, dynamic> json) => ExtraOption(
    id: json['id'] as String,
    label: json['label'] as String,
    price: (json['price'] as num).toDouble(),
  );
}
