/// Typed mount-time configuration for the store catalog feature (rule 9):
/// the host passes it to `StoreCatalogFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `flash_sale_enabled: yes`.
final class StoreCatalogConfig {
  const StoreCatalogConfig({
    this.flashSaleEnabled = true,
    this.reviewsEnabled = true,
  });

  /// Whether the home screen shows the flash-sale section (عروض الفلاش)
  /// with its countdown.
  final bool flashSaleEnabled;

  /// Whether the product detail links to the reviews screen (design
  /// s13) and the reviews route mounts.
  final bool reviewsEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'flash_sale_enabled': 'no'}`.
  factory StoreCatalogConfig.fromMap(Map<String, String> values) {
    bool parse(String key, String? raw) => switch (raw) {
          null || 'yes' => true,
          'no' => false,
          _ => throw ArgumentError.value(raw, key,
              'Unknown $key value.'),
        };
    return StoreCatalogConfig(
      flashSaleEnabled:
          parse('flash_sale_enabled', values['flash_sale_enabled']),
      reviewsEnabled: parse('reviews_enabled', values['reviews_enabled']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StoreCatalogConfig &&
      other.flashSaleEnabled == flashSaleEnabled &&
      other.reviewsEnabled == reviewsEnabled;

  @override
  int get hashCode => Object.hash(flashSaleEnabled, reviewsEnabled);
}
