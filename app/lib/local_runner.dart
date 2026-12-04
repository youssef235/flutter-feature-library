import 'local_runner_stub.dart'
    if (dart.library.js_interop) 'local_runner_web.dart'
    as impl;

/// Where the local build runner listens on the user's own computer.
const localRunnerBase = 'http://127.0.0.1:8787';

/// Progress of one build on the user's computer, as the runner reports it.
class LocalJob {
  const LocalJob({
    required this.state,
    required this.step,
    this.error,
    this.lastLine,
    this.bytes,
  });

  /// queued, exporting, building, done or failed.
  final String state;
  final String step;
  final String? error;
  final String? lastLine;
  final int? bytes;

  bool get done => state == 'done';
  bool get failed => state == 'failed';
  bool get terminal => done || failed;

  factory LocalJob.fromJson(Map<String, dynamic> j) {
    final log = (j['log'] as List? ?? const []).cast<String>();
    return LocalJob(
      state: j['state'] as String? ?? 'queued',
      step: j['step'] as String? ?? '',
      error: j['error'] as String?,
      lastLine: log.isEmpty ? null : log.last,
      bytes: (j['bytes'] as num?)?.toInt(),
    );
  }
}

class LocalRunnerException implements Exception {
  const LocalRunnerException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The site's side of the local runner (tools/local_runner/runner.py).
/// Tests replace it with a fake.
abstract class LocalRunnerClient {
  /// True when the runner answers on this computer.
  Future<bool> available();

  /// Starts a build; returns the job id.
  Future<String> start({
    required String appId,
    required String appName,
    required Map<String, dynamic> blueprint,
  });

  Future<LocalJob> job(String id);

  /// Hands the finished APK to the browser's download.
  Future<void> download(String id, String appId);
}

class HttpLocalRunnerClient implements LocalRunnerClient {
  const HttpLocalRunnerClient([this.base = localRunnerBase]);
  final String base;

  @override
  Future<bool> available() async {
    try {
      final j = await impl.getJson('$base/health');
      return j['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<String> start({
    required String appId,
    required String appName,
    required Map<String, dynamic> blueprint,
  }) async {
    final j = await impl.postJson('$base/build', {
      'appId': appId,
      'appName': appName,
      'blueprint': blueprint,
    });
    if (j['error'] == 'busy') {
      throw const LocalRunnerException('في بناء شغال على جهازك دلوقتي.');
    }
    final id = j['jobId'] as String?;
    if (id == null) {
      throw const LocalRunnerException('البرنامج المحلي رفض الطلب.');
    }
    return id;
  }

  @override
  Future<LocalJob> job(String id) async =>
      LocalJob.fromJson(await impl.getJson('$base/jobs/$id'));

  @override
  Future<void> download(String id, String appId) =>
      impl.openDownload('$base/apk/$id', 'banna-$appId.apk');
}

/// The blueprint the runner needs, from the app's own data. Keys the app does
/// not store are left out so the export keeps its own defaults.
Map<String, dynamic> localBlueprint({
  required String template,
  required List<String> features,
  required Map<String, dynamic> settings,
}) {
  final bp = <String, dynamic>{'template': template, 'features': features};
  for (final k in const [
    'themeMode',
    'primaryColor',
    'secondaryColor',
    'cardColor',
    'backgroundColor',
  ]) {
    final v = settings[k];
    if (v is String && v.isNotEmpty) bp[k] = v;
  }
  return bp;
}
