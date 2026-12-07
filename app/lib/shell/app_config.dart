import 'package:app_core/app_core.dart';

import '../platform_flags.dart';

/// The server's config for one app, read from `GET /api/v1/app-config` with
/// the app's own token.
///
/// The build decides what the app contains: the template, the features and
/// the look baked in at build time. The server's list can only close a
/// feature of that build, never add one the build does not have, so nothing
/// here can promise a screen the APK was not built with.
class ServerAppConfig {
  const ServerAppConfig({
    this.appId,
    this.name,
    this.template,
    this.features,
    this.theme,
  });

  final String? appId;
  final String? name;
  final String? template;

  /// The features the server allows. Null when the answer carried no
  /// `features` key at all, which is not the same as an empty list: a
  /// missing list says nothing, an empty list closes everything.
  final List<String>? features;

  final Map<String, dynamic>? theme;

  static ServerAppConfig fromJson(Map<String, dynamic> json) {
    final raw = json['features'];
    return ServerAppConfig(
      appId: _text(json['appId']),
      name: _text(json['name']),
      template: _text(json['template']),
      features: raw is List
          ? [
              for (final f in raw)
                if (f is String && f.trim().isNotEmpty) f.trim(),
            ]
          : null,
      theme: json['theme'] is Map<String, dynamic>
          ? json['theme'] as Map<String, dynamic>
          : null,
    );
  }

  static String? _text(Object? v) {
    final s = v is String ? v.trim() : '';
    return s.isEmpty ? null : s;
  }
}

/// The features an app shows: the build's own list, minus anything the
/// server closed. An id the build does not have is ignored, and a null
/// server list leaves the build's list as it is.
Set<String> shownFeatures(
  Set<String> buildFeatures,
  Iterable<String>? serverFeatures,
) {
  if (serverFeatures == null) return buildFeatures;
  final allowed = serverFeatures.toSet();
  return {
    for (final id in buildFeatures)
      if (allowed.contains(id)) id,
  };
}

/// Reads the app's config with [client], which carries the app's token.
///
/// Returns null when the answer is not an object: a server that is down, or
/// a route that does not exist yet, must never blank an app that works.
Future<ServerAppConfig?> loadServerAppConfig(HttpApiClient client) async {
  final body = await client.getJsonAny('/api/v1/app-config');
  if (body is! Map<String, dynamic>) return null;
  return ServerAppConfig.fromJson(body);
}

/// Puts the server's theme on the app's own tokens.
///
/// The app is the owner's, not the builder's: once the server answers with a
/// look, that look is what the customer sees. A missing or empty theme leaves
/// the colours the build shipped with, so an older backend cannot blank an
/// app that works. Dark mode stays hidden (see platform_flags.dart): a server
/// that still asks for it gets the light look.
void applyServerTheme(Map<String, dynamic>? theme) {
  if (theme == null || theme.isEmpty) return;
  MidnightThemeConfig.apply(theme);
  MidnightThemeConfig.light = !(darkModeEnabled && theme['mode'] == 'dark');
}
