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
  });

  final CatalogStatus status;
  final RestaurantMenu? menu;

  /// The highlighted category tab; its items fill the list.
  final String? selectedCategoryId;

  /// The open dish-detail customization, or null on the menu screen.
  final DishSelection? selection;

  final String? errorMessage;

  /// Items of the selected category (empty before load).
  List<MenuItem> get visibleItems =>
      menu?.itemsOf(selectedCategoryId) ?? const [];

  CatalogState copyWith({
    CatalogStatus? status,
    RestaurantMenu? menu,
    String? selectedCategoryId,
    DishSelection? Function()? selection,
    String? errorMessage,
  }) =>
      CatalogState(
        status: status ?? this.status,
        menu: menu ?? this.menu,
        selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
        selection: selection == null ? this.selection : selection(),
        errorMessage: errorMessage,
      );
}
