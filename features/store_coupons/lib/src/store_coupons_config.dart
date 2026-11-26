/// Mount-time configuration for the store coupons feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreCouponsConfig {
  const StoreCouponsConfig({
    this.historyEnabled = true,
  });

  /// Whether the استخدمتها قبل كده (used/expired) section shows
  /// (design so2).
  final bool historyEnabled;

  static const StoreCouponsConfig defaults = StoreCouponsConfig();

  StoreCouponsConfig copyWith({bool? historyEnabled}) =>
      StoreCouponsConfig(
        historyEnabled: historyEnabled ?? this.historyEnabled,
      );
}
