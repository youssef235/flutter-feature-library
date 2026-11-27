/// Typed mount-time configuration (rule 9). Defaults match module.yaml:
/// `travel_alert_enabled: yes`.
final class BookingRemindersConfig {
  const BookingRemindersConfig({this.travelAlertEnabled = true});

  /// Whether the تنبيه وقت التحرك card shows (design b9).
  final bool travelAlertEnabled;

  factory BookingRemindersConfig.fromMap(Map<String, String> values) {
    final v = values['travel_alert_enabled'];
    return BookingRemindersConfig(
      travelAlertEnabled: switch (v) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          v,
          'travel_alert_enabled',
          'Unknown travel_alert_enabled value.',
        ),
      },
    );
  }
}
