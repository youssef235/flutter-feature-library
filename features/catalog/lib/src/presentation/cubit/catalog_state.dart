import '../../domain/entities/dish_selection.dart';
import '../../domain/entities/menu.dart';

enum CatalogStatus { initial, loading, ready, failure }

/// How the dishes are ordered. Local only: it sorts what the page already
/// holds, it never asks the server for a second list (same chips the store
/// home has).
enum CatalogSort { featured, cheapest, dearest }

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
    this.sort = CatalogSort.featured,
  });

  final CatalogStatus status;
  final RestaurantMenu? menu;

  /// The highlighted category tab; null is the home's own "الكل" tab, which
  /// shows the whole menu — the store home's behaviour.
  final String? selectedCategoryId;

  /// The open dish-detail customization, or null on the menu screen.
  final DishSelection? selection;

  final String? errorMessage;

  /// What the search box holds. Empty means the category tabs drive the list.
  final String query;

  /// Dish ids the signed-in customer has hearted (the truth from the
  /// favorites feature, pushed by the host).
  final Set<String> favoriteIds;

  /// The order the customer picked from the chips.
  final CatalogSort sort;

  /// True while the search box has something in it.
  bool get isSearching => query.trim().isNotEmpty;

  /// True when the home shows the whole menu rather than one section.
  bool get isAllCategories => selectedCategoryId == null;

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

  /// [visibleItems] in the order the chips ask for.
  List<MenuItem> get sortedItems {
    final items = visibleItems;
    return switch (sort) {
      CatalogSort.featured => items,
      CatalogSort.cheapest => [...items]..sort((a, b) => a.price.compareTo(b.price)),
      CatalogSort.dearest => [...items]..sort((a, b) => b.price.compareTo(a.price)),
    };
  }

  /// The whole menu's dishes, whatever tab is open: a shelf is about the
  /// restaurant, not about the section the customer happens to be reading.
  List<MenuItem> get allItems => menu?.items ?? const [];

  /// Dishes the owner put on offer (a price before the discount that is
  /// higher than the price). Empty until the owner sets one in the dashboard.
  List<MenuItem> get discountedItems =>
      [for (final item in allItems) if (item.isDiscounted) item];

  /// Dishes the owner marked as newly added, in the menu's own order.
  List<MenuItem> get newItems =>
      [for (final item in allItems) if (item.isNew) item];

  /// The best rated dishes first; dishes with no rating sink to the end.
  List<MenuItem> get topRated {
    final rated = [for (final item in allItems) if ((item.rating ?? 0) > 0) item];
    rated.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    return rated;
  }

  CatalogState copyWith({
    CatalogStatus? status,
    RestaurantMenu? menu,
    String? selectedCategoryId,
    bool clearCategory = false,
    DishSelection? Function()? selection,
    String? errorMessage,
    String? query,
    Set<String>? favoriteIds,
    CatalogSort? sort,
  }) => CatalogState(
    status: status ?? this.status,
    menu: menu ?? this.menu,
    selectedCategoryId: clearCategory
        ? null
        : (selectedCategoryId ?? this.selectedCategoryId),
    selection: selection == null ? this.selection : selection(),
    errorMessage: errorMessage,
    query: query ?? this.query,
    favoriteIds: favoriteIds ?? this.favoriteIds,
    sort: sort ?? this.sort,
  );
}
