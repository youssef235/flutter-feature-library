/// Typed mount-time configuration (rule 9): `quick_replies_enabled: yes`.
final class BookingChatConfig {
  const BookingChatConfig({this.quickRepliesEnabled = true});

  /// Whether the quick-reply chips row shows (design bo2).
  final bool quickRepliesEnabled;

  factory BookingChatConfig.fromMap(Map<String, String> values) {
    final v = values['quick_replies_enabled'];
    return BookingChatConfig(
      quickRepliesEnabled: switch (v) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          v,
          'quick_replies_enabled',
          'Unknown quick_replies_enabled value.',
        ),
      },
    );
  }
}
