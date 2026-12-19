/// How users identify themselves at sign-in. The values mirror the
/// `identifier_mode` options declared in module.yaml.
enum IdentifierMode {
  email,
  phone,
  namePassword,
  social;

  /// The module.yaml string form.
  String get yamlValue => switch (this) {
    IdentifierMode.email => 'email',
    IdentifierMode.phone => 'phone',
    IdentifierMode.namePassword => 'name_password',
    IdentifierMode.social => 'social',
  };

  static IdentifierMode parse(String value) => switch (value) {
    'email' => IdentifierMode.email,
    'phone' => IdentifierMode.phone,
    'name_password' => IdentifierMode.namePassword,
    'social' => IdentifierMode.social,
    _ => throw ArgumentError.value(
      value,
      'identifier_mode',
      'Unknown identifier mode.',
    ),
  };
}

/// Typed mount-time configuration for the auth feature (rule 9): the host
/// passes it to `AuthFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `identifier_mode: email`, `social_login: disabled`.
final class AuthConfig {
  const AuthConfig({
    this.identifierMode = IdentifierMode.email,
    this.socialLogin = false,
    this.appName,
  });

  /// Which identifier the login and registration forms ask for.
  final IdentifierMode identifierMode;

  /// Whether the social sign-in section appears on the login screen.
  final bool socialLogin;

  /// The generated app's own name. When set, the auth screens show it and
  /// drop the platform brand, tagline and platform promises. Null keeps the
  /// platform wording.
  final String? appName;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g.
  /// `{'identifier_mode': 'phone', 'social_login': 'enabled'}`.
  factory AuthConfig.fromMap(Map<String, String> values) {
    final mode = values['identifier_mode'];
    final social = values['social_login'];
    return AuthConfig(
      identifierMode: mode == null
          ? IdentifierMode.email
          : IdentifierMode.parse(mode),
      socialLogin: switch (social) {
        null || 'disabled' => false,
        'enabled' => true,
        _ => throw ArgumentError.value(
          social,
          'social_login',
          'Unknown social_login value.',
        ),
      },
    );
  }

  /// This config with the app's own settings applied, keeping [appName]: the
  /// app's name is the host's, not a manifest setting, so a config rebuilt
  /// from the settings alone would drop it.
  AuthConfig withSettings(Map<String, String> values) {
    final parsed = AuthConfig.fromMap(values);
    return AuthConfig(
      identifierMode: parsed.identifierMode,
      socialLogin: parsed.socialLogin,
      appName: appName,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AuthConfig &&
      other.identifierMode == identifierMode &&
      other.socialLogin == socialLogin;

  @override
  int get hashCode => Object.hash(identifierMode, socialLogin);
}
