/// A payment intent from the platform backend
/// (`POST /api/v1/payments/{userId}/intents`).
///
/// The gateway's webhook goes to the server, never to the app: the only
/// source of truth for a payment's outcome is `GET .../intents/{id}`.
final class PaymentIntent {
  const PaymentIntent({
    required this.id,
    required this.amountMinor,
    required this.currency,
    required this.status,
    required this.checkoutUrl,
  });

  /// "pi-..." — the id every later read uses.
  final String id;

  /// The amount in the smallest unit (piasters), as the backend counts it.
  final int amountMinor;

  /// "EGP" — upper case on the wire.
  final String currency;

  final PaymentIntentStatus status;

  /// The gateway's payment page, opened in the browser or a web view.
  final String checkoutUrl;

  /// PAID, FAILED and CANCELED never change again, so polling stops there.
  bool get isFinal => status != PaymentIntentStatus.pending;

  PaymentIntent withStatus(PaymentIntentStatus value) => PaymentIntent(
    id: id,
    amountMinor: amountMinor,
    currency: currency,
    status: value,
    checkoutUrl: checkoutUrl,
  );
}

/// The four states the backend reports; [wire] is the JSON value.
enum PaymentIntentStatus {
  pending('PENDING'),
  paid('PAID'),
  failed('FAILED'),
  canceled('CANCELED');

  const PaymentIntentStatus(this.wire);

  final String wire;

  /// An unknown or missing value stays [pending]: the screen keeps asking
  /// instead of inventing an outcome.
  static PaymentIntentStatus parse(Object? wire) {
    for (final status in PaymentIntentStatus.values) {
      if (status.wire == wire) return status;
    }
    return PaymentIntentStatus.pending;
  }
}
