import 'package:feature_store_payment/feature_store_payment.dart';

import '../store_part.dart';

/// Loads the payment data of the signed-in user.
final class StorePaymentPart extends StorePart {
  const StorePaymentPart();

  @override
  String? get featureId => 'store_payment';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StorePaymentFeature>()?.loadFor(uid, total: 0);
  }
}
