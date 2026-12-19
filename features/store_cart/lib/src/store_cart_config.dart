/// Mount-time configuration for the store cart (rule 9). Mirrors the
/// `configuration` block of module.yaml.
final class StoreCartConfig {
  const StoreCartConfig({this.freeShippingThreshold = 5000});

  /// Free delivery once the discounted subtotal reaches this many
  /// pounds; the s6 progress bar fills against it. 0 disables the bar.
  final double freeShippingThreshold;

  static const StoreCartConfig defaults = StoreCartConfig();

  /// The manifest's `free_shipping_threshold` options (5000, 3000, 0), read
  /// from an app's stored settings. Anything else is an error, never a guess.
  factory StoreCartConfig.fromMap(Map<String, String> values) {
    final raw = values['free_shipping_threshold'];
    if (raw == null) return defaults;
    final v = double.tryParse(raw);
    if (v == null || v < 0) {
      throw ArgumentError.value(
        raw,
        'free_shipping_threshold',
        'Unknown free_shipping_threshold value.',
      );
    }
    return StoreCartConfig(freeShippingThreshold: v);
  }

  StoreCartConfig copyWith({double? freeShippingThreshold}) => StoreCartConfig(
    freeShippingThreshold: freeShippingThreshold ?? this.freeShippingThreshold,
  );
}
