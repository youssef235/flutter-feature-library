import 'feature_settings_values.dart';
import 'restaurant_config.dart';
import 'platform_flags.dart';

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

  static const _restaurantIdEnv = String.fromEnvironment('BANNA_RESTAURANT_ID');
  static const _restaurantNameEnv = String.fromEnvironment(
    'BANNA_RESTAURANT_NAME',
  );

  /// Restaurant whose menu the catalog loads. Empty outside the restaurant
  /// template (and the platform app) unless set at build time.
  static String get restaurantId =>
      RestaurantDefaults.idFor(template: template, env: _restaurantIdEnv);

  /// Name printed on the checkout summary; the app's own title outside the
  /// restaurant template.
  static String get restaurantName => RestaurantDefaults.nameFor(
    template: template,
    env: _restaurantNameEnv,
    appTitle: title,
  );
  static const _features = String.fromEnvironment('BANNA_FEATURES');

  static const _currency = String.fromEnvironment('BANNA_CURRENCY');
  static const _language = String.fromEnvironment('BANNA_LANGUAGE');

  static const _themeMode = String.fromEnvironment('BANNA_THEME_MODE');
  static const _primary = String.fromEnvironment('BANNA_PRIMARY');
  static const _secondary = String.fromEnvironment('BANNA_SECONDARY');
  static const _card = String.fromEnvironment('BANNA_CARD');
  static const _background = String.fromEnvironment('BANNA_BG');

  /// The settings the previewed app's owner chose, from the embed URL (`fs=`).
  /// Empty outside a preview and for an app whose owner changed nothing, so
  /// every feature then runs on the default its manifest declares.
  static FeatureValues embedFeatureSettings = FeatureValues.empty;

  /// One feature's settings for this build: [defaults] under the owner's
  /// choices. The defaults are the values the host would otherwise pass by
  /// hand (a platform screen that offers one language, a build that has no
  /// notifications), so a saved choice wins and an unsaved one keeps exactly
  /// what the app did before this existed.
  static Map<String, String> featureSettingsFor(
    String featureId, [
    Map<String, String> defaults = const {},
  ]) => {...defaults, ...embedFeatureSettings.of(featureId)};

  /// The embedded preview (its own page in an iframe) looks the way the
  /// generated app does: light, in the template's colour. It sets this for
  /// its own process only; the platform page never calls it.
  static void applyEmbedTheme(int colorValue) {
    MidnightThemeConfig.light = true;
    MidnightThemeConfig.primary = Color(colorValue);
    MidnightThemeConfig.secondary = null;
  }

  /// Applies the app's own look from the preview URL on top of the template
  /// color. `look` carries `m` (light/dark) and `p`,`s`,`c`,`b` (`RRGGBB`).
  static void applyEmbedLook(Map<String, String> look) {
    if (look.isEmpty) return;
    final colors = <String, String>{
      if (look['p'] != null) 'primaryColor': '#${look['p']}',
      if (look['s'] != null) 'secondaryColor': '#${look['s']}',
      if (look['c'] != null) 'cardColor': '#${look['c']}',
      if (look['b'] != null) 'backgroundColor': '#${look['b']}',
    };
    MidnightThemeConfig.apply(colors);
    MidnightLook.applyFont(look['f']);
    MidnightLook.applyRadius(look['r']);
    // The previewed app's own money and language, so a price in the preview
    // is written the way the built app writes it.
    AppMoney.apply(
      currencyCode: look['cur'] ?? _currency,
      languageCode: look['lang'] ?? _language,
    );
    // Dark mode is hidden (platform_flags.dart): a preview always renders the
    // light look, whatever an older app's saved theme says.
    // The owner's per-feature choices, so the preview runs the features the
    // way the next build will.
    embedFeatureSettings = look['fs'] == null
        ? FeatureValues.empty
        : FeatureValues.fromQuery(look['fs']!);
    final mode = darkModeEnabled ? look['m'] : 'light';
    if (mode == 'dark') {
      MidnightThemeConfig.light = false;
    } else if (mode == 'light') {
      MidnightThemeConfig.light = true;
    }
  }

  /// Applies the app's chosen colors before any feature builds.
  static void applyTheme() {
    AppMoney.apply(currencyCode: _currency, languageCode: _language);
    MidnightThemeConfig.apply({
      'primaryColor': _primary,
      'secondaryColor': _secondary,
      'cardColor': _card,
      'backgroundColor': _background,
    });
    // Generated apps default to light unless they ask for dark. The platform
    // itself is light too (warm paper look), so the login screen matches.
    MidnightThemeConfig.light = !(isGenerated && _themeMode == 'dark');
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
