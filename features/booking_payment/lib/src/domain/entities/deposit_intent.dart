/// A deposit payment intent from the platform backend
/// (`POST /api/v1/payments/{userId}/intents` for a booking).
///
/// The amount is the server's own figure for that booking's deposit. The app
/// shows it and compares against it; it never computes it.
final class DepositIntent {
  const DepositIntent({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.status,
    required this.checkoutUrl,
  });

  /// "pi-..." - the id every later read uses.
  final String id;

  /// The amount in the smallest unit (piasters), as the backend counts it.
  final int amountMinor;

  /// "EGP" - upper case on the wire.
  final String currency;

  final DepositIntentStatus status;

  /// The gateway's payment page.
  final String checkoutUrl;

  /// PAID, FAILED and CANCELED never change again, so polling stops there.
  bool get isFinal => status != DepositIntentStatus.pending;

  bool get isPaid => status == DepositIntentStatus.paid;

  DepositIntent withStatus(DepositIntentStatus value) => DepositIntent(
    id: id,
    amountMinor: amountMinor,
    currency: currency,
    status: value,
    checkoutUrl: checkoutUrl,
  );
}

/// The four states the backend reports; [wire] is the JSON value.
enum DepositIntentStatus {
  pending('PENDING'),
  paid('PAID'),
  failed('FAILED'),
  canceled('CANCELED');

  const DepositIntentStatus(this.wire);

  final String wire;

  /// An unknown or missing value stays [pending]: the screen keeps asking
  /// instead of inventing an outcome.
  static DepositIntentStatus parse(Object? wire) {
    for (final status in DepositIntentStatus.values) {
      if (status.wire == wire) return status;
    }
    return DepositIntentStatus.pending;
  }
}
