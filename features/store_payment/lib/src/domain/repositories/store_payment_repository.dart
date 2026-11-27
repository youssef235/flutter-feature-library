import '../entities/store_payment.dart';

/// Saved payment methods + installment pricing.
abstract interface class StorePaymentRepository {
  Future<List<StorePaymentMethod>> methods(String userId);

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
}

/// Domain failure for the payment feature; [message] is user-presentable.
final class StorePaymentException implements Exception {
  const StorePaymentException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StorePaymentException($code): $message';
}
