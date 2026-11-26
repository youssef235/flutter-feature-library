import '../../domain/entities/favorite_item.dart';

enum FavoritesStatus { initial, loading, ready, failure }

/// Everything the favorites screen renders.
final class FavoritesState {
  const FavoritesState({
    this.status = FavoritesStatus.initial,
    this.items = const [],
    this.errorMessage,
  });

  final FavoritesStatus status;

  /// Oldest favorite first, exactly like the server returns.
  final List<FavoriteItem> items;

  final String? errorMessage;

  FavoritesState copyWith({
    FavoritesStatus? status,
    List<FavoriteItem>? items,
    String? errorMessage,
  }) =>
      FavoritesState(
        status: status ?? this.status,
        items: items ?? this.items,
        errorMessage: errorMessage,
      );
}
