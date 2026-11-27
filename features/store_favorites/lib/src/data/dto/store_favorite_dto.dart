import '../../domain/entities/store_favorite.dart';

/// DTO for the composed favorites + catalog payloads. The favorites
/// endpoint carries ids; the product endpoint carries the card data.
final class StoreFavoriteDto {
  const StoreFavoriteDto(this.product);

  final StoreFavoriteProduct product;

  factory StoreFavoriteDto.fromProductJson(
    String productId,
    Map<String, dynamic> json,
  ) => StoreFavoriteDto(
    StoreFavoriteProduct(
      productId: productId,
      name: json['name'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      iconKey: json['iconKey'] as String?,
      imageUrl: json['imageUrl'] as String?,
    ),
  );
}
