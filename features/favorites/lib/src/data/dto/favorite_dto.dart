import '../../domain/entities/favorite_item.dart';

/// Wire shape of `/api/v1/favorites/{userId}`, mirrored field-for-field
/// with the backend's FavoriteResponse (camelCase).
final class FavoriteDto {
  const FavoriteDto._(this.item);

  /// Wraps an item for serialization (the add body).
  factory FavoriteDto.of(FavoriteItem item) => FavoriteDto._(item);

  final FavoriteItem item;

  factory FavoriteDto.fromJson(Map<String, dynamic> json) =>
      FavoriteDto._(FavoriteItem(
        itemId: json['itemId'] as String,
        itemName: json['itemName'] as String,
        price: (json['price'] as num).toDouble(),
        rating: (json['rating'] as num).toDouble(),
      ));

  Map<String, dynamic> toJson() => {
        'itemId': item.itemId,
        'itemName': item.itemName,
        'price': item.price,
        'rating': item.rating,
      };

  static List<FavoriteItem> listFromEnvelope(Map<String, dynamic> json) => [
        for (final f in json['favorites'] as List<dynamic>)
          FavoriteDto.fromJson(f as Map<String, dynamic>).item,
      ];
}
