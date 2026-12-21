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
        appBar: AppBar(
          title: Text(strings.title),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: strings.back,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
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
                          style: TextStyle(color: Midnight.danger),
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
        ).textTheme.titleSmall?.copyWith(color: Midnight.muted),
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
    return Row(
      key: const Key('settings.theme'),
      children: [
        for (final (mode, label, icon) in [
          (AppThemeMode.system, strings.system, Icons.settings_suggest),
          (AppThemeMode.light, strings.light, Icons.light_mode),
          (AppThemeMode.dark, strings.dark, Icons.dark_mode),
        ]) ...[
          Expanded(
            child: _Segment(
              label: label,
              icon: icon,
              selected: selected == mode,
              onTap: () => onSelected(mode),
            ),
          ),
          if (mode != AppThemeMode.dark) const SizedBox(width: 8),
        ],
      ],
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
    return Row(
      key: const Key('settings.language'),
      children: [
        for (final (code, label) in [('en', 'English'), ('ar', 'العربية')]) ...[
          Expanded(
            child: _Segment(
              label: label,
              selected: selected == code,
              onTap: () => onSelected(code),
            ),
          ),
          if (code == 'en') const SizedBox(width: 8),
        ],
      ],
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
    return InkWell(
      key: const Key('settings.notifications'),
      onTap: () => onChanged(!enabled),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            // A square switch: the language has no pills.
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: enabled ? Midnight.action : Colors.transparent,
                border: Border.all(
                  color: enabled ? Midnight.action : Midnight.line,
                ),
              ),
              child: enabled
                  ? Icon(Icons.check, size: 16, color: Midnight.bg)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.notifications,
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    strings.notificationsHint,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One square segment of a two-or-three way choice: hairline when off, the
/// accent fill with the canvas ink when on. No pills, no shadows.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Midnight.bg : Midnight.ink;
    return Material(
      color: selected ? Midnight.action : Colors.transparent,
      borderRadius: BorderRadius.circular(2),
      child: InkWell(
        borderRadius: BorderRadius.circular(2),
        onTap: onTap,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: Midnight.line),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(label, style: MidnightType.label.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
