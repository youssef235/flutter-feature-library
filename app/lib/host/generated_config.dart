import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';

import '../presets/presets.dart';
import '../restaurant_config.dart';
import '../shell/preview_shell.dart';

/// Build-time values of a generated app (`--dart-define`). This is the
/// neutral twin of the builder's BuildConfig: it imports no builder code
/// (D9), so a generated app never pulls the platform screens in.
class GeneratedConfig {
  const GeneratedConfig._();

  static const appId = String.fromEnvironment('BANNA_APP_ID');
  static const appName = String.fromEnvironment('BANNA_APP_NAME');
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const template = String.fromEnvironment('BANNA_TEMPLATE');
  static const _restaurantIdEnv = String.fromEnvironment('BANNA_RESTAURANT_ID');
  static const _restaurantNameEnv = String.fromEnvironment(
    'BANNA_RESTAURANT_NAME',
  );
  static const _features = String.fromEnvironment('BANNA_FEATURES');
  static const _themeMode = String.fromEnvironment('BANNA_THEME_MODE');
  static const _primary = String.fromEnvironment('BANNA_PRIMARY');
  static const _secondary = String.fromEnvironment('BANNA_SECONDARY');

  /// A generated app always signs its customers in on the app pool
  /// `/api/v1/app-auth/{appId}` (D14); it never reads the auth-mode build define.
  static String authBasePathFor(String appId) =>
      SpringBootAuthRepository.appBasePath(appId);

  /// The message to show instead of starting, or null when the build is
  /// complete. A missing app id would sign customers in on no app.
  /// When [template] is given it is checked too: there is no default
  /// template, so an empty or unknown one stops the app (no hidden store).
  static String? errorFor({required String appId, String? template}) {
    if (appId.trim().isEmpty) {
      return 'BANNA_APP_ID is empty: this build has no app id, so customers '
          'cannot sign in. Rebuild with --dart-define=BANNA_APP_ID=<id>.';
    }
    return template == null ? null : templateErrorFor(template);
  }

  /// The message for a [template] that cannot start an app, or null.
  static String? templateErrorFor(String template) {
    if (template.trim().isEmpty) {
      return 'BANNA_TEMPLATE is empty: this build does not say which template '
          'it is, so there are no tabs to show. Rebuild with '
          '--dart-define=BANNA_TEMPLATE=<template>.';
    }
    if (!Presets.tabs.containsKey(template)) {
      return 'BANNA_TEMPLATE "$template" is not a template with tabs '
          '(known: ${Presets.tabs.keys.join(', ')}). Rebuild with a known '
          'template.';
    }
    return null;
  }

  static String? get error => errorFor(appId: appId, template: template);

  /// The tabs of [template], from its preset. Throws for an unknown one.
  static List<PreviewTab> tabsFor(String template) {
    final err = templateErrorFor(template);
    if (err != null) throw StateError(err);
    return Presets.tabs[template]!;
  }

  /// The restaurant this build loads: the build define, else the preset's
  /// sample restaurant when its data asks for it, else empty.
  static String get restaurantId =>
      RestaurantDefaults.idFor(template: template, env: _restaurantIdEnv);

  /// The name printed on checkout: the build define, else the sample name
  /// for a restaurant preset, else the app title.
  static String get restaurantName => RestaurantDefaults.nameFor(
    template: template,
    env: _restaurantNameEnv,
    appTitle: title,
  );

  static String get title => appName.isNotEmpty ? appName : 'التطبيق';

  static bool get darkByDefault => _themeMode == 'dark';

  /// The ids the build asked for (informational: the registry decides what
  /// is actually compiled in).
  static Set<String> get requestedFeatures => _features
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toSet();

  /// Applies the app's chosen colours before any feature builds. Generated
  /// apps default to a light, neutral look.
  static void applyTheme() {
    MidnightThemeConfig.apply({
      'primaryColor': _primary,
      'secondaryColor': _secondary,
    });
    MidnightThemeConfig.light = _themeMode != 'dark';
  }
}
