import 'package:app_core/app_core.dart';

/// Emitted when the user's default address changes (set explicitly, or
/// automatically when the first address is added or the default is
/// deleted and another is promoted). The host may forward it to checkout
/// flows; the addresses feature never imports orders.
final class DefaultAddressChanged extends AppEvent {
  const DefaultAddressChanged({
    required this.addressId,
    required this.label,
    required this.details,
  });

  final int addressId;
  final String label;
  final String details;
}
