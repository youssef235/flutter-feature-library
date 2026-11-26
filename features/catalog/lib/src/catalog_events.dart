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
