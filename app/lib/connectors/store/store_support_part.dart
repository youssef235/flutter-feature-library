import 'package:feature_store_support/feature_store_support.dart';

import '../store_part.dart';

/// Loads the support data of the signed-in user.
final class StoreSupportPart extends StorePart {
  const StoreSupportPart();

  @override
  String? get featureId => 'store_support';

  @override
  void loadFor(StoreWiring w, String uid) {
    w.feature<StoreSupportFeature>()?.loadFor(uid);
  }
}
