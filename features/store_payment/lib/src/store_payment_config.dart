/// Mount-time configuration for the store payment feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StorePaymentConfig {
  const StorePaymentConfig({this.installmentsEnabled = true});

  /// Whether the تقسيط option and its 3/6/12-month chips
  /// appear (design s9).
  final bool installmentsEnabled;

  static const StorePaymentConfig defaults = StorePaymentConfig();

  /// The manifest's `installments_enabled` (yes, no), read from an app's
  /// settings.
  factory StorePaymentConfig.fromMap(Map<String, String> values) {
    final raw = values['installments_enabled'];
    return StorePaymentConfig(
      installmentsEnabled: switch (raw) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          raw,
          'installments_enabled',
          'Unknown installments_enabled value.',
        ),
      },
    );
  }

  StorePaymentConfig copyWith({bool? installmentsEnabled}) =>
      StorePaymentConfig(
        installmentsEnabled: installmentsEnabled ?? this.installmentsEnabled,
      );
}
