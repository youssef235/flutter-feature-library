import 'dart:async';

// Test-only in-memory AppsApi. Lives outside lib/ so no fake ships in the app.
import 'package:app_core/app_core.dart' show ApiException;
import 'package:banna_app/apps_api.dart';

/// In-memory [AppsApi] for tests and for hosts started without a backend.
class MemoryAppsApi implements AppsApi, AppsApiOne {
  final Map<String, List<ServerApp>> _apps = {};
  final Map<String, List<AppBuild>> _builds = {};
  int _n = 0;

  /// Statuses the next [build] polls return, per build id, in order.
  final Map<String, List<BuildStatus>> script = {};

  /// Makes the named call fail once with this error.
  final Map<String, ApiException> failNext = {};

  /// Makes the named call fail every time, for a screen that asks again when
  /// it opens: a one-shot failure would be spent before the page reads.
  final Map<String, ApiException> failAlways = {};

  /// How many times [list] reached the server, so a retry can be proven to be
  /// a new request rather than a redraw of the old answer.
  int listCalls = 0;

  /// What the templates endpoint answers per template. A template that is
  /// absent answers empty, the way a server with no preset list for it does,
  /// and the screen keeps its own rule.
  final Map<String, List<String>> acceptedByTemplate = {};

  /// Templates whose components answer was asked for, in order.
  final List<String> acceptedAsked = [];

  /// Holds the next [list] call open until completed, so a retry can be
  /// pressed while a request is still in flight.
  Completer<void>? hold;

  void _maybeFail(String op) {
    final e = failNext.remove(op) ?? failAlways[op];
    if (e != null) throw e;
  }

  @override
  Future<List<String>> acceptedComponents(String templateId) async {
    acceptedAsked.add(templateId);
    _maybeFail('acceptedComponents');
    return acceptedByTemplate[templateId] ?? const [];
  }

  @override
  Future<List<ServerApp>> list(String userId) async {
    listCalls++;
    final gate = hold;
    if (gate != null) await gate.future;
    _maybeFail('list');
    return List.of(_apps[userId] ?? const []);
  }

  /// The provisioning states the next created app goes through, one per read.
  /// Empty means the server seeds synchronously, the way it used to.
  List<AppProvisioning> nextCreateProvisions = const [];

  /// The reason a [AppProvisioning.failed] state carries.
  String? provisioningReason = 'seeding failed';

  /// Per-app states still to report, oldest first.
  final Map<String, List<AppProvisioning>> _provisions = {};

  /// Creates the app and then loses the answer, the way a slow network does:
  /// the app exists on the server but the caller never hears back.
  bool loseCreateAnswer = false;

  /// How many create requests reached the server, so a retry can be proven to
  /// be a retry and not a second app.
  int createCalls = 0;

  /// How many single-app reads reached the server.
  int fetchOneCalls = 0;

  @override
  Future<ServerApp> fetchOne(String userId, String appId) async {
    fetchOneCalls++;
    _maybeFail('fetchOne');
    final app = (_apps[userId] ?? const []).where((a) => a.id == appId);
    if (app.isEmpty) throw const ApiException('not found', statusCode: 404);
    return _advance(app.first);
  }

  /// One step along the app's scripted states: the state it is in now, and the
  /// script moves on so the next read answers the next state.
  ServerApp _advance(ServerApp app) {
    final q = _provisions[app.id];
    if (q == null || q.isEmpty) return app;
    final now = q.first;
    if (q.length > 1) q.removeAt(0);
    final next = app.withProvisioning(
      now,
      reason: now == AppProvisioning.failed ? provisioningReason : null,
    );
    for (final l in _apps.values) {
      final j = l.indexWhere((a) => a.id == app.id);
      if (j >= 0) l[j] = next;
    }
    return next;
  }

  @override
  Future<ServerApp> create(
    String userId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async {
    createCalls++;
    _maybeFail('create');
    final id = 'srv-${(++_n).toString().padLeft(8, '0')}';
    final script = nextCreateProvisions;
    final app = ServerApp(
      // Same shape as the server's ids: the preview route accepts an app id
      // only from 8 characters up.
      id: id,
      name: name,
      template: (settings['template'] as String?) ?? 'blank',
      features: List<String>.from(settings['features'] as List? ?? const []),
      settings: settings,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      provisioning: script.isEmpty ? AppProvisioning.ready : script.first,
    );
    if (script.isNotEmpty) _provisions[id] = List.of(script);
    (_apps[userId] ??= []).add(app);
    if (loseCreateAnswer) {
      loseCreateAnswer = false;
      throw const ApiException('تعذّر الاتصال بالسيرفر');
    }
    return app;
  }

  /// Features this fake server refuses: they are missing from what [update]
  /// keeps, the way a real server drops a component its template does not
  /// allow.
  final Set<String> dropFeatures = {};

  /// How many times [update] reached the server, so a single press can be
  /// proven to be a single save.
  int updateCalls = 0;

  @override
  Future<ServerApp> update(
    String userId,
    String appId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async {
    updateCalls++;
    _maybeFail('update');
    final list = _apps[userId] ?? [];
    final i = list.indexWhere((a) => a.id == appId);
    if (i < 0) throw const ApiException('not found', statusCode: 404);
    list[i] = ServerApp(
      id: appId,
      name: name,
      template: (settings['template'] as String?) ?? list[i].template,
      features: [
        for (final f in List<String>.from(
          settings['features'] as List? ?? const [],
        ))
          if (!dropFeatures.contains(f)) f,
      ],
      settings: settings,
      createdAt: list[i].createdAt,
    );
    return list[i];
  }

  /// What the last [sendNotification] got, so tests can see what was sent.
  Map<String, dynamic>? lastNotification;
  int notificationCount = 0;

  @override
  Future<int> sendNotification(
    String appId, {
    required String title,
    required String body,
    String? customerId,
    String family = 'store-admin',
  }) async {
    _maybeFail('notify');
    lastNotification = {
      'appId': appId,
      'title': title,
      'body': body,
      if (customerId != null && customerId.isNotEmpty) 'userId': customerId,
    };
    return customerId != null && customerId.isNotEmpty ? 1 : notificationCount;
  }

  /// The list the fake returns for the sent-notifications panel.
  List<SentNotification> sentItems = const [];
  String? lastSentQuery;
  int? lastSentPage;
  int? lastSentSize;

  @override
  Future<SentNotificationsPage> sentNotifications(
    String appId, {
    int page = 0,
    int size = 20,
    String family = 'store-admin',
  }) async {
    _maybeFail('sent');
    lastSentQuery = appId;
    lastSentPage = page;
    lastSentSize = size;
    final start = page * size;
    final items = start >= sentItems.length
        ? const <SentNotification>[]
        : sentItems.skip(start).take(size).toList();
    return SentNotificationsPage(
      items: items,
      total: sentItems.length,
      page: page,
      size: size,
    );
  }

  @override
  Future<void> delete(String userId, String appId) async {
    _maybeFail('delete');
    (_apps[userId] ?? []).removeWhere((a) => a.id == appId);
  }

  /// The abi of the last build request, so tests can see what was sent.
  ApkAbi? lastAbi;

  /// The platform of the last build request.
  BuildTarget? lastTarget;

  /// When false the server behaves like an older one: it ignores the platform
  /// field and always reports an Android build.
  bool echoesTarget = true;

  @override
  Future<AppBuild> startBuild(
    String userId,
    String appId, {
    ApkAbi abi = ApkAbi.arm,
    BuildTarget target = BuildTarget.android,
    BuildArtifact artifact = BuildArtifact.apk,
  }) async {
    _maybeFail('startBuild');
    lastAbi = abi;
    lastTarget = target;
    artifacts.add(artifact);
    final b = AppBuild(
      buildId: 'b-${++_n}',
      appId: appId,
      status: BuildStatus.queued,
      target: echoesTarget ? target : BuildTarget.android,
      createdAt: buildCreatedAt ?? DateTime.now(),
    );
    (_builds[appId] ??= []).insert(0, b);
    return b;
  }

  /// How many upcoming [build] reads fail, so a poller that cannot reach the
  /// server can be exercised for more than one tick.
  int failBuildPolls = 0;

  /// Holds the next [buildLog] call open until completed, so a slow log can be
  /// proven not to hold the status back.
  Completer<void>? holdLog;

  @override
  Future<AppBuild> build(String userId, String appId, String buildId) async {
    _maybeFail('build');
    if (failBuildPolls > 0) {
      failBuildPolls--;
      throw const ApiException('تعذّر قراءة حالة البناء');
    }
    final steps = script[buildId];
    final current = (_builds[appId] ?? []).firstWhere(
      (b) => b.buildId == buildId,
    );
    if (steps == null || steps.isEmpty) return current;
    final status = steps.removeAt(0);
    final next = AppBuild(
      buildId: buildId,
      appId: appId,
      status: status,
      target: current.target,
      createdAt: current.createdAt,
      progress: status.terminal ? null : runningProgress,
    );
    final list = _builds[appId]!;
    list[list.indexWhere((b) => b.buildId == buildId)] = next;
    return next;
  }

  /// The file name [downloadLink] hands out; ends in .aab for a bundle build.
  /// Null keeps the default `app-<id>.apk` name.
  String? downloadFileName;

  /// The artifact each started build asked for, in order.
  final List<BuildArtifact> artifacts = [];

  /// What the Paymob endpoints answer, and the payloads they received.
  PaymobSettings paymob = const PaymobSettings(
    configured: false,
    fields: {
      'secretKey': PaymobField(configured: false),
      'publicKey': PaymobField(configured: false),
      'integrationId': PaymobField(configured: false),
      'hmacSecret': PaymobField(configured: false),
    },
    server: PaymobServer(provider: 'paymob', mode: 'sandbox', configured: true),
  );
  final List<Map<String, String?>> paymobSaves = [];

  static String? _last4(String? v) => v == null || v.isEmpty
      ? null
      : v.substring(v.length < 4 ? 0 : v.length - 4);

  @override
  Future<PaymobSettings> paymobSettings(String userId) async {
    _maybeFail('paymobSettings');
    return paymob;
  }

  @override
  Future<PaymobSettings> savePaymobSettings(
    String userId, {
    String? secretKey,
    String? publicKey,
    String? integrationId,
    String? hmacSecret,
    String? mode,
  }) async {
    _maybeFail('savePaymobSettings');
    paymobSaves.add({
      'secretKey': secretKey,
      'publicKey': publicKey,
      'integrationId': integrationId,
      'hmacSecret': hmacSecret,
      'mode': mode,
    });
    final fields = <String, PaymobField>{
      'secretKey': PaymobField(
        configured:
            _last4(secretKey) != null ||
            paymob.fields['secretKey']?.configured == true,
        last4: _last4(secretKey) ?? paymob.fields['secretKey']?.last4,
      ),
      'publicKey': PaymobField(
        configured:
            _last4(publicKey) != null ||
            paymob.fields['publicKey']?.configured == true,
        last4: _last4(publicKey) ?? paymob.fields['publicKey']?.last4,
      ),
      'integrationId': PaymobField(
        configured:
            integrationId != null ||
            paymob.fields['integrationId']?.configured == true,
        last4: integrationId ?? paymob.fields['integrationId']?.last4,
      ),
      'hmacSecret': PaymobField(
        configured:
            _last4(hmacSecret) != null ||
            paymob.fields['hmacSecret']?.configured == true,
        last4: _last4(hmacSecret) ?? paymob.fields['hmacSecret']?.last4,
      ),
    };
    paymob = PaymobSettings(
      configured: fields.values.every((f) => f.configured),
      mode: mode ?? paymob.mode,
      secretKeyLast4: fields['secretKey']?.last4,
      publicKeyLast4: fields['publicKey']?.last4,
      integrationId: fields['integrationId']?.last4,
      hmacSecretLast4: fields['hmacSecret']?.last4,
      server: paymob.server,
      fields: fields,
    );
    return paymob;
  }

  /// The URL [uploadImage] answers, and the uploads it received.
  String uploadedUrl = 'https://cdn.example/icon.png';
  final List<String> uploads = [];

  @override
  Future<String> uploadImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    _maybeFail('uploadImage');
    uploads.add('$filename:${bytes.length}');
    return uploadedUrl;
  }

  /// What [signing] answers. Defaults to no key configured.
  SigningInfo signingInfo = const SigningInfo.notConfigured();

  /// What the next [exportKeystore] hands over.
  List<int> keystoreBytes = const [1, 2, 3];
  String keystoreAlias = 'banna';
  String keystoreStorePassword = 'store-pass';
  String keystoreKeyPassword = 'key-pass';
  int keystoreExports = 0;

  @override
  Future<KeystoreFile> exportKeystore(String userId, String appId) async {
    keystoreExports++;
    _maybeFail('exportKeystore');
    return KeystoreFile(
      bytes: keystoreBytes,
      keyAlias: keystoreAlias,
      expiresAt: null,
      storePassword: keystoreStorePassword,
      keyPassword: keystoreKeyPassword,
    );
  }

  @override
  Future<SigningInfo> signing(String userId, String appId) async {
    _maybeFail('signing');
    return signingInfo;
  }

  /// Build ids this fake was asked to cancel, in order.
  final List<String> cancelled = [];

  @override
  Future<AppBuild> cancelBuild(
    String userId,
    String appId,
    String buildId,
  ) async {
    _maybeFail('cancelBuild');
    cancelled.add(buildId);
    final list = _builds[appId] ?? [];
    final i = list.indexWhere((b) => b.buildId == buildId);
    if (i < 0) throw const ApiException('BUILD_NOT_FOUND');
    final current = list[i];
    // A finished build keeps its real state; a running one becomes canceled.
    final next = current.status.terminal
        ? current
        : AppBuild(
            buildId: current.buildId,
            appId: current.appId,
            status: BuildStatus.canceled,
            failureCode: current.failureCode,
            failureMessage: current.failureMessage,
            progress: current.progress,
            stages: current.stages,
            target: current.target,
          );
    list[i] = next;
    return next;
  }

  /// What the fake server returns for the build log; null means "no log yet".
  String? buildLogText;

  /// The progress a running build reports, so a screen that shows the step
  /// and the wait can be rendered without a real backend.
  BuildProgress? runningProgress;

  /// The time the fake server accepted the build; defaults to now.
  DateTime? buildCreatedAt;

  @override
  Future<String?> buildLog(
    String userId,
    String appId,
    String buildId,
  ) async {
    final gate = holdLog;
    if (gate != null) await gate.future;
    return buildLogText;
  }

  void setBuildHistory(String appId, List<AppBuild> builds) {
    _builds[appId] = List.of(builds);
  }

  @override
  Future<List<AppBuild>> builds(String userId, String appId) async {
    _maybeFail('builds');
    return List.of(_builds[appId] ?? const []);
  }

  /// What the fake server says about a browser preview. Tests set it per app;
  /// the default is "not available", which is what a server without the folder
  /// answers.
  AppPreview previewFor = const AppPreview(available: false, url: '');

  @override
  Future<AppPreview> preview(String userId, String appId) async {
    _maybeFail('preview');
    return previewFor;
  }

  @override
  Future<ApkLink> downloadLink(
    String userId,
    String appId,
    String buildId, {
    String? artifact,
  }) async {
    _maybeFail('download');
    linksIssued++;
    lastDownloadArtifact = artifact;
    downloadRequests.add((buildId, artifact));
    return ApkLink(
      url: 'https://signed.example/$buildId?n=$linksIssued',
      fileName:
          downloadFileName ??
          (artifact == 'aab' ? 'app-$appId.aab' : 'app-$appId.apk'),
    );
  }

  /// The artifact the last download asked for, so a test can tell an AAB
  /// download from the build's own file.
  String? lastDownloadArtifact;
  final downloadRequests = <(String, String?)>[];

  @override
  Future<ApkLink> downloadSourceLink(
    String userId,
    String appId,
    String buildId,
  ) async {
    _maybeFail('downloadSource');
    sourceLinksIssued++;
    downloadRequests.add((buildId, 'source'));
    return ApkLink(
      url: 'https://signed.example/src/$buildId?n=$sourceLinksIssued',
      fileName: 'source-$appId.zip',
    );
  }

  /// How many signed links were requested (each click asks for a fresh one).
  int linksIssued = 0;
  int sourceLinksIssued = 0;
}
