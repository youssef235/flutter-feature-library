/// Mount-time configuration for the store orders feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
final class StoreOrdersConfig {
  const StoreOrdersConfig({this.showCanceledTab = true});

  /// Whether the ملغية tab appears on the orders list (design s11).
  final bool showCanceledTab;

  static const StoreOrdersConfig defaults = StoreOrdersConfig();

  /// The manifest's `show_canceled_tab` (yes, no), read from an app's settings.
  factory StoreOrdersConfig.fromMap(Map<String, String> values) {
    final raw = values['show_canceled_tab'];
    return StoreOrdersConfig(
      showCanceledTab: switch (raw) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          raw,
          'show_canceled_tab',
          'Unknown show_canceled_tab value.',
        ),
      },
    );
  }

  StoreOrdersConfig copyWith({bool? showCanceledTab}) => StoreOrdersConfig(
    showCanceledTab: showCanceledTab ?? this.showCanceledTab,
  );
}
