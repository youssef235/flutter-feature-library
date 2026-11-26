/// One coupon in the store wallet (design so2).
final class StoreCoupon {
  const StoreCoupon({
    required this.code,
    required this.title,
    required this.terms,
    required this.validityLabel,
    this.headline = '',
    required this.state,
  });

  /// "SEASON30".
  final String code;

  /// "٣٠٪ خصم".
  final String title;

  /// "تخفيضات نهاية الموسم على كل الأحذية — حد أقصى ٥٠٠ ج".
  final String terms;

  /// "ينتهي ٣٠ نوفمبر".
  final String validityLabel;

  /// The promotion name shown as the card headline ("تخفيضات نهاية
  /// الموسم"); falls back to [validityLabel] when the backend sends none.
  final String headline;
  final StoreCouponState state;
}

enum StoreCouponState {
  active('active', 'استخدام'),
  used('used', 'مستخدم'),
  expired('expired', 'منتهي');

  const StoreCouponState(this.wire, this.arabicLabel);

  final String wire;
  final String arabicLabel;

  static StoreCouponState parse(String? wire) =>
      StoreCouponState.values.firstWhere((s) => s.wire == wire,
          orElse: () => StoreCouponState.active);
}
