import 'package:app_core/app_core.dart';

/// Emitted when checkout confirms (s7 تأكيد الطلب). The host or an orders
/// feature picks it up; the cart never imports orders (rule 11).
final class StoreOrderPlaced extends AppEvent {
  const StoreOrderPlaced({
    required this.orderNumber,
    required this.itemCount,
    required this.total,
    required this.shippingLabel,
    required this.addressLabel,
  });

  final String orderNumber;
  final int itemCount;
  final double total;
  final String shippingLabel;
  final String addressLabel;
}
