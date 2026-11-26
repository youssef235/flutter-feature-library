/// One coupon in the user's wallet (design ro2). [state] is
/// server-owned: active / used / expired.
final class Coupon {
  const Coupon({
    required this.code,
    required this.title,
    required this.terms,
    required this.validityLabel,
    this.state = CouponState.active,
  });

  /// e.g. SHARQ25.
  final String code;

  /// e.g. خصم ٢٥٪ على أي طلب.
  final String title;

  /// e.g. حد أقصى للخصم ١٠٠ ج — على كل المنيو.
  final String terms;

  /// Ready Arabic line from the server: صالح حتى الخميس ٢٧ نوفمبر.
  final String validityLabel;
  final CouponState state;

  bool get isActive => state == CouponState.active;

  Coupon copyWith({CouponState? state}) => Coupon(
        code: code,
        title: title,
        terms: terms,
        validityLabel: validityLabel,
        state: state ?? this.state,
      );

  @override
  bool operator ==(Object other) =>
      other is Coupon &&
      other.code == code &&
      other.title == title &&
      other.terms == terms &&
      other.validityLabel == validityLabel &&
      other.state == state;

  @override
  int get hashCode => Object.hash(code, title, terms, validityLabel, state);
}

enum CouponState { active, used, expired }

/// The "قريب من كوبون جديد!" card: orders left toward the next coupon.
final class CouponProgress {
  const CouponProgress({
    required this.ordersRemaining,
    required this.ordersRequired,
    required this.rewardTitle,
  });

  final int ordersRemaining;
  final int ordersRequired;
  final String rewardTitle;

  /// Bar fill for the design's progress bar (66% in ro2).
  double get fraction => ordersRequired <= 0
      ? 0
      : (ordersRequired - ordersRemaining) / ordersRequired;

  @override
  bool operator ==(Object other) =>
      other is CouponProgress &&
      other.ordersRemaining == ordersRemaining &&
      other.ordersRequired == ordersRequired &&
      other.rewardTitle == rewardTitle;

  @override
  int get hashCode =>
      Object.hash(ordersRemaining, ordersRequired, rewardTitle);
}
