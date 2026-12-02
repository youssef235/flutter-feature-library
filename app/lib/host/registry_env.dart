import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';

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
  
  /// The theme_mode feature's config (a ThemeModeConfig, null when the
  /// feature is not composed). Typed Object? so this file imports no feature.
  final Object? themeModeConfig;
}
