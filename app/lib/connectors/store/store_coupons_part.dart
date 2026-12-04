import 'package:feature_store_coupons/feature_store_coupons.dart';

import '../store_part.dart';

/// Loads the coupons data of the signed-in user.
final class StoreCouponsPart extends StorePart {
  const StoreCouponsPart();

  @override
  String? get featureId => 'store_coupons';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreCouponsFeature>()?.loadFor(uid);
  }
}
