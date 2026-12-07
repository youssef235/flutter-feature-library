import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart' show NavigatorState;

import 'connector.dart';
import 'store/store_checkout_link.dart';
import 'store_part.dart';

NavigatorState? _noNavigator() => null;

/// The checkout hand-off on its own: it needs the cart and the payment screen,
/// nothing else. It mounts when both are composed, so a build without the
/// store catalog still gets a working "تأكيد الطلب" and a build without either
/// package never imports one.
final class StoreCheckoutConnector extends Connector {
  StoreCheckoutConnector({
    required EventBus eventBus,
    required List<FeatureModule> features,
    required String? Function() sessionUserId,
    NavigatorState? Function() navigator = _noNavigator,
    HttpApiClient? apiClient,
    String? Function()? customerName,
  }) : _wiring = StoreWiring(
         eventBus: eventBus,
         features: features,
         sessionUserId: sessionUserId,
         navigator: navigator,
         apiClient: apiClient,
         customerName: customerName,
       );

  final StoreWiring _wiring;

  @override
  String get id => 'store_checkout';

  @override
  Set<String> get requires => const {'store_cart', 'store_payment'};

  @override
  void mount() => const StoreCheckoutLink().mount(_wiring);
}
