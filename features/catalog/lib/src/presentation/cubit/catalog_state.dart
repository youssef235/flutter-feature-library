import '../../domain/entities/dish_selection.dart';
import '../../domain/entities/menu.dart';

enum CatalogStatus { initial, loading, ready, failure }

/// Everything the menu and dish-detail screens render.
final class CatalogState {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.menu,
    this.selectedCategoryId,
    this.selection,
    this.errorMessage,
    this.query = '',
    this.favoriteIds = const {},
  });

  final CatalogStatus status;
  final RestaurantMenu? menu;

  /// The highlighted category tab; its items fill the list.
  final String? selectedCategoryId;

  /// The open dish-detail customization, or null on the menu screen.
  final DishSelection? selection;

  final String? errorMessage;

  /// What the search box holds. Empty means the category tabs drive the list.
  final String query;

  /// Dish ids the signed-in customer has hearted (the truth from the
  /// favorites feature, pushed by the host).
  final Set<String> favoriteIds;

  /// True while the search box has something in it.
  bool get isSearching => query.trim().isNotEmpty;

  /// Items of the selected category (empty before load). While a search is
  /// running the whole menu is searched, not only the open category, so a
  /// dish is never hidden behind a tab the customer is not on.
  List<MenuItem> get visibleItems {
    final menu = this.menu;
    if (menu == null) return const [];
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return menu.itemsOf(selectedCategoryId);
    return menu.items
        .where(
          (item) =>
              item.name.toLowerCase().contains(needle) ||
              item.description.toLowerCase().contains(needle),
        )
        .toList();
  }

  CatalogState copyWith({
    CatalogStatus? status,
    RestaurantMenu? menu,
    String? selectedCategoryId,
    DishSelection? Function()? selection,
    String? errorMessage,
    String? query,
    Set<String>? favoriteIds,
  }) => CatalogState(
    status: status ?? this.status,
    menu: menu ?? this.menu,
    selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
    selection: selection == null ? this.selection : selection(),
    errorMessage: errorMessage,
    query: query ?? this.query,
    favoriteIds: favoriteIds ?? this.favoriteIds,
  );
}
