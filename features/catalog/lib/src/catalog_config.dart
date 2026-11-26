/// Typed mount-time configuration for the catalog feature (rule 9):
/// the host passes it to `CatalogFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `ratings: visible`, `calories: visible`.
final class CatalogConfig {
  const CatalogConfig({
    this.showRatings = true,
    this.showCalories = true,
  });

  /// Whether rating stars and counts appear.
  final bool showRatings;

  /// Whether calorie counts appear on the dish detail screen.
  final bool showCalories;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'calories': 'hidden'}`.
  factory CatalogConfig.fromMap(Map<String, String> values) {
    bool parse(String key, bool fallback) => switch (values[key]) {
          null => fallback,
          'visible' => true,
          'hidden' => false,
          final other => throw ArgumentError.value(
              other, key, 'Unknown visibility value.'),
        };
    return CatalogConfig(
      showRatings: parse('ratings', true),
      showCalories: parse('calories', true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CatalogConfig &&
      other.showRatings == showRatings &&
      other.showCalories == showCalories;

  @override
  int get hashCode => Object.hash(showRatings, showCalories);
}
