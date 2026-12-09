import 'package:app_core/app_core.dart';

/// Emitted when the user confirms a customized dish. The cart feature
/// (a later batch) listens; the catalog never imports it.
final class DishAddedToCart extends AppEvent {
  const DishAddedToCart({
    required this.itemId,
    required this.itemName,
    this.sizeLabel,
    this.extraLabels = const [],
    required this.quantity,
    required this.totalPrice,
  });

  final String itemId;
  final String itemName;
  final String? sizeLabel;
  final List<String> extraLabels;
  final int quantity;
  final double totalPrice;
}

/// Emitted when the customer taps a dish's heart. [favorite] is the state
/// they asked for. The host forwards it to the favorites feature and pushes
/// the real set back through CatalogCubit.setFavoriteIds; the catalog never
/// imports favorites (rule 11).
final class FavoriteToggleRequested extends AppEvent {
  const FavoriteToggleRequested({
    required this.itemId,
    required this.itemName,
    required this.price,
    required this.rating,
    required this.favorite,
  });

  final String itemId;
  final String itemName;
  final double price;
  final double rating;
  final bool favorite;
}
