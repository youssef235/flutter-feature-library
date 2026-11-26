import 'package:app_core/app_core.dart';

/// Emitted when the user taps "إتمام الطلب". The checkout feature
/// (a later batch) listens; the cart never imports it.
final class CheckoutRequested extends AppEvent {
  const CheckoutRequested({
    required this.entriesCount,
    required this.total,
  });

  final int entriesCount;
  final double total;
}
