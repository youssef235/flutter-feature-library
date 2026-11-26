import '../entities/menu.dart';

/// Read model behind the catalog feature.
abstract interface class CatalogRepository {
  /// The full menu of one restaurant.
  ///
  /// Throws [CatalogException] with code `restaurant_not_found` when the
  /// id is unknown.
  Future<RestaurantMenu> menuOf(String restaurantId);
}

/// Domain failure for the catalog feature; [message] is user-presentable.
final class CatalogException implements Exception {
  const CatalogException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'CatalogException($code): $message';
}
