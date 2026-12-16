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
          // A restaurant the owner has just created answers with empty or
          // absent strings and zero counts. Reading them as required made the
          // whole menu fail to parse, and the preview then showed the design's
          // sample menu instead of the owner's own.
          cuisines: (restaurant['cuisines'] as String?) ?? '',
          rating: (restaurant['rating'] as num?)?.toDouble() ?? 0,
          ratingCount: (restaurant['ratingCount'] as num?)?.toInt() ?? 0,
          deliveryTime: (restaurant['deliveryTime'] as String?) ?? '',
          deliveryFee: (restaurant['deliveryFee'] as num?)?.toDouble() ?? 0,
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
    // Optional on the wire: a dish saved from the dashboard without a
    // description answers null, and one null used to drop the whole menu.
    description: (json['description'] as String?) ?? '',
    price: (json['price'] as num).toDouble(),
    originalPrice: (json['originalPrice'] as num?)?.toDouble(),
    isNew: (json['isNew'] as bool?) ?? false,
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
