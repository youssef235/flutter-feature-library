import 'package:app_core/app_core.dart';

/// Emitted when the user taps أضف للسلة on the product detail. The host
/// forwards it to the store cart (a later module); the catalog never
/// imports cart (rule 11).
final class StoreProductAddedToCart extends AppEvent {
  const StoreProductAddedToCart({
    required this.productId,
    required this.productName,
    required this.sizeLabel,
    required this.colorLabel,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String productName;
  final String sizeLabel;
  final String colorLabel;
  final int quantity;
  final double unitPrice;
}

/// Emitted when the user taps اكتب تقييمك on the reviews screen (design
/// s13). A review-composer feature or the host picks it up; the catalog
/// never imports them (rule 11).
final class StoreReviewWriteRequested extends AppEvent {
  const StoreReviewWriteRequested({required this.productId});

  final String productId;
}

/// Emitted when the user taps a product's heart. [favorite] is the state
/// the user asked for. The host forwards it to the favorites feature and
/// pushes the real set back through StoreCatalogCubit.setFavoriteIds; the
/// catalog never imports favorites (rule 11).
final class StoreFavoriteToggleRequested extends AppEvent {
  const StoreFavoriteToggleRequested({
    required this.productId,
    required this.productName,
    required this.price,
    required this.rating,
    required this.favorite,
  });

  final String productId;
  final String productName;
  final double price;
  final double rating;
  final bool favorite;
}
