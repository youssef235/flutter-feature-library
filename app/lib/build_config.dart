import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';

/// Values baked in by the APK pipeline (`--dart-define`). Empty in the
/// platform (builder) app, set in every generated app.
class BuildConfig {
  const BuildConfig._();

  static const appId = String.fromEnvironment('BANNA_APP_ID');
  static const appName = String.fromEnvironment('BANNA_APP_NAME');
  static const template = String.fromEnvironment('BANNA_TEMPLATE');

  /// Which identity pool a generated app signs in against: `app` (customers
  /// of this app, `/app-auth/{appId}`) or the default `platform`. Stays
  /// `platform` until the backend serves app-auth and the build workflow
  /// passes `BANNA_AUTH_MODE=app`.
  static const authMode = String.fromEnvironment(
    'BANNA_AUTH_MODE',
    defaultValue: 'platform',
  );

  /// Path prefix of the sign-in repository for [mode] and [appId].
  static String authBasePathFor({
    required String mode,
    required String appId,
  }) => mode == 'app' && appId.isNotEmpty
      ? SpringBootAuthRepository.appBasePath(appId)
      : SpringBootAuthRepository.platformBasePath;

  /// The prefix this build uses.
  static String get authBasePath =>
      authBasePathFor(mode: authMode, appId: appId);

  /// Restaurant whose menu the catalog loads; set per tenant at build time.
  static const restaurantId = String.fromEnvironment(
    'BANNA_RESTAURANT_ID',
    defaultValue: 'rest-sharq',
  );
  static const _features = String.fromEnvironment('BANNA_FEATURES');

  static const _themeMode = String.fromEnvironment('BANNA_THEME_MODE');
  static const _primary = String.fromEnvironment('BANNA_PRIMARY');
  static const _secondary = String.fromEnvironment('BANNA_SECONDARY');

  /// Set by the host so a preview can restyle the whole app and restore it.
  static void Function()? rebuildHost;

  /// Shows [t] the way the generated app looks (light, template colour),
  /// runs [open], and restores the dark platform theme when it returns.
  static Future<void> withPreviewTheme(
    int colorValue,
    Future<void> Function() open,
  ) async {
    final prevLight = MidnightThemeConfig.light;
    final prevPrimary = MidnightThemeConfig.primary;
    final prevSecondary = MidnightThemeConfig.secondary;
    MidnightThemeConfig.light = true;
    MidnightThemeConfig.primary = Color(colorValue);
    MidnightThemeConfig.secondary = null;
    rebuildHost?.call();
    try {
      await open();
    } finally {
      MidnightThemeConfig.light = prevLight;
      MidnightThemeConfig.primary = prevPrimary;
      MidnightThemeConfig.secondary = prevSecondary;
      rebuildHost?.call();
    }
  }

  /// Applies the app's chosen colors before any feature builds.
  static void applyTheme() {
    MidnightThemeConfig.apply({
      'primaryColor': _primary,
      'secondaryColor': _secondary,
    });
    // Generated apps default to a light, neutral look; the platform is dark.
    MidnightThemeConfig.light = isGenerated && _themeMode != 'dark';
  }

  static bool get isGenerated => template.isNotEmpty;

  static bool get darkByDefault => _themeMode == 'dark';

  static String get title => appName.isNotEmpty ? appName : 'بَنّاء';

  /// Enabled feature ids: the explicit list, else the template defaults.
  static Set<String> get enabledFeatures {
    final explicit = _features
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toSet();
    if (explicit.isNotEmpty) return explicit;
    final t = AppTemplate.all.where((t) => t.id == template);
    return t.isEmpty ? <String>{} : t.first.components.toSet();
  }
}
