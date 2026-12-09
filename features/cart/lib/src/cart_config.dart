/// Typed mount-time configuration for the cart feature (rule 9):
/// the host passes it to `CartFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `coupons: enabled`, `service_fee: charged` (٥ ج, per design r5),
/// and no delivery price: the fee is the chosen delivery city's price,
/// handed in by the host, and 0 when the app defines no cities.
final class CartConfig {
  const CartConfig({
    this.couponsEnabled = true,
    this.serviceFee = 5,
    this.deliveryFee = 0,
  });

  /// Whether the promo-code field appears.
  final bool couponsEnabled;

  /// رسوم الخدمة.
  final double serviceFee;

  /// رسوم التوصيل من مدينة التوصيل اللي العميل اختارها. ٠ لما التطبيق
  /// مفيهوش مدن متعرّفة، والشيك أوت بيقول للمالك يحدّدها.
  final double deliveryFee;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'coupons': 'disabled'}`.
  factory CartConfig.fromMap(Map<String, String> values) {
    final coupons = values['coupons'];
    final serviceFee = values['service_fee'];
    return CartConfig(
      couponsEnabled: switch (coupons) {
        null || 'enabled' => true,
        'disabled' => false,
        _ => throw ArgumentError.value(
          coupons,
          'coupons',
          'Unknown coupons value.',
        ),
      },
      serviceFee: switch (serviceFee) {
        null || 'charged' => 5,
        'free' => 0,
        _ => throw ArgumentError.value(
          serviceFee,
          'service_fee',
          'Unknown service_fee value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CartConfig &&
      other.couponsEnabled == couponsEnabled &&
      other.serviceFee == serviceFee &&
      other.deliveryFee == deliveryFee;

  @override
  int get hashCode => Object.hash(couponsEnabled, serviceFee, deliveryFee);
}
