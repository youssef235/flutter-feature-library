/// One favorited store product (design so1 card).
final class StoreFavoriteProduct {
  const StoreFavoriteProduct({
    required this.productId,
    required this.name,
    required this.brand,
    required this.price,
    this.iconKey,
    this.categoryIconKey,
    this.imageUrl,
  });

  final String productId;
  final String name;

  /// "نايك سبورت".
  final String brand;
  final double price;
  final String? iconKey;

  /// The department's glyph, for a product that ships without a picture.
  final String? categoryIconKey;
  final String? imageUrl;

  @override
  bool operator ==(Object other) =>
      other is StoreFavoriteProduct &&
      other.productId == productId &&
      other.name == name &&
      other.brand == brand &&
      other.price == price;

  @override
  int get hashCode => Object.hash(productId, name, brand, price);
}
