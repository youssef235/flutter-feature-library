/// PUBLIC API of the `theme_mode` feature module.
///
/// Optional feature: lets the user switch between light, dark and system
/// appearance. It never touches colors itself. It emits [ThemeModeChanged]
/// and the host applies it to the app theme (rule 11).
library;

export 'src/theme_mode_config.dart';
export 'src/theme_mode_events.dart';
export 'src/theme_mode_feature.dart';
export 'src/theme_mode_strings.dart';
