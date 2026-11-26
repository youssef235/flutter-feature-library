/// Mount-time configuration for the store favorites feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreFavoritesConfig {
  const StoreFavoritesConfig({
    this.gridColumns = 2,
  });

  /// Cards per row in the favorites grid (design so1 shows 2).
  final int gridColumns;

  static const StoreFavoritesConfig defaults = StoreFavoritesConfig();

  StoreFavoritesConfig copyWith({int? gridColumns}) =>
      StoreFavoritesConfig(
        gridColumns: gridColumns ?? this.gridColumns,
      );
}
