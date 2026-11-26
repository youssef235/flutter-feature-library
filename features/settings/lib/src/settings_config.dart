/// Which languages the settings screen offers. The values mirror the
/// `languages` options declared in module.yaml.
enum LanguageOptions {
  /// English and Arabic.
  enAr,

  /// English only; the language section is hidden.
  enOnly;

  static LanguageOptions parse(String value) => switch (value) {
        'en_ar' => LanguageOptions.enAr,
        'en_only' => LanguageOptions.enOnly,
        _ => throw ArgumentError.value(
            value, 'languages', 'Unknown languages option.'),
      };
}

/// Typed mount-time configuration for the settings feature (rule 9): the
/// host passes it to `SettingsFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `languages: en_ar`, `theme_picker: enabled`,
/// `notifications_toggle: enabled`.
final class SettingsConfig {
  const SettingsConfig({
    this.languages = LanguageOptions.enAr,
    this.themePicker = true,
    this.notificationsToggle = true,
  });

  /// Which languages the language section offers.
  final LanguageOptions languages;

  /// Whether the appearance (theme) section appears.
  final bool themePicker;

  /// Whether the notifications switch appears.
  final bool notificationsToggle;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g.
  /// `{'languages': 'en_only', 'theme_picker': 'disabled'}`.
  factory SettingsConfig.fromMap(Map<String, String> values) {
    bool parseToggle(String key, String? value) => switch (value) {
          null || 'enabled' => true,
          'disabled' => false,
          _ => throw ArgumentError.value(value, key, 'Unknown toggle value.'),
        };
    final languages = values['languages'];
    return SettingsConfig(
      languages: languages == null
          ? LanguageOptions.enAr
          : LanguageOptions.parse(languages),
      themePicker: parseToggle('theme_picker', values['theme_picker']),
      notificationsToggle:
          parseToggle('notifications_toggle', values['notifications_toggle']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SettingsConfig &&
      other.languages == languages &&
      other.themePicker == themePicker &&
      other.notificationsToggle == notificationsToggle;

  @override
  int get hashCode => Object.hash(languages, themePicker, notificationsToggle);
}
