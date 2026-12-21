import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';

import 'build_config.dart';

/// The repositories the embedded preview builds by hand, in one place, so a
/// choice the owner made cannot be dropped on the way to the screen.
///
/// The preview of a template with no app (the wizard, before an app exists)
/// builds a few features on their in-memory fakes, because there is no app and
/// no signed-in customer to run them against. Every one of those fakes is
/// audited here against the settings the manifests declare:
///
///  * store_cart's fake prices the cart itself, so its free-shipping threshold
///    is a real copy of the `free_shipping_threshold` setting. It must be given
///    the owner's value; left at the constructor's default the preview showed
///    5,000 for every app, and the same shot came back whatever the owner
///    chose.
///  * the catalog, store catalog, booking and cart fakes carry sample content
///    (dishes, products, branches, lines). None of them holds a value a
///    manifest setting governs: `calories`, `ratings`, `flash_sale_enabled`,
///    `coupons` and `service_fee` are read by the screens from the feature's
///    typed config, which the host already builds from the same settings.
///
/// So this file has one entry per fake that duplicates a setting, and nothing
/// else: a new one belongs here, not inline in main.dart.
/// [storage] is the preview's own slice of the device preferences: the cart
/// a visitor builds survives a reload, the way the real app's cart does.
/// [lookup] prices a product the sample catalog does not know from the app's
/// own catalog, so a previewed pharmacy's products land in the cart instead
/// of being refused as unknown.
StoreCartRepository previewStoreCartRepository({
  required bool seeded,
  KeyValueStore? storage,
  ({String name, double price, double? old})? Function(String productId)?
  lookup,
}) => FakeStoreCartRepository(
  seeded: seeded,
  freeShippingThreshold: storeCartConfig.freeShippingThreshold,
  storage: storage,
  lookup: lookup,
);

/// The cart's own config, read from the app's sanitized settings (see
/// `BuildConfig.featureSettingsFor`): the same value the screen draws with and
/// the fake prices with, so the two can never disagree.
StoreCartConfig get storeCartConfig => StoreCartConfig.fromMap(
  BuildConfig.featureSettingsFor('store_cart'),
);
