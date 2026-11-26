/// One dish in the user's favorites (design r14).
final class FavoriteItem {
  const FavoriteItem({
    required this.itemId,
    required this.itemName,
    required this.price,
    required this.rating,
  });

  final String itemId;
  final String itemName;
  final double price;
  final double rating;

  @override
  bool operator ==(Object other) =>
      other is FavoriteItem &&
      other.itemId == itemId &&
      other.itemName == itemName &&
      other.price == price &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(itemId, itemName, price, rating);
}
