import 'package:app_core/app_core.dart';

/// Emitted when a rating is submitted. The host marks the order rated
/// and navigates away; the rating feature never imports orders.
final class OrderRated extends AppEvent {
  const OrderRated({required this.orderId});

  final int orderId;
}
