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
        'آخر ٤ أرقام من البطاقة مش صح',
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
