import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user_settings.dart';
import '../../settings_config.dart';
import '../../settings_strings.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

/// The settings screen: appearance, language and notifications sections,
/// each shown only when the mounted [SettingsConfig] enables it.
///
/// Pure UI (rule 12): the screen renders [SettingsState] and forwards
/// taps to the cubit; applying theme/locale changes is the host's job,
/// wired through the `SettingsUpdated` event.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.config = const SettingsConfig(),
    this.strings = SettingsStrings.ar,
  });

  final SettingsConfig config;
  final SettingsStrings strings;

  @override
  Widget build(BuildContext context) {
    final rtl = strings == SettingsStrings.ar;
    return Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.title)),
        body: SafeArea(
          child: BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, state) {
              final settings = state.settings;
              return switch (state.status) {
                SettingsStatus.initial || SettingsStatus.loading =>
                  const Center(child: CircularProgressIndicator()),
                SettingsStatus.error when settings == null => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(state.message ?? strings.unavailable),
                  ),
                ),
                _ => ListView(
                  padding: AppFrameInsets.list(
                    context,
                    maxWidth: 720,
                    top: AppSpacing.lg,
                    bottom: AppSpacing.lg,
                  ),
                  children: [
                    if (config.themePicker) ...[
                      SettingsSectionHeader(title: strings.appearance),
                      ThemeModeSelector(
                        strings: strings,
                        selected: settings!.themeMode,
                        onSelected: (mode) =>
                            context.read<SettingsCubit>().setThemeMode(mode),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (config.languages == LanguageOptions.enAr) ...[
                      SettingsSectionHeader(title: strings.language),
                      LanguageSelector(
                        selected: settings!.language,
                        onSelected: (language) =>
                            context.read<SettingsCubit>().setLanguage(language),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    if (config.notificationsToggle)
                      NotificationsTile(
                        strings: strings,
                        enabled: settings!.notificationsEnabled,
                        onChanged: (enabled) => context
                            .read<SettingsCubit>()
                            .setNotificationsEnabled(enabled),
                      ),
                    if (state.status == SettingsStatus.saving)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    if (state.status == SettingsStatus.error &&
                        state.message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Text(
                          state.message!,
                          style: TextStyle(color: AppColors.error),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

/// Small section label above a settings group.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
      ),
    );
  }
}

/// System / light / dark choice.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({
    super.key,
    required this.strings,
    required this.selected,
    required this.onSelected,
  });

  final SettingsStrings strings;
  final AppThemeMode selected;
  final ValueChanged<AppThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AppThemeMode>(
      key: const Key('settings.theme'),
      segments: [
        ButtonSegment(
          value: AppThemeMode.system,
          label: Text(strings.system),
          icon: Icon(Icons.settings_suggest),
        ),
        ButtonSegment(
          value: AppThemeMode.light,
          label: Text(strings.light),
          icon: Icon(Icons.light_mode),
        ),
        ButtonSegment(
          value: AppThemeMode.dark,
          label: Text(strings.dark),
          icon: Icon(Icons.dark_mode),
        ),
      ],
      selected: {selected},
      onSelectionChanged: (modes) => onSelected(modes.first),
    );
  }
}

/// English / Arabic choice, shown only when the mounted config enables it.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<String>(
      key: const Key('settings.language'),
      segments: const [
        ButtonSegment(value: 'en', label: Text('English')),
        ButtonSegment(value: 'ar', label: Text('العربية')),
      ],
      selected: {selected},
      onSelectionChanged: (languages) => onSelected(languages.first),
    );
  }
}

/// The notifications switch row.
class NotificationsTile extends StatelessWidget {
  const NotificationsTile({
    super.key,
    required this.strings,
    required this.enabled,
    required this.onChanged,
  });

  final SettingsStrings strings;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      key: const Key('settings.notifications'),
      title: Text(strings.notifications),
      subtitle: Text(strings.notificationsHint),
      value: enabled,
      onChanged: onChanged,
    );
  }
}
