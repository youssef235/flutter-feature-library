/// One b9 reminder card: copy from the server plus the user's switch.
final class ReminderOption {
  const ReminderOption({
    required this.key,
    required this.title,
    required this.channel,
    required this.description,
    required this.enabled,
    this.available = true,
  });

  /// dayBefore, twoHours or travelAlert.
  final String key;
  final String title;
  final String channel;
  final String description;
  final bool enabled;

  /// Whether the reminder is actually delivered today. A row the server marks
  /// unavailable (or the app cannot vouch for) is drawn as «قريبًا» with no
  /// switch: measured live, «تنبيه وقت التحرك» was an ON, tappable switch
  /// while its own copy said it was not sent yet.
  final bool available;
}

/// The settings view (design b9).
final class RemindersView {
  const RemindersView({required this.options, required this.enabledCount});

  final List<ReminderOption> options;
  final int enabledCount;

  bool isEnabled(String key) =>
      options.where((o) => o.key == key).firstOrNull?.enabled ?? false;
}

/// An upcoming booking row under حجوزاتك الجاية; the host fills these
/// from the bus, this feature never imports my_bookings (rule 11).
final class UpcomingReminder {
  const UpcomingReminder({required this.title, required this.whenLabel});

  final String title;
  final String whenLabel;
}
