import 'menu.dart';

/// The in-progress customization of one dish on the detail screen: a
/// size (required when the dish has sizes), any extras, and a quantity.
/// All price math lives here, never in widgets (rule 12).
final class DishSelection {
  const DishSelection._({
    required this.item,
    required this.sizeId,
    required this.extraIds,
    required this.quantity,
  });

  /// Starts a selection for [item]: the first size pre-picked when the
  /// dish has sizes (the design marks size as required).
  factory DishSelection.of(MenuItem item) => DishSelection._(
        item: item,
        sizeId: item.sizes.isEmpty ? null : item.sizes.first.id,
        extraIds: const {},
        quantity: 1,
      );

  final MenuItem item;
  final String? sizeId;
  final Set<String> extraIds;
  final int quantity;

  /// The price of one customized dish before quantity.
  double get unitPrice {
    final base = item.sizes.isEmpty
        ? item.price
        : item.sizes.firstWhere((size) => size.id == sizeId).price;
    final extrasTotal = item.extras
        .where((extra) => extraIds.contains(extra.id))
        .fold<double>(0, (sum, extra) => sum + extra.price);
    return base + extrasTotal;
  }

  /// Total shown on the add-to-cart bar.
  double get totalPrice => unitPrice * quantity;

  bool get canAddToCart => item.sizes.isEmpty || sizeId != null;

  DishSelection withSize(String id) => DishSelection._(
      item: item, sizeId: id, extraIds: extraIds, quantity: quantity);

  DishSelection withExtraToggled(String id) => DishSelection._(
        item: item,
        sizeId: sizeId,
        extraIds: extraIds.contains(id)
            ? extraIds.where((e) => e != id).toSet()
            : {...extraIds, id},
        quantity: quantity,
      );

  DishSelection withQuantity(int value) => DishSelection._(
      item: item,
      sizeId: sizeId,
      extraIds: extraIds,
      quantity: value < 1 ? 1 : value);
}
