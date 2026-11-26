/// Typed mount-time configuration for the orders feature (rule 9):
/// the host passes it to `OrdersFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `pickup: enabled`, `notes: enabled`.
final class OrdersConfig {
  const OrdersConfig({
    this.pickupEnabled = true,
    this.notesEnabled = true,
  });

  /// Whether "استلام من الفرع" appears among delivery speeds.
  final bool pickupEnabled;

  /// Whether the restaurant/driver notes field appears.
  final bool notesEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'pickup': 'disabled'}`.
  factory OrdersConfig.fromMap(Map<String, String> values) {
    bool parse(String key, bool fallback) => switch (values[key]) {
          null => fallback,
          'enabled' => true,
          'disabled' => false,
          final other => throw ArgumentError.value(
              other, key, 'Unknown enabled/disabled value.'),
        };
    return OrdersConfig(
      pickupEnabled: parse('pickup', true),
      notesEnabled: parse('notes', true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is OrdersConfig &&
      other.pickupEnabled == pickupEnabled &&
      other.notesEnabled == notesEnabled;

  @override
  int get hashCode => Object.hash(pickupEnabled, notesEnabled);
}
