/// Mount-time configuration for the store orders feature (rule 9).
/// Mirrors the `configuration` block of module.yaml.
import 'domain/prescription_picker.dart';

final class StoreOrdersConfig {
  const StoreOrdersConfig({this.showCanceledTab = true, this.prescriptionPicker});

  /// Supplies the prescription photo. When null the upload affordance is
  /// hidden and the feature carries no picker of its own.
  final PrescriptionPicker? prescriptionPicker;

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

  StoreOrdersConfig copyWith({
    bool? showCanceledTab,
    PrescriptionPicker? prescriptionPicker,
  }) => StoreOrdersConfig(
    showCanceledTab: showCanceledTab ?? this.showCanceledTab,
    prescriptionPicker: prescriptionPicker ?? this.prescriptionPicker,
  );
}
