import 'package:feature_store_payment/feature_store_payment.dart';

import '../store_part.dart';

/// Loads the payment data of the signed-in user.
final class StorePaymentPart extends StorePart {
  const StorePaymentPart();

  @override
  String? get featureId => 'store_payment';

  @override
  void loadFor(StoreWiring w, String uid) {
    final feature = w.feature<StorePaymentFeature>();
    if (feature == null) return;
    // A checkout already set the total to pay. Loading the screen's data when
    // its route opens must not reset that total to 0, which would blank the
    // amount and disable ادفع (cash on delivery stopped placing orders).
    if (feature.cubit.state.total > 0) return;
    feature.loadFor(uid, total: 0);
  }
}
