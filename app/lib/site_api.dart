import 'package:app_core/app_core.dart';

import 'ui/build_stages.dart';

/// One website build of an app, exactly as the backend returns it
/// (`GET /apps/{user}/{app}/site`, `/site/builds`, `POST /site/builds`).
final class SiteBuild {
  const SiteBuild({
    required this.buildId,
    required this.status,
    required this.manifestHash,
    required this.stale,
    this.previewUrl,
    this.deployUrl,
    this.paletteName,
    this.pages = const [],
    this.failureCode,
    this.failureMessage,
    this.current = false,
    this.createdAt,
    this.updatedAt,
    this.stages = ServerStages.empty,
  });

  final String buildId;
  final String status;
  final String manifestHash;
  final bool stale;
  final String? previewUrl;
  final String? deployUrl;
  final String? paletteName;
  final List<String> pages;
  final String? failureCode;
  final String? failureMessage;
  final bool current;
  final String? createdAt;
  final String? updatedAt;

  /// The stage list the backend sends with a build (`stages` plus `progress`),
  /// when it sends one. Empty means the server did not say, and the screen
  /// falls back to the statuses it does report.
  final ServerStages stages;

  /// The link the owner opens: the deployed site, or the preview until the
  /// deploy exists.
  String? get link => deployUrl ?? previewUrl;

  bool get running =>
      status == 'QUEUED' || status == 'DISPATCHED' || status == 'IN_PROGRESS';
  bool get succeeded => status == 'SUCCESS';
  bool get failed =>
      status == 'FAILURE' || status == 'TIMED_OUT' || status == 'CANCELED';

  static SiteBuild fromJson(Map<String, dynamic> j) {
    final palette = j['palette'];
    return SiteBuild(
      buildId: '${j['buildId'] ?? ''}',
      status: '${j['status'] ?? ''}',
      manifestHash: '${j['manifestHash'] ?? ''}',
      stale: j['stale'] == true,
      previewUrl: j['previewUrl'] as String?,
      deployUrl: j['deployUrl'] as String?,
      paletteName: palette is Map ? palette['name'] as String? : null,
      pages: (j['pages'] as List?)?.whereType<String>().toList() ?? const [],
      failureCode: j['failureCode'] as String?,
      failureMessage: j['failureMessage'] as String?,
      current: j['current'] == true,
      createdAt: j['createdAt'] as String?,
      updatedAt: j['updatedAt'] as String?,
      stages: ServerStages.fromJson(j['stages'], progress: j['progress']),
    );
  }
}

/// The site of one app: what is running now and the builds behind it.
final class SiteState {
  const SiteState({this.current, this.history = const []});

  final SiteBuild? current;
  final List<SiteBuild> history;

  /// The build to show: the running one if there is one, else the newest.
  SiteBuild? get newest => history.isEmpty ? null : history.first;
  SiteBuild? get shown => newest ?? current;

  static SiteState fromJson(Map<String, dynamic> j) {
    final cur = j['state'];
    return SiteState(
      current: cur is Map ? SiteBuild.fromJson(cur.cast<String, dynamic>()) : null,
      history: (j['history'] as List?)
              ?.whereType<Map>()
              .map((m) => SiteBuild.fromJson(m.cast<String, dynamic>()))
              .toList() ??
          const [],
    );
  }
}

/// Why a press of the build button failed, in words the owner can act on.
///
/// The backend's four answers are different situations, so they get different
/// text: a switched-off server, a build already running, a server with no
/// generator, and an app that is not the token owner's. None of them is a
/// spinner and none of them is retried automatically.
enum SiteBuildRefusal {
  disabled,
  running,
  notConfigured,
  notFound,
  unknown;

  static SiteBuildRefusal of(ApiException e) {
    final code = e.code ?? '';
    if (code == 'SITE_BUILD_DISABLED') return disabled;
    if (code == 'SITE_BUILD_RUNNING') return running;
    if (code == 'SITE_BUILD_NOT_CONFIGURED') return notConfigured;
    if (code == 'APP_NOT_FOUND') return notFound;
    return unknown;
  }

  String get text => switch (this) {
        SiteBuildRefusal.disabled => 'بناء الموقع متوقف على هذا السيرفر.',
        SiteBuildRefusal.running => 'يوجد بناء موقع جارٍ لهذا التطبيق الآن. انتظر انتهاءه.',
        SiteBuildRefusal.notConfigured => 'بناء الموقع غير متاح على هذا السيرفر.',
        SiteBuildRefusal.notFound => 'هذا التطبيق ليس تابعًا للحساب المسجّل به.',
        SiteBuildRefusal.unknown => 'البناء ما اشتغلش.',
      };
}

/// `/apps/{user}/{app}/site` on the platform API.
final class SiteApi {
  const SiteApi(this._client);

  final HttpApiClient _client;

  String _base(String userId, String appId) =>
      'apps/${Uri.encodeComponent(userId)}/${Uri.encodeComponent(appId)}/site';

  /// `POST /site/builds`: 202 with the created build, or an [ApiException]
  /// whose code is one of the four refusals.
  Future<SiteBuild> startBuild(String userId, String appId) async {
    final body = await _client.postJson('${_base(userId, appId)}/builds');
    return SiteBuild.fromJson(body.cast<String, dynamic>());
  }

  Future<SiteState> site(String userId, String appId) async {
    final body = await _client.getJson(_base(userId, appId));
    return SiteState.fromJson(body.cast<String, dynamic>());
  }

  Future<SiteBuild> build(String userId, String appId, String buildId) async {
    final body = await _client.getJson(
      '${_base(userId, appId)}/builds/${Uri.encodeComponent(buildId)}',
    );
    return SiteBuild.fromJson(body.cast<String, dynamic>());
  }
}
