/// PUBLIC API of the `settings` feature module.
///
/// This barrel file is the only file host apps (and the contracts of other
/// features) may import from this package. Everything under `src/` is
/// private implementation and can change without notice.
///
/// Compose it like any feature:
///
/// ```dart
/// final settings = SettingsFeature(config: SettingsConfig())
///   ..init(featureContext);
/// await settings.loadFor(userId);
/// MaterialApp(routes: {...settings.routes});
/// ```
///
/// Incoming contracts (what this feature listens to): none - the host
/// calls [SettingsFeature.loadFor] when the signed-in user changes.
/// Outgoing contracts (what other features may subscribe to):
///  * [SettingsUpdated] - a preference changed; the host applies theme and
///    locale, other features may react to notification or language
///    changes.
library;

export 'src/settings_config.dart';
export 'src/settings_strings.dart';
export 'src/settings_events.dart';
export 'src/settings_feature.dart';
export 'src/presentation/cubit/settings_cubit.dart';
export 'src/presentation/cubit/settings_state.dart';
export 'src/data/repositories/fake_settings_repository.dart';
export 'src/data/repositories/spring_boot_settings_repository.dart';
export 'src/domain/entities/user_settings.dart';
export 'src/domain/repositories/settings_repository.dart';
