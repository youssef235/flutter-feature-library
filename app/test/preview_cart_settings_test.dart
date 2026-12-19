import 'package:banna_app/build_config.dart';
import 'package:banna_app/feature_settings_values.dart';
import 'package:banna_app/preview_wiring.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

/// The preview's cart prices with the owner's free-shipping threshold, not the
/// fake's own default. Before this, an app that chose 3,000 showed the 5,000
/// remainder in the preview and the shot was identical whatever the owner
/// picked: the host passed a default-constructed fake, and the fake is what
/// prices the cart.
void main() {
  tearDown(() => BuildConfig.embedFeatureSettings = FeatureValues.empty);

  Future<StoreCartView> cart() async =>
      previewStoreCartRepository(seeded: true)
          .view('preview', ShippingMethod.delivery);

  test('the owner threshold reaches the preview cart', () async {
    BuildConfig.embedFeatureSettings = FeatureValues.fromQuery(
      'store_cart.free_shipping_threshold:3000',
    );
    final view = await cart();
    expect(view.freeShippingThreshold, 3000);
    // The seeded cart is worth more than 3,000, so it ships free: the bar is
    // full and nothing is left to pay for delivery.
    final discounted = view.subtotal - view.seasonDiscount;
    expect(discounted, greaterThan(3000));
    expect(view.remainingForFreeShipping, 0);
  });

  test('with no choice the cart keeps the manifest default', () async {
    final view = await cart();
    expect(view.freeShippingThreshold, 5000);
    final discounted = view.subtotal - view.seasonDiscount;
    expect(view.remainingForFreeShipping, closeTo(5000 - discounted, 0.01));
  });

  test('a threshold of 0 turns the bar off, as the manifest says', () async {
    BuildConfig.embedFeatureSettings = FeatureValues.fromQuery(
      'store_cart.free_shipping_threshold:0',
    );
    final view = await cart();
    expect(view.freeShippingThreshold, 0);
    expect(view.remainingForFreeShipping, 0);
  });

  test('the two choices give two different carts', () async {
    BuildConfig.embedFeatureSettings = FeatureValues.fromQuery(
      'store_cart.free_shipping_threshold:3000',
    );
    final chosen = await cart();
    BuildConfig.embedFeatureSettings = FeatureValues.empty;
    final untouched = await cart();
    expect(chosen.remainingForFreeShipping,
        isNot(untouched.remainingForFreeShipping));
  });
}
