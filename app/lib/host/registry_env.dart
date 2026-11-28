import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';

/// Everything the generated registry needs from the host to build features.
/// Fields are referenced by name from docs/feature-factories.json.
final class RegistryEnv {
  const RegistryEnv({
    required this.context,
    required this.apiClient,
    required this.authConfig,
    required this.authBasePath,
    required this.themeModeConfig,
  });

  final FeatureContext context;

  /// Null means the in-memory fakes (no backend).
  final HttpApiClient? apiClient;
  final AuthConfig authConfig;
  final String authBasePath;
  final ThemeModeConfig themeModeConfig;
}
