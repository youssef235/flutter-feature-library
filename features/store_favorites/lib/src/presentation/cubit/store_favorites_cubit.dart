import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_favorite.dart';
import '../../domain/repositories/store_favorites_repository.dart';
import '../../store_favorites_events.dart';

part 'store_favorites_state.dart';

/// Coordinates the store favorites grid (design so1). Pure UI + events
/// (rule 12): a card tap goes out as StoreFavoriteProductOpened; the
/// cubit never knows about the catalog.
final class StoreFavoritesCubit extends Cubit<StoreFavoritesState> {
  StoreFavoritesCubit({
    required StoreFavoritesRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreFavoritesState());

  final StoreFavoritesRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts: loads the grid.
  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(state.copyWith(status: StoreFavoritesStatus.loading));
    try {
      final favorites = await _repository.favorites(userId);
      emit(
        state.copyWith(
          status: StoreFavoritesStatus.ready,
          favorites: favorites,
        ),
      );
    } on StoreFavoritesException catch (e) {
      emit(
        state.copyWith(
          status: StoreFavoritesStatus.failure,
          errorMessage: () => e.message,
        ),
      );
    }
  }

  /// Adds a product from another screen (host-wired from the catalog's
  /// heart), then re-reads the list so the grid and hearts stay true.
  /// Returns false when the server refused.
  Future<bool> add(
    String userId, {
    required String productId,
    required String name,
    required double price,
    required double rating,
  }) async {
    try {
      await _repository.add(
        userId,
        productId: productId,
        name: name,
        price: price,
        rating: rating,
      );
      final favorites = await _repository.favorites(userId);
      emit(
        state.copyWith(
          status: StoreFavoritesStatus.ready,
          favorites: favorites,
        ),
      );
      return true;
    } on StoreFavoritesException catch (e) {
      emit(
        state.copyWith(
          errorMessage: () => e.message,
          lastFailureCode: () => e.code,
        ),
      );
      return false;
    }
  }

  /// The heart tap: removes the product from the favorites.
  Future<void> remove(String userId, String productId) async {
    if (state.removingId != null) return;
    emit(state.copyWith(removingId: () => productId));
    try {
      await _repository.remove(userId, productId);
      final favorites = state.favorites
          .where((f) => f.productId != productId)
          .toList(growable: false);
      emit(state.copyWith(favorites: favorites, removingId: () => null));
    } on StoreFavoritesException catch (e) {
      emit(
        state.copyWith(removingId: () => null, errorMessage: () => e.message),
      );
    }
  }

  /// The card tap.
  void openProduct(String productId) {
    _eventBus.emit(StoreFavoriteProductOpened(productId: productId));
  }
}
