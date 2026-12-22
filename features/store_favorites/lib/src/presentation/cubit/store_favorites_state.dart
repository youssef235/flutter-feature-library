part of 'store_favorites_cubit.dart';

enum StoreFavoritesStatus { idle, loading, ready, failure }

/// State for the store favorites grid (design so1).
final class StoreFavoritesState {
  const StoreFavoritesState({
    this.status = StoreFavoritesStatus.idle,
    this.favorites = const [],
    this.removingId,
    this.errorMessage,
    this.lastFailureCode,
  });

  final StoreFavoritesStatus status;
  final List<StoreFavoriteProduct> favorites;

  /// The card whose heart tap is in flight.
  final String? removingId;
  final String? errorMessage;

  /// The machine code of the last refusal (`feature_disabled` when the store
  /// has no favorites feature, `server`, `not_found`). The catalog's heart
  /// reads it so a store without the feature does not tell its customer that
  /// saving failed.
  final String? lastFailureCode;

  int get count => favorites.length;

  StoreFavoritesState copyWith({
    StoreFavoritesStatus? status,
    List<StoreFavoriteProduct>? favorites,
    String? Function()? removingId,
    String? Function()? errorMessage,
    String? Function()? lastFailureCode,
  }) => StoreFavoritesState(
    status: status ?? this.status,
    favorites: favorites ?? this.favorites,
    removingId: removingId != null ? removingId() : this.removingId,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    lastFailureCode: lastFailureCode != null
        ? lastFailureCode()
        : this.lastFailureCode,
  );
}
