import 'package:app_core/app_core.dart';

/// Emitted when the user opens an order's tracking timeline (design s12).
/// Analytics or support features may listen; this feature never imports
/// them (rule 11).
final class StoreOrderTrackingViewed extends AppEvent {
  const StoreOrderTrackingViewed({required this.orderNumber});

  /// e.g. "SH-2841".
  final String orderNumber;
}
