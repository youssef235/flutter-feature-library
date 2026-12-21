import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/store_checkout_connector.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts the reads the payment screen makes.
///
/// The live app read `methods` and `config` twice on the first open of the
/// payment step because the host wired the checkout hand-off itself while the
/// connector wired it too. A second hand-off of the same checkout shows up
/// here as a second read.
final class _CountingPaymentRepository implements StorePaymentRepository {
  final FakeStorePaymentRepository _inner = FakeStorePaymentRepository();

  int methodsReads = 0;
  int configReads = 0;

  @override
  Future<List<StorePaymentMethod>> methods(String userId) {
    methodsReads++;
    return _inner.methods(userId);
  }

  @override
  Future<bool> cardOnline(String userId) {
    configReads++;
    return _inner.cardOnline(userId);
  }

  @override
  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  }) => _inner.addCard(userId, brand: brand, last4: last4, expiry: expiry);

  @override
  Future<StorePaymentMethod> addWallet(
    String userId, {
    required String brand,
  }) => _inner.addWallet(userId, brand: brand);

  @override
  Future<void> remove(String userId, int methodId) =>
      _inner.remove(userId, methodId);

  @override
  Future<List<InstallmentPlan>> installments(double total) =>
      _inner.installments(total);

  @override
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) => _inner.createIntent(
    userId,
    orderNumber: orderNumber,
    amountMinor: amountMinor,
    description: description,
  );

  @override
  Future<PaymentIntent> intent(String userId, String intentId) =>
      _inner.intent(userId, intentId);
}

void main() {
  test('a checkout reaches the payment screen once, not twice', () async {
    final bus = EventBus();
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    final cart = StoreCartFeature()..init(ctx);
    final payments = _CountingPaymentRepository();
    final payment = StorePaymentFeature(repository: payments)..init(ctx);
    StoreCheckoutConnector(
      eventBus: bus,
      features: [cart, payment],
      sessionUserId: () => 'u1',
    ).mount();

    bus.emit(const StoreCheckoutStarted(200));
    await Future<void>.delayed(const Duration(milliseconds: 400));

    expect(payments.methodsReads, 1);
    expect(payments.configReads, 1);
  });
}
