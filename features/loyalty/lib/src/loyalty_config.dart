/// Typed mount-time configuration for the loyalty feature (rule 9):
/// the host passes it to `LoyaltyFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `redeem_enabled: yes`.
final class LoyaltyConfig {
  const LoyaltyConfig({this.redeemEnabled = true});

  /// Whether tapping a reward redeems it. A template may show the wallet
  /// read-only.
  final bool redeemEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'redeem_enabled': 'no'}`.
  factory LoyaltyConfig.fromMap(Map<String, String> values) {
    final enabled = values['redeem_enabled'];
    return LoyaltyConfig(
      redeemEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          enabled,
          'redeem_enabled',
          'Unknown redeem_enabled value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LoyaltyConfig && other.redeemEnabled == redeemEnabled;

  @override
  int get hashCode => redeemEnabled.hashCode;
}
