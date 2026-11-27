/// Typed mount-time configuration for the support feature (rule 9):
/// the host passes it to `SupportFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `quick_replies_enabled: yes`.
final class SupportConfig {
  const SupportConfig({this.quickRepliesEnabled = true});

  /// Whether the quick-reply chips row (وين طلبي؟ / مشكلة في الدفع ...)
  /// is shown above the composer.
  final bool quickRepliesEnabled;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'quick_replies_enabled':
  /// 'no'}`.
  factory SupportConfig.fromMap(Map<String, String> values) {
    final enabled = values['quick_replies_enabled'];
    return SupportConfig(
      quickRepliesEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          enabled,
          'quick_replies_enabled',
          'Unknown quick_replies_enabled value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SupportConfig &&
      other.quickRepliesEnabled == quickRepliesEnabled;

  @override
  int get hashCode => quickRepliesEnabled.hashCode;
}
