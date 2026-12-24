import '../../store_coupons_strings.dart';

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
  active('active'),
  used('used'),
  expired('expired');

  const StoreCouponState(this.wire);

  final String wire;

  /// The state's word in the app's own language.
  String get label => switch (this) {
    StoreCouponState.active => StoreCouponsStrings.forAppLanguage.stateActive,
    StoreCouponState.used => StoreCouponsStrings.forAppLanguage.stateUsed,
    StoreCouponState.expired => StoreCouponsStrings.forAppLanguage.stateExpired,
  };

  static StoreCouponState parse(String? wire) => StoreCouponState.values
      .firstWhere((s) => s.wire == wire, orElse: () => StoreCouponState.active);
}
