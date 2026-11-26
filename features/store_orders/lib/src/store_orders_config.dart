/// Mount-time configuration for the store orders feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreOrdersConfig {
  const StoreOrdersConfig({
    this.showCanceledTab = true,
  });

  /// Whether the ملغية tab appears on the orders list (design s11).
  final bool showCanceledTab;

  static const StoreOrdersConfig defaults = StoreOrdersConfig();

  StoreOrdersConfig copyWith({bool? showCanceledTab}) => StoreOrdersConfig(
        showCanceledTab: showCanceledTab ?? this.showCanceledTab,
      );
}
