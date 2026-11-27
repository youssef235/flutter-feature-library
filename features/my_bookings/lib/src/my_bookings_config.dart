/// Typed mount-time configuration for the my bookings feature
/// (rule 9). Defaults match module.yaml: `cancel_enabled: yes`.
final class MyBookingsConfig {
  const MyBookingsConfig({this.cancelEnabled = true});

  /// Whether the إلغاء / إلغاء الحجز actions show (designs b7-b8).
  final bool cancelEnabled;

  static const MyBookingsConfig defaults = MyBookingsConfig();

  factory MyBookingsConfig.fromMap(Map<String, String> values) {
    final enabled = values['cancel_enabled'];
    return MyBookingsConfig(
      cancelEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          enabled,
          'cancel_enabled',
          'Unknown cancel_enabled value.',
        ),
      },
    );
  }
}
