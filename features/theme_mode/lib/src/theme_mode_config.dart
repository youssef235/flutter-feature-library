/// Appearance choices of the feature.
enum AppearanceMode {
  light,
  dark,
  system;

  static AppearanceMode parse(String value) => switch (value) {
    'light' => light,
    'dark' => dark,
    'system' => system,
    _ => throw ArgumentError.value(value, 'default_mode', 'Unknown mode.'),
  };
}

/// Typed mount-time configuration (rule 9); defaults match module.yaml.
final class ThemeModeConfig {
  const ThemeModeConfig({
    this.defaultMode = AppearanceMode.light,
    this.persistChoice = true,
  });

  final AppearanceMode defaultMode;
  final bool persistChoice;

  factory ThemeModeConfig.fromMap(Map<String, String> values) {
    final persist = values['persist_choice'];
    if (persist != null && persist != 'enabled' && persist != 'disabled') {
      throw ArgumentError.value(persist, 'persist_choice', 'Unknown option.');
    }
    return ThemeModeConfig(
      defaultMode: AppearanceMode.parse(values['default_mode'] ?? 'light'),
      persistChoice: persist != 'disabled',
    );
  }
}
