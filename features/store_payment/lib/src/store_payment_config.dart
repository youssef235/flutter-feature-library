/// Mount-time configuration for the store payment feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StorePaymentConfig {
  const StorePaymentConfig({
    this.installmentsEnabled = true,
  });

  /// Whether the تقسيط (valU / سهولة) option and its 3/6/12-month chips
  /// appear (design s9).
  final bool installmentsEnabled;

  static const StorePaymentConfig defaults = StorePaymentConfig();

  StorePaymentConfig copyWith({bool? installmentsEnabled}) =>
      StorePaymentConfig(
        installmentsEnabled: installmentsEnabled ?? this.installmentsEnabled,
      );
}
