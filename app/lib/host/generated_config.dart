import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';

import '../feature_groups.dart';
import '../feature_settings_values.dart';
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

  /// The settings the app's owner chose for its features, as JSON
  /// (`{"catalog":{"calories":"hidden"}}`), written by the platform into the
  /// build. Empty in a build that predates them and in the platform app: every
  /// feature then runs on the default its manifest declares, which is what
  /// every app did before this define existed.
  static const _featureSettings = String.fromEnvironment(
    'BANNA_FEATURE_SETTINGS',
  );

  /// The choices the build was given. [main_generated] replaces it with
  /// [FeatureSettingsCatalog.sanitize]'s answer before any feature is built, so
  /// a value the app's manifests no longer offer is gone before a config reads
  /// it (see the catalog's `sanitize`). */
  static FeatureValues featureSettings = FeatureValues.fromJson(
    _featureSettings,
  );

  /// One feature's settings: [defaults] under the owner's choices. The
  /// defaults are the ones the host would otherwise pass by hand (the
  /// theme_mode default a build asks for), so a saved value wins and an
  /// unsaved one keeps what the app did before.
  static Map<String, String> settingsFor(
    String featureId, [
    Map<String, String> defaults = const {},
  ]) => {...defaults, ...featureSettings.of(featureId)};
  static const _themeMode = String.fromEnvironment('BANNA_THEME_MODE');
  static const _primary = String.fromEnvironment('BANNA_PRIMARY');
  static const _secondary = String.fromEnvironment('BANNA_SECONDARY');
  static const _card = String.fromEnvironment('BANNA_CARD');
  static const _background = String.fromEnvironment('BANNA_BG');

  /// The owner's font and corner picks, saved by the dashboard and passed into
  /// the build by the platform's workflows.
  static const _font = String.fromEnvironment('BANNA_FONT');
  static const _radius = String.fromEnvironment('BANNA_RADIUS');

  /// The app's own money and language, chosen by its owner in the dashboard
  /// and passed into the build by the platform's workflow. Empty in a build
  /// that predates the setting: [AppMoney]'s defaults (EGP, Egyptian Arabic)
  /// then render exactly what the app rendered before.
  static const _currency = String.fromEnvironment('BANNA_CURRENCY');
  static const _language = String.fromEnvironment('BANNA_LANGUAGE');

  /// The families an owner can choose, and the corner rule, live in the theme
  /// layer so the platform preview and the generated app read one list.
  static void applyFont(String id) => MidnightLook.applyFont(id);

  static void applyRadius(String value) => MidnightLook.applyRadius(value);

  /// A generated app always signs its customers in on the app pool
  /// `/api/v1/app-auth/{appId}` (D14); it never reads the auth-mode build define.
  static String authBasePathFor(String appId) =>
      SpringBootAuthRepository.appBasePath(appId);

  /// The message to show instead of starting, or null when the build is
  /// complete. A missing app id would sign customers in on no app.
  /// When [template] is given it is checked too: there is no default
  /// template, so an empty or unknown one stops the app (no hidden store).
  static String? errorFor({
    required String appId,
    String? template,
    Iterable<String>? composed,
  }) {
    if (appId.trim().isEmpty) {
      return 'BANNA_APP_ID is empty: this build has no app id, so customers '
          'cannot sign in. Rebuild with --dart-define=BANNA_APP_ID=<id>.';
    }
    if (template == null) return null;
    final t = templateErrorFor(template);
    if (t != null || composed == null) return t;
    return consistencyErrorFor(template: template, composed: composed);
  }

  /// The message when the [composed] feature ids do not fit [template], or
  /// null. A template owns the groups of its preset's components; core and
  /// shared features fit every template. An open template (the empty app)
  /// owns no group, so it takes the features of any group - the same
  /// exception compose applies at build time. (compose checks this at build
  /// time too; this catches a build that skipped it.)
  static String? consistencyErrorFor({
    required String template,
    required Iterable<String> composed,
  }) {
    if (Presets.byId(template)?.openComponents ?? false) return null;
    const open = {'core', 'shared'};
    final own = {
      for (final c in Presets.byId(template)?.components ?? const <String>[])
        loaderGroupOf(c),
    }..removeAll(open);
    final bad = [
      for (final id in composed)
        if (!open.contains(loaderGroupOf(id)) &&
            !own.contains(loaderGroupOf(id)))
          id,
    ];
    if (bad.isEmpty) return null;
    return 'This build is the "$template" template but it was built with '
        '${bad.join(', ')}, which belong to another template. Rebuild with '
        'the features of "$template".';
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

  static String? get error =>
      errorFor(appId: appId, template: template, composed: composedIds);

  /// The feature ids compiled into this build (set by main_generated from the
  /// registry). Empty until set.
  static Iterable<String> composedIds = const [];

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
  /// The app's money style, before the first price is drawn.
  static void applyMoney() =>
      AppMoney.apply(currencyCode: _currency, languageCode: _language);

  static void applyTheme() {
    applyMoney();
    applyFont(_font);
    applyRadius(_radius);
    MidnightThemeConfig.apply({
      'primaryColor': _primary,
      'secondaryColor': _secondary,
      'cardColor': _card,
      'backgroundColor': _background,
    });
    MidnightThemeConfig.light = _themeMode != 'dark';
  }
}
