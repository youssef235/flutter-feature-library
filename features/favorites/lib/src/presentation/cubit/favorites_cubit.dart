import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../../favorites_events.dart';
import 'favorites_state.dart';

/// The user's favorites: load, add (incoming contract for hosts),
/// remove, and add-to-cart, which goes out as
/// [FavoriteAddToCartRequested] for the host to forward to the cart -
/// the favorites feature never imports the cart.
final class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({
    required FavoritesRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const FavoritesState());

  final FavoritesRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  /// Loads the signed-in user's favorites.
  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: FavoritesStatus.loading));
    try {
      final items = await _repository.favoritesOf(userId);
      emit(state.copyWith(status: FavoritesStatus.ready, items: items));
    } on FavoritesException catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  /// Incoming contract: the host forwards a "favorite this dish" intent
  /// from another feature (e.g. the catalog's heart button).
  Future<void> onDishFavorited({
    required String itemId,
    required String itemName,
    required double price,
    required double rating,
  }) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final items = await _repository.add(
        userId,
        FavoriteItem(
          itemId: itemId,
          itemName: itemName,
          price: price,
          rating: rating,
        ),
      );
      emit(state.copyWith(status: FavoritesStatus.ready, items: items));
    } on FavoritesException catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  Future<void> remove(String itemId) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final items = await _repository.remove(userId, itemId);
      emit(state.copyWith(status: FavoritesStatus.ready, items: items));
    } on FavoritesException catch (e) {
      emit(
        state.copyWith(
          status: FavoritesStatus.failure,
          errorMessage: e.message,
        ),
      );
    }
  }

  /// "أضف للسلة": emits for the host; the cart owns what happens next.
  void addToCart(FavoriteItem item) {
    _eventBus.emit(
      FavoriteAddToCartRequested(
        itemId: item.itemId,
        itemName: item.itemName,
        unitPrice: item.price,
      ),
    );
  }
}
