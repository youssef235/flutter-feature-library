/// Mount-time configuration for the store favorites feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreFavoritesConfig {
  const StoreFavoritesConfig({this.gridColumns = 2});

  /// Cards per row in the favorites grid (design so1 shows 2).
  final int gridColumns;

  static const StoreFavoritesConfig defaults = StoreFavoritesConfig();

  /// The manifest's `grid_columns` (2, 3), read from an app's settings.
  factory StoreFavoritesConfig.fromMap(Map<String, String> values) {
    final raw = values['grid_columns'];
    final parsed = raw == null ? 2 : int.tryParse(raw);
    if (parsed != 2 && parsed != 3) {
      throw ArgumentError.value(
        raw,
        'grid_columns',
        'Unknown grid_columns value.',
      );
    }
    return StoreFavoritesConfig(gridColumns: parsed!);
  }

  StoreFavoritesConfig copyWith({int? gridColumns}) =>
      StoreFavoritesConfig(gridColumns: gridColumns ?? this.gridColumns);
}
