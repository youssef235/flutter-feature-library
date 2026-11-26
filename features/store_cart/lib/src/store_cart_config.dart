/// Mount-time configuration for the store cart (rule 9). Mirrors the
/// `configuration` block of module.yaml.
final class StoreCartConfig {
  const StoreCartConfig({
    this.freeShippingThreshold = 5000,
  });

  /// Free delivery once the discounted subtotal reaches this many
  /// pounds; the s6 progress bar fills against it. 0 disables the bar.
  final double freeShippingThreshold;

  static const StoreCartConfig defaults = StoreCartConfig();

  StoreCartConfig copyWith({double? freeShippingThreshold}) =>
      StoreCartConfig(
        freeShippingThreshold:
            freeShippingThreshold ?? this.freeShippingThreshold,
      );
}
