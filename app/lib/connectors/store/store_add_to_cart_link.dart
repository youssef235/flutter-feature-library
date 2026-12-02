import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';

import '../store_part.dart';

/// Joins the catalog and the cart. The catalog never imports the cart: the
/// host maps StoreProductAddedToCart onto the cart's incoming contract.
final class StoreAddToCartLink extends StorePart {
  const StoreAddToCartLink();

  @override
  void mount(StoreWiring w) {
    w.eventBus.on<StoreProductAddedToCart>().listen((event) {
      w.feature<StoreCartFeature>()?.cubit.addProduct(
        productId: event.productId,
        quantity: event.quantity,
        sizeLabel: event.sizeLabel,
        colorLabel: event.colorLabel,
      );
    });
  }
}
