import '../entities/payment_intent.dart';
import '../entities/store_payment.dart';

/// Saved payment methods + installment pricing.
abstract interface class StorePaymentRepository {
  Future<List<StorePaymentMethod>> methods(String userId);

  /// Whether this app can take a card online: the owner's Paymob setup,
  /// read from the server. Never inferred from the customer's saved cards.
  Future<bool> cardOnline(String userId);

  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  });

  Future<StorePaymentMethod> addWallet(String userId, {required String brand});

  Future<void> remove(String userId, int methodId);

  /// The s9 تقسيط chips for an order total.
  Future<List<InstallmentPlan>> installments(double total);

  /// Creates a payment intent for the store order [orderNumber] and returns
  /// it with the gateway's checkoutUrl to open. The server takes the amount
  /// from the order, so no amount is sent.
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  });

  /// Reads an intent's current state. This is the only source of truth for
  /// a payment's outcome; the webhook is the gateway's route, not the app's.
  Future<PaymentIntent> intent(String userId, String intentId);
}

/// Domain failure for the payment feature; [message] is user-presentable.
final class StorePaymentException implements Exception {
  const StorePaymentException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StorePaymentException($code): $message';
}
