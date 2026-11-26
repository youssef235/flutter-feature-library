import '../entities/favorite_item.dart';

/// Per-user favorites persistence. Every mutation returns the full list
/// so the cubit always renders the server's truth.
abstract interface class FavoritesRepository {
  /// In insertion order, oldest favorite first.
  Future<List<FavoriteItem>> favoritesOf(String userId);

  /// Adds or refreshes one favorite; idempotent per item id.
  Future<List<FavoriteItem>> add(String userId, FavoriteItem item);

  /// Removes one favorite.
  Future<List<FavoriteItem>> remove(String userId, String itemId);
}

/// Domain failure for the favorites feature; [message] is user-presentable.
final class FavoritesException implements Exception {
  const FavoritesException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'FavoritesException($code): $message';
}
