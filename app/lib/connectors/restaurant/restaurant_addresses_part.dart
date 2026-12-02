import 'package:feature_addresses/feature_addresses.dart';

import '../restaurant_part.dart';

/// Loads the addresses feature's per-user data on sign-in.
final class RestaurantAddressesPart extends RestaurantPart {
  const RestaurantAddressesPart();

  @override
  void loadFor(RestaurantWiring w, String uid) {
    w.feature<AddressesFeature>()?.loadFor(uid);
  }
}
