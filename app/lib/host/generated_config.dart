import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';

/// Build-time values of a generated app (`--dart-define`). This is the
/// neutral twin of the builder's BuildConfig: it imports no builder code
/// (D9), so a generated app never pulls the platform screens in.
class GeneratedConfig {
  const GeneratedConfig._();

  static const appId = String.fromEnvironment('BANNA_APP_ID');
  static const appName = String.fromEnvironment('BANNA_APP_NAME');
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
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
  static String? errorFor({required String appId}) => appId.trim().isEmpty
      ? 'BANNA_APP_ID is empty: this build has no app id, so customers '
            'cannot sign in. Rebuild with --dart-define=BANNA_APP_ID=<id>.'
      : null;

  static String? get error => errorFor(appId: appId);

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
