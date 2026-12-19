import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_base.dart';
import 'fonts.dart';
import 'generated/registry.g.dart';
import 'host/generated_app.dart';
import 'host/feature_hooks.g.dart';
import 'feature_settings_catalog.dart';
import 'feature_settings_values.dart';
import 'host/generated_config.dart';
import 'host/registry_env.dart';

/// Entry point of a generated app (D8, D9, D14). Built with
/// `flutter build ... -t lib/main_generated.dart`. It imports no builder
/// code: no apps_store, apps_api, components_screen, home_screen or
/// version_guard. Customers sign in on `/app-auth/{appId}`; an empty
/// BANNA_APP_ID stops the app with a clear message.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Screens ask for the newest data when the app comes back to the front.
  AppRefresh.install();
  GeneratedConfig.composedIds = composedFeatureIds;
  // The owner's choices, with anything the manifests no longer offer dropped:
  // a value saved before an option was renamed falls back to the default the
  // manifest declares instead of failing the app at start. A missing or
  // unreadable asset drops every choice, which is the same as an app that was
  // built with none.
  try {
    final catalog = await FeatureSettingsCatalog.load();
    GeneratedConfig.featureSettings = catalog.sanitize(
      GeneratedConfig.featureSettings,
    );
  } catch (_) {
    GeneratedConfig.featureSettings = FeatureValues.empty;
  }
  final error = GeneratedConfig.error;
  if (error != null) {
    runApp(_ConfigError(message: error));
    return;
  }
  GeneratedConfig.applyTheme();
  // The families the first screen draws with, before anything paints; the
  // other bundled families arrive after the first frame (lib/fonts.dart).
  await loadFonts();
  final preferences = await SharedPreferences.getInstance();
  final eventBus = EventBus();
  final apiClient = GeneratedConfig.apiBaseUrl.isEmpty
      ? null
      : HttpApiClient(baseUrl: apiBaseWithVersion(GeneratedConfig.apiBaseUrl));
  final context = FeatureContext(
    eventBus: eventBus,
    storage: _PreferencesStore(preferences),
    apiClient: apiClient,
  );
  final features = buildRegistry(
    RegistryEnv(
      context: context,
      apiClient: apiClient,
      authConfig: AuthConfig(
        socialLogin: false,
        appName: GeneratedConfig.appName.isEmpty
            ? null
            : GeneratedConfig.appName,
      ),
      authBasePath: GeneratedConfig.authBasePathFor(GeneratedConfig.appId),
      themeModeConfig: themeModeConfigFor(dark: GeneratedConfig.darkByDefault),
    ),
  );
  runApp(
    GeneratedApp(
      eventBus: eventBus,
      features: features,
      template: GeneratedConfig.template,
      apiClient: apiClient,
      restaurantId: GeneratedConfig.restaurantId,
      restaurantName: GeneratedConfig.restaurantName,
    ),
  );
}

final class _PreferencesStore implements KeyValueStore {
  _PreferencesStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> delete(String key) => _preferences.remove(key);
}

class _ConfigError extends StatelessWidget {
  const _ConfigError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textDirection: TextDirection.ltr),
        ),
      ),
    ),
  );
}
