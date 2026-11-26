part of 'store_favorites_cubit.dart';

enum StoreFavoritesStatus { idle, loading, ready, failure }

/// State for the store favorites grid (design so1).
final class StoreFavoritesState {
  const StoreFavoritesState({
    this.status = StoreFavoritesStatus.idle,
    this.favorites = const [],
    this.removingId,
    this.errorMessage,
  });

  final StoreFavoritesStatus status;
  final List<StoreFavoriteProduct> favorites;

  /// The card whose heart tap is in flight.
  final String? removingId;
  final String? errorMessage;

  int get count => favorites.length;

  StoreFavoritesState copyWith({
    StoreFavoritesStatus? status,
    List<StoreFavoriteProduct>? favorites,
    String? Function()? removingId,
    String? Function()? errorMessage,
  }) =>
      StoreFavoritesState(
        status: status ?? this.status,
        favorites: favorites ?? this.favorites,
        removingId: removingId != null ? removingId() : this.removingId,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
