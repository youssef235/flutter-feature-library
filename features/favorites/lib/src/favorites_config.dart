/// Typed mount-time configuration for the favorites feature (rule 9):
/// the host passes it to `FavoritesFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `ratings: visible`.
final class FavoritesConfig {
  const FavoritesConfig({this.ratingsVisible = true});

  /// Whether the ★ rating shows on each card (design r14 shows it).
  final bool ratingsVisible;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'ratings': 'hidden'}`.
  factory FavoritesConfig.fromMap(Map<String, String> values) {
    final ratings = values['ratings'];
    return FavoritesConfig(
      ratingsVisible: switch (ratings) {
        null || 'visible' => true,
        'hidden' => false,
        _ => throw ArgumentError.value(
          ratings,
          'ratings',
          'Unknown ratings value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FavoritesConfig && other.ratingsVisible == ratingsVisible;

  @override
  int get hashCode => ratingsVisible.hashCode;
}
