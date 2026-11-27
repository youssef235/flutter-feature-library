/// Typed mount-time configuration for the booking catalog feature
/// (rule 9): the host passes it to `BookingCatalogFeature`, never edits
/// feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `promo_enabled: yes`.
final class BookingCatalogConfig {
  const BookingCatalogConfig({this.promoEnabled = true});

  /// Whether the promo banner (خصم ٢٥٪ على أول حجز) shows on the home
  /// (design b1).
  final bool promoEnabled;

  static const BookingCatalogConfig defaults = BookingCatalogConfig();

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'promo_enabled': 'no'}`.
  factory BookingCatalogConfig.fromMap(Map<String, String> values) {
    final enabled = values['promo_enabled'];
    return BookingCatalogConfig(
      promoEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          enabled,
          'promo_enabled',
          'Unknown promo_enabled value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BookingCatalogConfig && other.promoEnabled == promoEnabled;

  @override
  int get hashCode => promoEnabled.hashCode;
}
