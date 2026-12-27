import '../../domain/entities/payment_intent.dart';
import '../../domain/entities/store_payment.dart';
import '../../domain/repositories/store_payment_repository.dart';

/// Offline payments seeded with the design s9's methods (فيزا ٤٢١٠ +
/// فودافون كاش). Mirrors the backend's installment rates.
final class FakeStorePaymentRepository implements StorePaymentRepository {
  final List<StorePaymentMethod> _methods = [
    const StorePaymentMethod(
      id: 1,
      kind: StorePaymentKind.card,
      brand: 'فيزا',
      last4: '4210',
      expiry: '09/28',
    ),
    const StorePaymentMethod(
      id: 2,
      kind: StorePaymentKind.wallet,
      brand: 'فودافون كاش',
    ),
  ];
  var _nextId = 3;

  /// What the server's /payments/{id}/config says; tests flip it.
  bool cardOnlineValue = true;

  @override
  Future<bool> cardOnline(String userId) async => cardOnlineValue;

  final Map<String, PaymentIntent> _intents = {};
  var _nextIntent = 1;

  /// Stands in for the gateway: the real webhook goes to the server, never
  /// to the app, so offline a test settles an intent by hand.
  void settle(String intentId, PaymentIntentStatus status) {
    final intent = _intents[intentId];
    if (intent != null) _intents[intentId] = intent.withStatus(status);
  }

  /// The fake has no order store: a provided amount keeps the seeded look,
  /// otherwise a fixed demo amount stands in.
  int _amount(String orderNumber, {int? provided}) => provided ?? 1200000;

  @override
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (orderNumber.trim().isEmpty) {
      throw const StorePaymentException(
        'order_not_found',
        'الطلب غير موجود، لا نستطيع بدء الدفع',
      );
    }
    final amount = _amount(orderNumber, provided: amountMinor);
    if (amount <= 0 || amount > 100000000) {
      throw const StorePaymentException(
        'amount_invalid',
        'المبلغ لازم يكون أكبر من صفر وأقل من الحد المسموح',
      );
    }
    const code = 'EGP';
    if (code.length != 3) {
      throw const StorePaymentException(
        'currency_invalid',
        'العملة لازم تكون 3 حروف',
      );
    }
    if (description != null && description.length > 200) {
      throw const StorePaymentException(
        'description_too_long',
        'الوصف أطول من 200 حرف',
      );
    }
    final id = 'pi-fake-${_nextIntent}';
    _nextIntent++;
    final intent = PaymentIntent(
      id: id,
      amountMinor: amount,
      currency: code,
      status: PaymentIntentStatus.pending,
      checkoutUrl: 'http://localhost:8080/pay/$id',
    );
    _intents[id] = intent;
    return intent;
  }

  @override
  Future<PaymentIntent> intent(String userId, String intentId) async {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final found = _intents[intentId];
    if (found == null) {
      throw const StorePaymentException('intent_not_found', 'النية غير موجودة');
    }
    return found;
  }

  @override
  Future<List<StorePaymentMethod>> methods(String userId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return List.unmodifiable(_methods);
  }

  @override
  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (!RegExp(r'^\d{4}$').hasMatch(last4)) {
      throw const StorePaymentException(
        'invalid',
        'آخر ٤ أرقام من البطاقة غير صحيحة',
      );
    }
    final method = StorePaymentMethod(
      id: _nextId++,
      kind: StorePaymentKind.card,
      brand: brand,
      last4: last4,
      expiry: expiry,
    );
    _methods.add(method);
    return method;
  }

  @override
  Future<StorePaymentMethod> addWallet(
    String userId, {
    required String brand,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final method = StorePaymentMethod(
      id: _nextId++,
      kind: StorePaymentKind.wallet,
      brand: brand,
    );
    _methods.add(method);
    return method;
  }

  @override
  Future<void> remove(String userId, int methodId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    _methods.removeWhere((m) => m.id == methodId);
  }

  @override
  Future<List<InstallmentPlan>> installments(double total) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (total <= 0) {
      throw const StorePaymentException(
        'invalid',
        'الإجمالي لازم يكون أكبر من صفر',
      );
    }
    // The backend's rates: 3mo 2.25%, 6mo 5.25%, 12mo 10.5%.
    return [
      for (final (months, rate) in [(3, 0.0225), (6, 0.0525), (12, 0.105)])
        InstallmentPlan(
          months: months,
          monthlyAmount: (total * (1 + rate) / months).roundToDouble(),
          totalAmount: (total * (1 + rate)).roundToDouble(),
        ),
    ];
  }
}
