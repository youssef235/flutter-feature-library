/// Typed mount-time configuration for the rating feature (rule 9):
/// the host passes it to `RatingFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `courier_tip: enabled`.
final class RatingConfig {
  const RatingConfig({this.courierTipEnabled = true});

  /// Whether the tip picker shows under the courier rating (design r13
  /// shows it; a template may disable tipping entirely).
  final bool courierTipEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'courier_tip': 'disabled'}`.
  factory RatingConfig.fromMap(Map<String, String> values) {
    final tip = values['courier_tip'];
    return RatingConfig(
      courierTipEnabled: switch (tip) {
        null || 'enabled' => true,
        'disabled' => false,
        _ => throw ArgumentError.value(
          tip,
          'courier_tip',
          'Unknown courier_tip value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is RatingConfig && other.courierTipEnabled == courierTipEnabled;

  @override
  int get hashCode => courierTipEnabled.hashCode;
}
