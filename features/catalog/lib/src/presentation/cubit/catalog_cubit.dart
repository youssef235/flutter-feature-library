import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../catalog_events.dart';
import '../../domain/entities/dish_selection.dart';
import '../../domain/entities/menu.dart';
import '../../domain/repositories/catalog_repository.dart';
import 'catalog_state.dart';
import '../../catalog_strings.dart';

/// Menu browsing and dish customization: loads a restaurant's menu,
/// filters by category, and holds the open dish's selection. Emits
/// [DishAddedToCart] on confirm so the cart feature can pick it up
/// without the catalog importing it.
final class CatalogCubit extends Cubit<CatalogState> {
  CatalogCubit({
    required CatalogRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const CatalogState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(CatalogException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = CatalogStrings.forAppLanguage;
    return switch (e.code) {
      'restaurant_not_found' => s.restaurantNotFound,
      _ => e.message,
    };
  }


  final CatalogRepository _repository;
  final EventBus _eventBus;

  Future<void> Function()? _retryLoad;

  /// The restaurant the open menu belongs to, so a refresh can re-read it.
  String? _restaurantId;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Loads the menu and selects the first category.
  Future<void> load(String restaurantId) async {
    _restaurantId = restaurantId;
    _retryLoad = () => load(restaurantId);
    emit(state.copyWith(status: CatalogStatus.loading));
    try {
      final menu = await _repository
          .menuOf(restaurantId)
          .timeout(const Duration(seconds: 25));
      emit(
        state.copyWith(
          status: CatalogStatus.ready,
          menu: menu,
          // The home opens on the whole menu, like the store home: the
          // sections and the shelves are about the restaurant, not about one
          // section. The tabs below narrow it when the customer asks.
          clearCategory: true,
        ),
      );
    } on CatalogException catch (e) {
      emit(
        state.copyWith(status: CatalogStatus.failure, errorMessage: _failure(e)),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: CatalogStatus.failure,
          errorMessage: CatalogStrings.forAppLanguage.loadFailed,
        ),
      );
    }
  }

  /// Re-reads the menu without blanking the screen: a tab coming back to the
  /// front must show the owner's newest prices, not a spinner. A failure
  /// leaves what the customer is reading untouched.
  Future<void> refresh() async {
    final restaurantId = _restaurantId;
    if (restaurantId == null) return;
    if (state.status != CatalogStatus.ready) return load(restaurantId);
    try {
      final menu = await _repository
          .menuOf(restaurantId)
          .timeout(const Duration(seconds: 25));
      final open = state.selectedCategoryId;
      final keep = open == null || menu.categories.any((c) => c.id == open);
      emit(
        state.copyWith(
          menu: menu,
          clearCategory: open == null || !keep,
          selectedCategoryId: keep ? open : null,
        ),
      );
    } catch (_) {
      // Keep what the customer sees; the next pull tries again.
    }
  }

  void selectCategory(String categoryId) =>
      emit(state.copyWith(selectedCategoryId: categoryId));

  /// The "الكل" tab: back to the whole menu.
  void selectAll() => emit(state.copyWith(clearCategory: true));

  /// The order chips (cheapest / dearest / the menu's own order).
  void setSort(CatalogSort sort) => emit(state.copyWith(sort: sort));

  /// The menu screen's search box. An empty [query] hands the list back to
  /// the category tabs.
  void search(String query) => emit(state.copyWith(query: query));

  /// Opens the dish detail for [itemId] with a fresh selection.
  void openItem(String itemId) {
    final menu = state.menu;
    if (menu == null) return;
    final item = menu.items.where((i) => i.id == itemId).firstOrNull;
    if (item == null) return;
    emit(state.copyWith(selection: () => DishSelection.of(item)));
  }

  void selectSize(String sizeId) {
    final selection = state.selection;
    if (selection == null) return;
    emit(state.copyWith(selection: () => selection.withSize(sizeId)));
  }

  void toggleExtra(String extraId) {
    final selection = state.selection;
    if (selection == null) return;
    emit(state.copyWith(selection: () => selection.withExtraToggled(extraId)));
  }

  void setQuantity(int quantity) {
    final selection = state.selection;
    if (selection == null) return;
    emit(state.copyWith(selection: () => selection.withQuantity(quantity)));
  }

  /// Confirms the current selection: emits [DishAddedToCart] and returns
  /// to the menu. No-op without a valid selection.
  void addToCart() {
    final selection = state.selection;
    if (selection == null || !selection.canAddToCart) return;
    final item = selection.item;
    _eventBus.emit(
      DishAddedToCart(
        itemId: item.id,
        itemName: item.name,
        sizeLabel: selection.sizeId == null
            ? null
            : item.sizes
                  .firstWhere((size) => size.id == selection.sizeId)
                  .label,
        extraLabels: [
          for (final extra in item.extras)
            if (selection.extraIds.contains(extra.id)) extra.label,
        ],
        quantity: selection.quantity,
        totalPrice: selection.totalPrice,
      ),
    );
    emit(state.copyWith(selection: () => null));
  }

  /// Leaves the dish detail without adding.
  void closeDetail() => emit(state.copyWith(selection: () => null));

  /// Host entry: the dish ids the signed-in customer has hearted. The
  /// favorites feature owns the truth and pushes it here.
  void setFavoriteIds(Set<String> ids) =>
      emit(state.copyWith(favoriteIds: Set.unmodifiable(ids)));

  /// The heart tap: flips at once so the UI answers immediately, and asks
  /// the host to persist the change.
  void toggleFavorite(MenuItem item) {
    final want = !state.favoriteIds.contains(item.id);
    final next = {...state.favoriteIds};
    want ? next.add(item.id) : next.remove(item.id);
    emit(state.copyWith(favoriteIds: Set.unmodifiable(next)));
    _eventBus.emit(
      FavoriteToggleRequested(
        itemId: item.id,
        itemName: item.name,
        price: item.price,
        rating: item.rating ?? 0,
        favorite: want,
      ),
    );
  }
}
