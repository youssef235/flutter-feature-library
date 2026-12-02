import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_orders/feature_orders.dart';

import '../restaurant_part.dart';

/// Joins addresses and the orders: the user's default address becomes the
/// checkout's delivery address.
final class RestaurantAddressToOrdersLink extends RestaurantPart {
  const RestaurantAddressToOrdersLink();

  @override
  void mount(RestaurantWiring w) {
    final addresses = w.feature<AddressesFeature>()?.cubit;
    if (addresses == null) return;
    void forward(AddressesState st) {
      final d = st.defaultAddress;
      w.feature<OrdersFeature>()?.onDeliveryAddressChanged(
        d == null ? null : '${d.label} — ${d.details}',
      );
    }

    forward(addresses.state);
    addresses.stream.listen(forward);
  }
}
