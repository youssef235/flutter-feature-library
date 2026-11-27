import 'package:app_core/app_core.dart';

/// Build states the backend reports. Anything not terminal means the build
/// is still going.
enum BuildStatus {
  queued,
  dispatched,
  inProgress,
  success,
  failure,
  timedOut;

  static BuildStatus parse(String? raw) => switch (raw) {
    'QUEUED' => queued,
    'DISPATCHED' => dispatched,
    'IN_PROGRESS' => inProgress,
    'SUCCESS' => success,
    'FAILURE' => failure,
    'TIMED_OUT' => timedOut,
    // An unknown value is treated as still running, never as success.
    _ => inProgress,
  };

  bool get terminal => this == success || this == failure || this == timedOut;

  String get label => switch (this) {
    queued => 'في الانتظار',
    dispatched => 'تم إرسال الطلب لخدمة البناء',
    inProgress => 'جاري بناء التطبيق',
    success => 'اكتمل البناء',
    failure => 'فشل البناء',
    timedOut => 'انتهت مهلة البناء',
  };
}

/// One build of an app, as the backend reports it.
class AppBuild {
  const AppBuild({
    required this.buildId,
    required this.appId,
    required this.status,
    this.runUrl,
    this.failureCode,
    this.failureMessage,
  });

  final String buildId;
  final String appId;
  final BuildStatus status;
  final String? runUrl;
  final String? failureCode;
  final String? failureMessage;

  factory AppBuild.fromJson(Map<String, dynamic> j) => AppBuild(
    buildId: j['buildId'] as String,
    appId: (j['appId'] as String?) ?? '',
    status: BuildStatus.parse(j['status'] as String?),
    runUrl: j['runUrl'] as String?,
    failureCode: j['failureCode'] as String?,
    failureMessage: j['failureMessage'] as String?,
  );
}

/// An app as the server stores it.
class ServerApp {
  const ServerApp({
    required this.id,
    required this.name,
    required this.template,
    required this.features,
    required this.settings,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String template;
  final List<String> features;
  final Map<String, dynamic> settings;
  final int createdAt;

  factory ServerApp.fromJson(Map<String, dynamic> j) {
    final settings = j['settings'];
    final created = DateTime.tryParse('${j['createdAt']}');
    return ServerApp(
      id: j['id'] as String,
      name: j['name'] as String,
      template: (j['template'] as String?) ?? 'blank',
      features: [
        for (final f in (j['features'] as List<dynamic>? ?? const [])) '$f',
      ],
      settings: settings is Map<String, dynamic>
          ? settings
          : const <String, dynamic>{},
      createdAt:
          created?.millisecondsSinceEpoch ??
          DateTime.now().millisecondsSinceEpoch,
    );
  }
}

/// The platform's apps and builds API (`/apps/{userId}/...`).
abstract interface class AppsApi {
  Future<List<ServerApp>> list(String userId);

  Future<ServerApp> create(
    String userId, {
    required String name,
    required Map<String, dynamic> settings,
  });

  Future<ServerApp> update(
    String userId,
    String appId, {
    required String name,
    required Map<String, dynamic> settings,
  });

  Future<void> delete(String userId, String appId);

  Future<AppBuild> startBuild(String userId, String appId);

  Future<AppBuild> build(String userId, String appId, String buildId);

  /// Newest first.
  Future<List<AppBuild>> builds(String userId, String appId);

  /// A time-limited signed URL for the APK of a successful build. Ask for it
  /// at click time and never keep it: it expires.
  Future<ApkLink> downloadLink(String userId, String appId, String buildId);
}

/// [AppsApi] against the platform backend, using the host's shared client
/// (which carries the signed-in user's bearer token).
class HttpAppsApi implements AppsApi {
  HttpAppsApi(this._client);

  final HttpApiClient _client;

  static String _app(String uid, String id) =>
      'apps/${Uri.encodeComponent(uid)}/${Uri.encodeComponent(id)}';

  @override
  Future<List<ServerApp>> list(String userId) async {
    final body = await _client.getJsonAny(
      'apps/${Uri.encodeComponent(userId)}',
    );
    if (body is! List) throw const ApiException('رد غير متوقع من السيرفر');
    return [
      for (final e in body) ServerApp.fromJson(e as Map<String, dynamic>),
    ];
  }

  @override
  Future<ServerApp> create(
    String userId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async => ServerApp.fromJson(
    await _client.postJson(
      'apps/${Uri.encodeComponent(userId)}',
      body: {'name': name, 'settings': settings},
    ),
  );

  @override
  Future<ServerApp> update(
    String userId,
    String appId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async => ServerApp.fromJson(
    await _client.putJson(
      _app(userId, appId),
      body: {'name': name, 'settings': settings},
    ),
  );

  @override
  Future<void> delete(String userId, String appId) async {
    await _client.deleteJson(_app(userId, appId));
  }

  @override
  Future<AppBuild> startBuild(String userId, String appId) async =>
      AppBuild.fromJson(await _client.postJson('${_app(userId, appId)}/build'));

  @override
  Future<AppBuild> build(String userId, String appId, String buildId) async =>
      AppBuild.fromJson(
        await _client.getJson(
          '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}',
        ),
      );

  @override
  Future<List<AppBuild>> builds(String userId, String appId) async {
    final body = await _client.getJsonAny('${_app(userId, appId)}/builds');
    if (body is! List) throw const ApiException('رد غير متوقع من السيرفر');
    return [for (final e in body) AppBuild.fromJson(e as Map<String, dynamic>)];
  }

  @override
  Future<ApkLink> downloadLink(
    String userId,
    String appId,
    String buildId,
  ) async {
    final body = await _client.getJson(
      '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}/download-link',
    );
    final url = body['url'];
    if (url is! String || !url.startsWith('https://')) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return ApkLink(
      url: url,
      fileName: (body['fileName'] as String?) ?? 'app.apk',
    );
  }
}

/// Where the browser fetches the APK from, and the name it is saved under.
class ApkLink {
  const ApkLink({required this.url, required this.fileName});

  final String url;
  final String fileName;
}
