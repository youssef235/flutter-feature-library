/// Mount-time configuration for the store coupons feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreCouponsConfig {
  const StoreCouponsConfig({this.historyEnabled = true});

  /// Whether the استخدمتها قبل كده (used/expired) section shows
  /// (design so2).
  final bool historyEnabled;

  static const StoreCouponsConfig defaults = StoreCouponsConfig();

  /// The manifest's `history_enabled` (yes, no), read from an app's settings.
  factory StoreCouponsConfig.fromMap(Map<String, String> values) {
    final raw = values['history_enabled'];
    return StoreCouponsConfig(
      historyEnabled: switch (raw) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          raw,
          'history_enabled',
          'Unknown history_enabled value.',
        ),
      },
    );
  }

  StoreCouponsConfig copyWith({bool? historyEnabled}) =>
      StoreCouponsConfig(historyEnabled: historyEnabled ?? this.historyEnabled);
}
