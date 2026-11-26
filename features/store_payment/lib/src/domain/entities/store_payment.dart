/// A saved payment method (design s9): a masked card or an e-wallet.
/// Only safe-to-store fields — never a full PAN.
final class StorePaymentMethod {
  const StorePaymentMethod({
    required this.id,
    required this.kind,
    required this.brand,
    this.last4,
    this.expiry,
  });

  final int id;
  final StorePaymentKind kind;

  /// "فيزا" / "فودافون كاش".
  final String brand;

  /// Cards only: "4210".
  final String? last4;

  /// Cards only: "09/28".
  final String? expiry;

  /// The design's display title.
  String get title => kind == StorePaymentKind.card
      ? 'البطاقة المنتهية بـ $last4'
      : 'محفظة إلكترونية';

  String get subtitle => kind == StorePaymentKind.card
      ? '$brand — تنتهي $expiry'
      : '$brand / انستاباي';
}

enum StorePaymentKind {
  card('CARD'),
  wallet('WALLET');

  const StorePaymentKind(this.wire);

  final String wire;

  static StorePaymentKind parse(String? wire) =>
      StorePaymentKind.values.firstWhere((k) => k.wire == wire,
          orElse: () => StorePaymentKind.card);
}

/// One تقسيط chip (design s9: ٣ شهور ١٬٤٦٣ ج).
final class InstallmentPlan {
  const InstallmentPlan({
    required this.months,
    required this.monthlyAmount,
    required this.totalAmount,
  });

  final int months;
  final double monthlyAmount;
  final double totalAmount;

  String get monthsLabel => switch (months) {
        2 => 'شهرين',
        > 2 && <= 10 => '$months شهور',
        _ => '$months شهر',
      };
}
