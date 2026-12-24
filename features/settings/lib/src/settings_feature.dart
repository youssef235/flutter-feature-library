import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'settings_config.dart';
import 'settings_strings.dart';
import 'domain/repositories/settings_repository.dart';
import 'data/repositories/fake_settings_repository.dart';
import 'presentation/cubit/settings_cubit.dart';
import 'presentation/screens/settings_screen.dart';

/// The `settings` feature module: theme, language and notification
/// preferences, ready to drop into any host app.
///
/// Inject [SpringBootSettingsRepository] to run against the platform
/// backend; the default [FakeSettingsRepository] keeps the feature fully
/// usable offline.
///
/// Mount-time behavior is set through [SettingsConfig] (rule 9): which
/// sections appear, never by editing feature code.
final class SettingsFeature extends FeatureModule {
  SettingsFeature({
    SettingsRepository? repository,
    this.config = const SettingsConfig(),
    SettingsStrings? strings,
  }) : strings = strings ?? SettingsStrings.forAppLanguage,
       _repositoryOverride = repository;

  static const String settingsRoute = '/settings';

  /// The mounted configuration; defaults match module.yaml.
  final SettingsConfig config;

  /// The words the screen shows (Arabic unless the host passes English).
  final SettingsStrings strings;

  final SettingsRepository? _repositoryOverride;
  late final SettingsRepository _repository;
  late final SettingsCubit _cubit;

  /// The live cubit, available after [init].
  SettingsCubit get cubit => _cubit;

  @override
  String get id => 'settings';

  @override
  String get title => strings.title;

  @override
  String get initialRoute => settingsRoute;

  @override
  void init(FeatureContext context) {
    _repository =
        _repositoryOverride ?? FakeSettingsRepository(store: context.storage);
    _cubit = SettingsCubit(repository: _repository, eventBus: context.eventBus);
  }

  /// Entry point for hosts: loads the signed-in user's preferences. Safe
  /// to call again after a user switch.
  Future<void> loadFor(String userId) => _cubit.load(userId);

  @override
  Map<String, WidgetBuilder> get routes => {
    settingsRoute: (_) => BlocProvider.value(
      value: _cubit,
      child: SettingsScreen(config: config, strings: strings),
    ),
  };
}
