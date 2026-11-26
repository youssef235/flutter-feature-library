import 'package:app_core/app_core.dart';

/// Emitted when the user taps "أضف للسلة" on a favorite. The host maps
/// it onto the cart's incoming contract; favorites never imports the
/// cart (composition by events).
final class FavoriteAddToCartRequested extends AppEvent {
  const FavoriteAddToCartRequested({
    required this.itemId,
    required this.itemName,
    required this.unitPrice,
  });

  final String itemId;
  final String itemName;
  final double unitPrice;
}
