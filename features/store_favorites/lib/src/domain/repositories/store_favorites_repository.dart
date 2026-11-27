import '../entities/store_favorite.dart';

/// The store template's favorites (design so1).
abstract interface class StoreFavoritesRepository {
  Future<List<StoreFavoriteProduct>> favorites(String userId);

  /// The heart tap on a product elsewhere (catalog): adds it.
  Future<void> add(
    String userId, {
    required String productId,
    required String name,
    required double price,
    required double rating,
  });

  /// The heart tap on a card.
  Future<void> remove(String userId, String productId);
}

/// Domain failure for the store favorites feature; [message] is
/// user-presentable.
final class StoreFavoritesException implements Exception {
  const StoreFavoritesException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreFavoritesException($code): $message';
}
