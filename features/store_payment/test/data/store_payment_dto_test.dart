import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a method the backend sends without a brand or an installment '
      'count still parses', () {
    final card = StorePaymentMethodDto.fromJson({
      'id': 3,
      'kind': 'CARD',
      'last4': '1111',
    }).method;
    expect(card.brand, '');
    expect(card.kind, StorePaymentKind.card);

    final plan = InstallmentPlanDto.fromJson({
      'monthlyAmount': 100.0,
      'totalAmount': 600.0,
    }).plan;
    expect(plan.months, 0);
    expect(plan.totalAmount, 600.0);
  });

  test('the method dto decodes cards and wallets', () {
    final card = StorePaymentMethodDto.fromJson({
      'id': 1,
      'kind': 'CARD',
      'brand': 'فيزا',
      'last4': '4210',
      'expiry': '09/28',
    }).method;
    expect(card.kind, StorePaymentKind.card);
    expect(card.title, 'البطاقة المنتهية بـ 4210');
    expect(card.subtitle, 'فيزا — تنتهي 09/28');
    final wallet = StorePaymentMethodDto.fromJson({
      'id': 2,
      'kind': 'WALLET',
      'brand': 'فودافون كاش',
      'last4': null,
      'expiry': null,
    }).method;
    expect(wallet.kind, StorePaymentKind.wallet);
    expect(wallet.title, 'محفظة إلكترونية');
  });

  test('the plan dto decodes the installment chips', () {
    final plan = InstallmentPlanDto.fromJson({
      'months': 6,
      'monthlyAmount': 753.0,
      'totalAmount': 4518.0,
    }).plan;
    expect(plan.months, 6);
    expect(plan.monthlyAmount, 753);
  });
}
