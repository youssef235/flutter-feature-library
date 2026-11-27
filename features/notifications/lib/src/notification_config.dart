/// How the inbox groups its entries. The values mirror the `grouping`
/// options declared in module.yaml.
enum NotificationGrouping {
  /// Day sections: today / yesterday / older dates.
  byDay,

  /// One flat list, newest first.
  flat;

  static NotificationGrouping parse(String value) => switch (value) {
    'by_day' => NotificationGrouping.byDay,
    'flat' => NotificationGrouping.flat,
    _ => throw ArgumentError.value(
      value,
      'grouping',
      'Unknown grouping option.',
    ),
  };
}

/// Typed mount-time configuration for the notifications feature (rule 9):
/// the host passes it to `NotificationsFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `grouping: by_day`, `mark_all_button: enabled`.
final class NotificationConfig {
  const NotificationConfig({
    this.grouping = NotificationGrouping.byDay,
    this.markAllButton = true,
  });

  /// How the inbox list groups entries.
  final NotificationGrouping grouping;

  /// Whether the "mark all as read" action appears.
  final bool markAllButton;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'grouping': 'flat'}`.
  factory NotificationConfig.fromMap(Map<String, String> values) {
    final grouping = values['grouping'];
    final markAll = values['mark_all_button'];
    return NotificationConfig(
      grouping: grouping == null
          ? NotificationGrouping.byDay
          : NotificationGrouping.parse(grouping),
      markAllButton: switch (markAll) {
        null || 'enabled' => true,
        'disabled' => false,
        _ => throw ArgumentError.value(
          markAll,
          'mark_all_button',
          'Unknown mark_all_button value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationConfig &&
      other.grouping == grouping &&
      other.markAllButton == markAllButton;

  @override
  int get hashCode => Object.hash(grouping, markAllButton);
}
