/// Typed mount-time configuration for the store catalog feature (rule 9):
/// the host passes it to `StoreCatalogFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `flash_sale_enabled: yes`.
final class StoreCatalogConfig {
  const StoreCatalogConfig({this.flashSaleEnabled = true});

  /// Whether the home screen shows the flash-sale section (عروض الفلاش)
  /// with its countdown.
  final bool flashSaleEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'flash_sale_enabled': 'no'}`.
  factory StoreCatalogConfig.fromMap(Map<String, String> values) {
    final enabled = values['flash_sale_enabled'];
    return StoreCatalogConfig(
      flashSaleEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(enabled, 'flash_sale_enabled',
            'Unknown flash_sale_enabled value.'),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StoreCatalogConfig &&
      other.flashSaleEnabled == flashSaleEnabled;

  @override
  int get hashCode => flashSaleEnabled.hashCode;
}
