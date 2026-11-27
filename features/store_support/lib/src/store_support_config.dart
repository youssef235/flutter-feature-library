/// Typed mount-time configuration for the store support feature (rule
/// 9): the host passes it to `StoreSupportFeature`, never edits feature
/// code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `quick_replies_enabled: yes`.
final class StoreSupportConfig {
  const StoreSupportConfig({this.quickRepliesEnabled = true});

  /// Whether the quick-reply chips row (تتبع طلبي / إرجاع منتج ...) is
  /// shown above the composer (design so3).
  final bool quickRepliesEnabled;

  static const StoreSupportConfig defaults = StoreSupportConfig();

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'quick_replies_enabled':
  /// 'no'}`.
  factory StoreSupportConfig.fromMap(Map<String, String> values) {
    final enabled = values['quick_replies_enabled'];
    return StoreSupportConfig(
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
      other is StoreSupportConfig &&
      other.quickRepliesEnabled == quickRepliesEnabled;

  @override
  int get hashCode => quickRepliesEnabled.hashCode;
}
