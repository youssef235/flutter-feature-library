import 'dart:convert';

import 'package:app_core/app_core.dart';

/// Build states the backend reports. Anything not terminal means the build
/// is still going.
enum BuildStatus {
  queued,
  dispatched,
  inProgress,
  success,
  failure,
  timedOut,
  canceled;

  static BuildStatus parse(String? raw) => switch (raw) {
    'QUEUED' => queued,
    'DISPATCHED' => dispatched,
    'IN_PROGRESS' => inProgress,
    'SUCCESS' => success,
    'FAILURE' => failure,
    'TIMED_OUT' => timedOut,
    'CANCELED' => canceled,
    // An unknown value is treated as still running, never as success.
    _ => inProgress,
  };

  bool get terminal =>
      this == success ||
      this == failure ||
      this == timedOut ||
      this == canceled;

  String get label => switch (this) {
    queued => 'في الانتظار',
    dispatched => 'تم إرسال الطلب لخدمة البناء',
    inProgress => 'جاري بناء التطبيق',
    success => 'اكتمل البناء',
    failure => 'فشل البناء',
    timedOut => 'انتهت مهلة البناء',
    canceled => 'ملغي',
  };
}

/// Live progress of a running build. The step data comes from the build
/// job itself; [percent] is the backend's own estimate and is shown as one.
class BuildProgress {
  const BuildProgress({
    required this.stepName,
    required this.stepIndex,
    required this.stepTotal,
    required this.stepsCompleted,
    required this.elapsedSeconds,
    required this.percent,
    required this.estimate,
    this.phase,
  });

  final String? phase;
  final String stepName;
  final int stepIndex;
  final int stepTotal;
  final int stepsCompleted;
  final int elapsedSeconds;
  final int percent;
  final bool estimate;

  static int _int(Object? v) => v is num ? v.toInt() : 0;

  /// Null when the backend sent no usable progress.
  static BuildProgress? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final total = _int(raw['stepTotal']);
    if (total <= 0) return null;
    return BuildProgress(
      phase: raw['phase'] as String?,
      stepName: (raw['stepName'] as String?) ?? '',
      stepIndex: _int(raw['stepIndex']),
      stepTotal: total,
      stepsCompleted: _int(raw['stepsCompleted']).clamp(0, total),
      elapsedSeconds: _int(raw['elapsedSeconds']),
      percent: _int(raw['percent']).clamp(0, 100),
      estimate: raw['estimate'] != false,
    );
  }

  /// Arabic label for a known build step. An unknown step keeps the name the
  /// build job reported, so nothing is invented.
  String get stepLabel {
    final n = stepName.toLowerCase();
    const known = <(String, String)>[
      ('set up job', 'تجهيز بيئة البناء'),
      ('checkout', 'تنزيل الكود'),
      ('flutter', 'تجهيز Flutter'),
      ('java', 'تجهيز Java'),
      ('customize', 'تخصيص التطبيق'),
      ('build apk', 'بناء ملف الـ APK'),
      ('publish', 'تجهيز ملف التحميل'),
      ('complete job', 'إنهاء البناء'),
      ('post ', 'تنظيف'),
    ];
    for (final (key, label) in known) {
      if (n.contains(key)) return label;
    }
    return stepName.isEmpty ? 'جاري التنفيذ' : stepName;
  }
}

/// One stage of a build, as the build job reports it: the same keys on every
/// build of a platform, so the stepper never invents a step.
class BuildStage {
  const BuildStage({
    required this.key,
    required this.label,
    required this.status,
    this.medianMs,
  });

  final String key;
  final String label;
  final StageStatus status;

  /// The median time this stage took across the server's finished builds, in
  /// milliseconds. Null while the server is still collecting samples for it,
  /// and then the screen makes no time claim for that stage.
  final Duration? medianMs;

  /// Arabic name of a known stage key; an unknown key keeps the label the
  /// server sent, so nothing is invented.
  String get title => switch (key) {
    'prepare' => 'تجهيز المشروع',
    'branding' => 'الثيم والاسم والأيقونة',
    'signing' => 'التوقيع',
    'apk' => 'بناء APK',
    'aab' => 'بناء AAB',
    'ios' => 'بناء iOS',
    _ => label.isEmpty ? key : label,
  };

  static BuildStage? fromJson(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final key = (raw['key'] as String?)?.trim() ?? '';
    if (key.isEmpty) return null;
    final ms = raw['medianMs'];
    return BuildStage(
      key: key,
      label: (raw['label'] as String?) ?? '',
      status: StageStatus.parse(raw['status'] as String?),
      medianMs: ms is num ? Duration(milliseconds: ms.round()) : null,
    );
  }

  /// The stages of one build, in the order the server sent them.
  static List<BuildStage> listFromJson(Object? raw) => raw is List
      ? [for (final e in raw) ?fromJson(e)]
      : const [];
}

/// How one stage of a build is doing.
enum StageStatus {
  pending,
  running,
  done,
  failed,
  canceled;

  static StageStatus parse(String? raw) => switch (raw) {
    'RUNNING' => running,
    'DONE' => done,
    'FAILED' => failed,
    'CANCELED' => canceled,
    _ => pending,
  };

  String get label => switch (this) {
    pending => 'منتظر',
    running => 'شغال',
    done => 'تم',
    failed => 'فشل',
    canceled => 'ملغي',
  };

  bool get finished => this == done || this == failed || this == canceled;
}

/// One build of an app, as the backend reports it.
/// Whether the app has a browser preview, and its address.
class AppPreview {
  const AppPreview({required this.available, required this.url});

  final bool available;
  final String url;
}

class AppBuild {
  const AppBuild({
    required this.buildId,
    required this.appId,
    required this.status,
    this.runUrl,
    this.failureCode,
    this.failureMessage,
    this.failureReason,
    this.progress,
    this.executor,
    this.stages = const [],
    this.target = BuildTarget.android,
    this.createdAt,
    this.notice,
  });

  final String buildId;
  final String appId;
  final BuildStatus status;
  final String? runUrl;
  final String? failureCode;
  final String? failureMessage;

  /// The server's resolved reason for the failure, when it sent one. It is
  /// finer than failureCode: the row stores "BUILD_FAILED" for everything the
  /// workflow reported, and this says which of those it actually was
  /// (NOTIFICATIONS_NOT_REGISTERED, DEPENDENCY_DOWNLOAD_FAILED, ...).
  final String? failureReason;
  final BuildProgress? progress;

  /// Who is running the build, as the server names it: the hosted builder or
  /// the owner's own machine. Null when the server did not say, and then the
  /// screen shows no executor at all rather than a guess.
  final String? executor;

  /// The build's stages, in order. Empty when the server does not report
  /// them (a finished build read from the history list, or an older server):
  /// the screen then shows the overall state only.
  final List<BuildStage> stages;

  /// What the build produces: an Android APK or an unsigned iOS app.
  /// Older servers do not report it, so it defaults to Android.
  final BuildTarget target;

  /// When the server accepted the build. The screen counts the running time
  /// from it, so the wait it shows is real even when the server sends no
  /// progress for the build.
  final DateTime? createdAt;

  /// Something the owner must know about a build that otherwise succeeded,
  /// as a code the screen words itself (NOTIFICATIONS_OFF). Null when there is
  /// nothing to say. The server works it out on every read, so it disappears
  /// by itself once the app carries its Firebase config.
  final String? notice;

  factory AppBuild.fromJson(Map<String, dynamic> j) => AppBuild(
    buildId: j['buildId'] as String,
    appId: (j['appId'] as String?) ?? '',
    status: BuildStatus.parse(j['status'] as String?),
    runUrl: j['runUrl'] as String?,
    failureCode: j['failureCode'] as String?,
    failureMessage: j['failureMessage'] as String?,
    failureReason: (j['failureReason'] as String?)?.trim().isEmpty ?? true
        ? null
        : j['failureReason'] as String,
    progress: BuildProgress.fromJson(j['progress']),
    executor: (j['executor'] ?? j['runner'] ?? j['machine']) as String?,
    stages: BuildStage.listFromJson(j['stages']),
    target: BuildTarget.parse(j['platform'] as String?),
    createdAt: DateTime.tryParse('${j['createdAt']}'),
    notice: (j['notice'] as String?)?.trim().isEmpty ?? true
        ? null
        : j['notice'] as String,
  );
}

/// Who is running the build, in a plain word.
///
/// Null when the server did not say: no executor row at all beats a guess. An
/// unknown value is shown as the server wrote it, never translated into a
/// claim about which machine is working.
String? buildExecutorLabel(AppBuild build) {
  final raw = (build.executor ?? '').trim();
  if (raw.isEmpty) return null;
  final l = raw.toLowerCase();
  if (l.contains('codemagic')) return 'Codemagic';
  if (l.contains('laptop') || l.contains('local') || l == 'mac' || l == 'macos') {
    return 'لابتوبك';
  }
  return raw;
}

/// Why a build stopped, in the owner's words. Never empty: a build that failed
/// always says something, because a silent stop is the thing he complained
/// about. The server's own message wins; a known code gets a sentence; an
/// unknown code is named rather than hidden.
String buildFailureText(AppBuild build) {
  final msg = (build.failureMessage ?? '').trim();
  // The resolved reason first: the stored code is "BUILD_FAILED" for every
  // failure the workflow reported, so keying on it alone answered an iOS
  // refusal with a sentence about Gradle.
  final code = ((build.failureReason ?? '').trim().isNotEmpty
          ? build.failureReason!
          : build.failureCode ?? '')
      .trim()
      .toUpperCase();
  // A reason written for the owner, in his own language, is the answer.
  if (msg.isNotEmpty && containsArabic(msg) && !looksLikeUpstreamPayload(msg)) {
    return msg;
  }
  // GitHub refusing the request to start the build is a platform setting, not
  // something the owner did to his app. It used to arrive as one long English
  // line ("Could not start the build: HTTP 422: {...}") and that was the whole
  // reason on screen. The status is the part that means something; the rest is
  // GitHub's payload and belongs behind «التفاصيل».
  final status = dispatchHttpStatus(msg);
  if (status != null || code == 'DISPATCH_FAILED') {
    if (status == 401 || status == 403) {
      return 'GitHub رفض طلب البناء (HTTP $status): مفتاح المنصة غير مقبول. هذا خلل عندنا نصلحه.';
    }
    if (status == 404) {
      return 'GitHub لا يجد مسار البناء (HTTP 404). هذا خلل في إعدادات المنصة نصلحه.';
    }
    return status == null
        ? 'البناء مابدأش: السيرفر ماقدرش يبعت الطلب لـGitHub.'
        : 'GitHub رفض طلب بدء البناء (HTTP $status): إعداد في مسار البناء غير مطابق. هذا خلل في المنصة لا في تطبيقك، ونصلحه.';
  }
  if (code.isNotEmpty) {
    return switch (code) {
      // The compiler that failed is named by the platform that built it: an
      // iOS build never runs Gradle, so saying so would be a wrong reason.
      // The platform refused the build because this app has no Firebase
      // registration yet. The owner cannot fix it and must not read it as his
      // own mistake, so the sentence says whose gap it is.
      'NOTIFICATIONS_NOT_REGISTERED' =>
        'توقف بناء iOS لأن التطبيق لم يُسجَّل عندنا في خدمة الإشعارات بعد، '
            'والبناء يحتاج الملف الذي ينتج عن هذا التسجيل. النقص عندنا لا في '
            'تطبيقك، وبنحاول التسجيل تلقائي مع كل بناء.',
      'GOOGLE_SERVICES_MISSING' =>
        'ملف إعدادات الإشعارات (google-services.json) غير موجود، والبناء يحتاجه.',
      'GOOGLE_SERVICES_MISMATCH' =>
        'ملف إعدادات الإشعارات مسجّل باسم حزمة آخر غير الذي نبنيه، والبناء متوقف.',
      'DEPENDENCY_DOWNLOAD_FAILED' =>
        'البناء ماقدرش ينزّل مكتباته: السيرفر رفض الطلب أو الشبكة وقعت. '
            'هذا ليس خطأ في تطبيقك، وإعادة البناء تحلّه غالبًا.',
      'DART_COMPILE_FAILED' => 'كود التطبيق فيه خطأ منع الترجمة.',
      'ARTIFACT_VERIFY_FAILED' =>
        'الملفات التي نتجت من البناء غير مطابقة لاختياراتك، فأوقفناها قبل أن تصلك.',
      'SHELL_COMMAND_FAILED' => 'خطوة في البناء فشلت قبل ما تكمّل.',
      'SIGNING_FAILED' => 'مفتاح التوقيع غير جاهز، والبناء متوقف عنده.',
      'BUILD_TIMED_OUT' || 'BUILD_TIMEOUT' =>
        'البناء عدّى الوقت المسموح قبل ما يخلص.',
      'BUILD_CANCELED' => 'أُلغي البناء قبل اكتماله.',
      'GRADLE_FAILED' || 'GRADLE_BUILD_FAILED' || 'BUILD_FAILED' =>
        build.target == BuildTarget.ios
          ? 'البناء فشل جوه Xcode. التفاصيل في سجل البناء.'
          : 'البناء فشل جوه Gradle. التفاصيل في سجل البناء.',
      'TIMEOUT' || 'TIMED_OUT' || 'BUILD_TIMEOUT' =>
        'البناء عدّى الوقت المسموح قبل ما يخلص.',
      'NO_SIGNING_KEY' || 'SIGNING_FAILED' =>
        'مفتاح التوقيع غير جاهز، والبناء متوقف عنده.',
      'CODEMAGIC_UNAVAILABLE' => 'Codemagic غير متاح الآن، ولم يبدأ البناء.',
      'GITHUB_UNAVAILABLE' =>
        'لا يمكننا الوصول إلى GitHub الآن، فلم يبدأ أي بناء.',
      'BUILD_NOT_CONFIGURED' => 'بناء التطبيقات غير مضبوط على السيرفر.',
      'BUILD_ALREADY_RUNNING' => 'يوجد بناء جارٍ بالفعل لهذا التطبيق.',
      'CLOUD_BUILD_BUSY' => 'يوجد بناء جارٍ على حسابك. انتظر انتهاءه ثم ابدأ.',
      'CANCELED' => 'أُلغي البناء قبل اكتماله.',
      _ => 'البناء وقف بسبب $code.',
    };
  }
  // English but unrecognised: say that it stopped, and let «التفاصيل» carry
  // the words. Never the upstream text as the sentence itself.
  if (msg.isNotEmpty) {
    return 'البناء وقف قبل ما يخلص. السبب مكتوب في التفاصيل.';
  }
  return 'البناء وقف قبل ما يخلص، والسيرفر مبعتش سبب.';
}

/// Whether a string carries Arabic letters. A failure sentence the platform
/// wrote for the owner is Arabic; anything else came from a machine.
bool containsArabic(String text) => RegExp(r'[\u0600-\u06FF]').hasMatch(text);

/// The HTTP status of a failed GitHub dispatch, when the message carries one:
/// "Could not start the build: HTTP 422: {...}". Null for anything else, so a
/// number inside a Gradle path is never read as a status.
int? dispatchHttpStatus(String message) {
  final m = RegExp(r'HTTP\s+(\d{3})').firstMatch(message);
  if (m == null) return null;
  final status = int.tryParse(m.group(1) ?? '');
  if (status == null || status < 400 || status > 599) return null;
  return status;
}

/// Whether a failure message is an upstream system's own payload rather than
/// something written for the owner: a GitHub or Gradle answer pasted whole,
/// with its documentation URL. Those used to be printed as the reason, twice,
/// in English. They are not the reason he reads; they belong behind «التفاصيل».
bool looksLikeUpstreamPayload(String message) {
  final text = message.toLowerCase();
  if (text.contains('documentation_url')) return true;
  if (text.contains('api.github.com') || text.contains('github.com/')) return true;
  if (text.startsWith('{') || text.startsWith('[')) return true;
  if (text.contains('"message"') || text.contains('"status"')) return true;
  // A payload glued together twice reads as one long line of JSON fragments.
  return text.contains('}{');
}

/// The raw text behind a failure, for the «التفاصيل» toggle. Empty when the
/// server sent none, or when what it sent is already the sentence shown.
String buildFailureDetail(AppBuild build) {
  final msg = (build.failureMessage ?? '').trim();
  if (msg.isEmpty) return '';
  // Anything the sentence above does not already say: GitHub's own words, a
  // Gradle line, a JSON body. Shown only when the owner asks for it.
  if (msg == buildFailureText(build)) return '';
  return msg;
}

/// What the server is doing with an app's content.
///
/// Creating an app used to be one synchronous request: the POST answered once
/// the template's content was seeded, and a slow seeding showed up as a create
/// that seemed to hang. Now the POST answers at once with [provisioning] and
/// the seeding runs behind it, so the screens wait on the app itself instead of
/// on the request.
enum AppProvisioning {
  ready,
  provisioning,
  failed;

  /// Reads the server's word for it. Anything unrecognised, and a server that
  /// does not send the field at all, means an app that is already usable: an
  /// older backend created synchronously and its apps are ready on arrival.
  static AppProvisioning parse(Object? raw) => switch ('$raw'.trim().toUpperCase()) {
    'PROVISIONING' || 'PENDING' || 'SEEDING' || 'CREATING' =>
      AppProvisioning.provisioning,
    'FAILED' || 'FAILURE' || 'ERROR' => AppProvisioning.failed,
    _ => AppProvisioning.ready,
  };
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
    this.provisioning = AppProvisioning.ready,
    this.provisioningReason,
  });

  final String id;
  final String name;
  final String template;
  final List<String> features;
  final Map<String, dynamic> settings;
  final int createdAt;

  /// Whether the server has finished putting the template's content into the
  /// app. [AppProvisioning.ready] for a server that does not report it.
  final AppProvisioning provisioning;

  /// Why the seeding failed, as the server said it, when it did.
  final String? provisioningReason;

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
      provisioning: AppProvisioning.parse(
        j['provisioning'] ?? j['provisioningState'],
      ),
      provisioningReason: _reasonIn(j),
    );
  }

  /// The first non-empty reason the server sent, whichever of its names it
  /// used. The create contract is new: reading a few spellings means a rename
  /// on the server cannot make a failure look like a silent one.
  static String? _reasonIn(Map<String, dynamic> j) {
    for (final k in const [
      'provisioningReason',
      'provisioningMessage',
      'provisioningError',
      'failureReason',
      'failureMessage',
    ]) {
      final v = j[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return null;
  }

  ServerApp withProvisioning(AppProvisioning state, {String? reason}) =>
      ServerApp(
        id: id,
        name: name,
        template: template,
        features: features,
        settings: settings,
        createdAt: createdAt,
        provisioning: state,
        provisioningReason: reason ?? provisioningReason,
      );
}

/// Reading one app by id, which is what the create flow polls while the server
/// seeds its content. It is separate from [AppsApi] so every existing
/// implementation of that interface, and every test fake, keeps compiling: the
/// store falls back to [AppsApi.list] when an api does not implement this.
abstract interface class AppsApiOne {
  Future<ServerApp> fetchOne(String userId, String appId);
}

/// Which native libraries the built APK carries. `wire` is the value the
/// build workflow's `abi` input takes.
enum ApkAbi {
  /// Phones: arm and arm64. The default and the smallest file.
  arm('arm'),

  /// PC emulators: adds x86_64 to the phone libraries.
  emulator('emulator'),

  /// One file for every ABI Flutter can build (arm, arm64, x86_64).
  universal('universal');

  const ApkAbi(this.wire);
  final String wire;
}

/// What a build produces. `wire` is the `platform` value the server takes.
/// The owner's Paymob configuration as the server reports it: masked, so the
/// screen can say what is saved without ever holding the secret.
/// One saved Paymob key as the server reports it: whether it is saved, and the
/// last four characters. The full value never comes back.
class PaymobField {
  const PaymobField({required this.configured, this.last4});

  final bool configured;
  final String? last4;

  factory PaymobField.fromJson(Map<String, dynamic> j) => PaymobField(
    configured: j['configured'] == true,
    last4: j['last4'] as String?,
  );
}

/// What the server says about taking money: which gateway it is wired to and
/// whether that gateway is real. This is the platform's side, not the owner's
/// keys: it stays true while the owner has saved no keys at all.
class PaymobServer {
  const PaymobServer({
    required this.provider,
    required this.mode,
    required this.configured,
  });

  final String provider;

  /// `sandbox` for the test gateway; empty when the provider is not a real one.
  final String mode;
  final bool configured;

  bool get isSandbox => mode == 'sandbox';

  factory PaymobServer.fromJson(Map<String, dynamic> j) => PaymobServer(
    provider: (j['provider'] as String?) ?? '',
    mode: (j['mode'] as String?) ?? '',
    configured: j['configured'] == true,
  );
}

class PaymobSettings {
  const PaymobSettings({
    required this.configured,
    this.mode,
    this.secretKeyLast4,
    this.publicKeyLast4,
    this.integrationId,
    this.hmacSecretLast4,
    this.server,
    this.fields = const <String, PaymobField>{},
  });

  const PaymobSettings.empty() : this(configured: false);

  /// The four keys are all saved. One missing makes it false.
  final bool configured;
  final String? mode;
  final String? secretKeyLast4;
  final String? publicKeyLast4;
  final String? integrationId;
  final String? hmacSecretLast4;

  /// The platform's gateway state, from the server itself. Null when the
  /// server did not answer (signed out, or an older backend).
  final PaymobServer? server;

  /// Each key's own state, by the name the server uses: secretKey, publicKey,
  /// integrationId, hmacSecret.
  final Map<String, PaymobField> fields;

  /// The keys that are not saved yet, in the order the form shows them.
  List<String> get missingKeys => [
    for (final name in const [
      'secretKey',
      'publicKey',
      'integrationId',
      'hmacSecret',
    ])
      if (fields[name]?.configured != true) name,
  ];

  factory PaymobSettings.fromJson(Map<String, dynamic> j) {
    final rawFields = j['fields'];
    final fields = <String, PaymobField>{};
    if (rawFields is Map) {
      rawFields.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          fields['$k'] = PaymobField.fromJson(v);
        } else if (v is Map) {
          fields['$k'] = PaymobField.fromJson(v.cast<String, dynamic>());
        }
      });
    }
    final rawServer = j['server'];
    return PaymobSettings(
      configured: j['configured'] == true,
      mode: j['mode'] as String?,
      secretKeyLast4:
          (j['secretKeyLast4'] as String?) ?? fields['secretKey']?.last4,
      publicKeyLast4:
          (j['publicKeyLast4'] as String?) ?? fields['publicKey']?.last4,
      integrationId:
          (j['integrationId'] as String?) ?? fields['integrationId']?.last4,
      hmacSecretLast4:
          (j['hmacSecretLast4'] as String?) ?? fields['hmacSecret']?.last4,
      server: rawServer is Map
          ? PaymobServer.fromJson(rawServer.cast<String, dynamic>())
          : null,
      fields: fields,
    );
  }
}

/// Which file a build produces. The type is fixed when the build starts.
enum BuildArtifact {
  apk('apk'),
  aab('aab');

  const BuildArtifact(this.wire);

  final String wire;
}

enum BuildTarget {
  /// An installable APK.
  android('android'),

  /// A zip of the iOS app without a signature. It cannot be installed on an
  /// iPhone as is: signing needs an Apple Developer account.
  ios('ios');

  const BuildTarget(this.wire);
  final String wire;

  static BuildTarget parse(String? v) => v == ios.wire ? ios : android;
}

/// The platform's apps and builds API (`/apps/{userId}/...`).
/// One notification the owner already sent from the dashboard, as the
/// store-admin route returns it (newest first).
class SentNotification {
  const SentNotification({
    required this.title,
    required this.body,
    this.createdAt,
  });

  final String title;
  final String body;
  final DateTime? createdAt;

  static SentNotification fromJson(Map<String, dynamic> json) {
    final raw =
        json['createdAt'] ?? json['created_at'] ?? json['sentAt'] ?? json['ts'];
    return SentNotification(
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      createdAt: raw is String ? DateTime.tryParse(raw) : null,
    );
  }
}

/// One page of "الإشعارات المُرسلة" as the store-admin route returns it:
/// newest first, with the server's own total so the panel knows whether there
/// is another page to ask for.
class SentNotificationsPage {
  const SentNotificationsPage({
    required this.items,
    required this.total,
    this.page = 0,
    this.size = 20,
  });

  final List<SentNotification> items;
  final int total;
  final int page;
  final int size;

  bool get hasMore => page * size + items.length < total;
}

abstract interface class AppsApi {
  Future<List<ServerApp>> list(String userId);

  /// The components a save on this template will keep, as the server answers
  /// (its `acceptedFeatures`). Empty when the server has no answer, and then
  /// the screen keeps its own rule instead of offering nothing.
  Future<List<String>> acceptedComponents(String templateId);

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

  /// Sends a notification to the app's customers (`POST
  /// /store-admin/{appId}/notifications`): all of them, or one when
  /// [customerId] is given. Returns how many got it.
  Future<int> sendNotification(
    String appId, {
    required String title,
    required String body,
    String? customerId,
    String family = 'store-admin',
  });

  /// What this app's owner already sent, newest first, one page at a time.
  Future<SentNotificationsPage> sentNotifications(
    String appId, {
    int page = 0,
    int size = 20,
    String family = 'store-admin',
  });

  Future<AppBuild> startBuild(
    String userId,
    String appId, {
    ApkAbi abi = ApkAbi.arm,
    BuildTarget target = BuildTarget.android,
    BuildArtifact artifact = BuildArtifact.apk,
  });

  Future<AppBuild> build(String userId, String appId, String buildId);

  /// Asks the server to cancel a build that has not finished. The answer is
  /// the build's state: a build that already finished comes back with its
  /// real state, not an error.
  Future<AppBuild> cancelBuild(String userId, String appId, String buildId);

  /// Newest first.
  Future<List<AppBuild>> builds(String userId, String appId);

  /// Whether this app can be looked at in a browser, and where. The server
  /// answers from the folder it actually serves, so the dashboard never offers
  /// a preview that answers 404.
  Future<AppPreview> preview(String userId, String appId);

  /// The build job's log as plain text, oldest line first. Null when the
  /// server has no log for it yet, so the screen shows nothing rather than an
  /// invented line.
  Future<String?> buildLog(String userId, String appId, String buildId);

  /// A time-limited signed URL for the APK of a successful build. Ask for it
  /// at click time and never keep it: it expires.
  /// The signed link to one file of a finished build. `artifact` picks which
  /// file: null is the build's own file, `aab` is the Play bundle of the same
  /// build. A finished build carries both, so asking for the AAB is a
  /// download, never a second build.
  Future<ApkLink> downloadLink(
    String userId,
    String appId,
    String buildId, {
    String? artifact,
  });

  /// A time-limited signed URL for the source zip of a build. Same rules as
  /// [downloadLink]. Builds made before the source zip existed have none and
  /// fail with BUILD_NOT_READY.
  Future<ApkLink> downloadSourceLink(
    String userId,
    String appId,
    String buildId,
  );

  /// The app's signing key, as the server reports it: never the key itself,
  /// only the alias and the certificate fingerprint.
  Future<SigningInfo> signing(String userId, String appId);

  /// Hands the app's signing key over. The server answers with a link that
  /// lives five minutes and works a single time, so the bytes are fetched
  /// right away with the owner's own token.
  Future<KeystoreFile> exportKeystore(String userId, String appId);

  /// The owner's Paymob keys, masked: the server never returns a full secret.
  Future<PaymobSettings> paymobSettings(String userId);

  /// Saves the keys the owner typed. A null field keeps whatever is saved.
  Future<PaymobSettings> savePaymobSettings(
    String userId, {
    String? secretKey,
    String? publicKey,
    String? integrationId,
    String? hmacSecret,
    String? mode,
  });

  /// Uploads one image and answers the URL the server stored it at.
  Future<String> uploadImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  });
}

/// [AppsApi] against the platform backend, using the host's shared client
/// (which carries the signed-in user's bearer token).
class HttpAppsApi implements AppsApi, AppsApiOne {
  HttpAppsApi(this._client);

  final HttpApiClient _client;

  /// The shared client, so the store-admin screens reach the same server with
  /// the same session token instead of building a second one.
  HttpApiClient get client => _client;

  static String _app(String uid, String id) =>
      'apps/${Uri.encodeComponent(uid)}/${Uri.encodeComponent(id)}';

  @override
  Future<List<String>> acceptedComponents(String templateId) async {
    final body = await _client.getJsonAny(
      'apps/templates/${Uri.encodeComponent(templateId)}/components',
    );
    if (body is! Map<String, dynamic>) return const [];
    // Only the field that answers the question. A server that predates it
    // still serves `components` — the preset, which is narrower than what a
    // save keeps — and reading that as the answer would hide components the
    // server would have kept. No answer keeps the screen's own rule instead.
    final accepted = body['acceptedFeatures'];
    if (accepted is! List) return const [];
    return [
      for (final id in accepted)
        if (id is String && id.isNotEmpty) id,
    ];
  }

  @override
  Future<ServerApp> fetchOne(String userId, String appId) async {
    final body = await _client.getJsonAny(_app(userId, appId));
    if (body is! Map<String, dynamic>) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return ServerApp.fromJson(body);
  }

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
  Future<int> sendNotification(
    String appId, {
    required String title,
    required String body,
    String? customerId,
    String family = 'store-admin',
  }) async {
    final json = await _client.postJson(
      '/api/v1/$family/${Uri.encodeComponent(appId)}/notifications',
      body: {
        'title': title,
        'body': body,
        if (customerId != null && customerId.isNotEmpty) 'userId': customerId,
      },
    );
    final count = json['count'];
    return count is int ? count : 0;
  }

  @override
  Future<SentNotificationsPage> sentNotifications(
    String appId, {
    int page = 0,
    int size = 20,
    String family = 'store-admin',
  }) async {
    final body = await _client.getJson(
      '/api/v1/$family/${Uri.encodeComponent(appId)}/notifications'
      '?page=$page&size=$size',
    );
    final raw = body['items'];
    final items = <SentNotification>[
      if (raw is List)
        for (final e in raw)
          if (e is Map<String, dynamic>) SentNotification.fromJson(e),
    ];
    final total = body['total'];
    final sizeOut = body['size'];
    return SentNotificationsPage(
      items: items,
      // An older server without a total still gets a usable list: one page.
      total: total is int ? total : items.length,
      page: page,
      size: sizeOut is int ? sizeOut : size,
    );
  }

  @override
  Future<AppBuild> startBuild(
    String userId,
    String appId, {
    ApkAbi abi = ApkAbi.arm,
    BuildTarget target = BuildTarget.android,
    BuildArtifact artifact = BuildArtifact.apk,
  }) async => AppBuild.fromJson(
    await _client.postJson(
      '${_app(userId, appId)}/build',
      body: {
        // No engine field: where a build runs is the server's decision, and a
        // client that names one can only be wrong when the server moves. It
        // used to send 'local', which the server stopped accepting, so every
        // press from the dashboard failed before the build began.
        'abi': abi.wire,
        // Android is the default, so the field only goes out when it differs.
        if (target != BuildTarget.android) 'platform': target.wire,
        // The file type is fixed when the build starts; an APK is the default.
        if (artifact != BuildArtifact.apk) 'artifact': artifact.wire,
      },
    ),
  );

  @override
  Future<AppBuild> build(String userId, String appId, String buildId) async =>
      AppBuild.fromJson(
        await _client.getJson(
          '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}',
        ),
      );

  @override
  Future<AppBuild> cancelBuild(
    String userId,
    String appId,
    String buildId,
  ) async => AppBuild.fromJson(
    await _client.postJson(
      'apps/${Uri.encodeComponent(userId)}/${Uri.encodeComponent(appId)}'
      '/builds/${Uri.encodeComponent(buildId)}/cancel',
      body: const <String, dynamic>{},
    ),
  );

  @override
  Future<AppPreview> preview(String userId, String appId) async {
    final body = await _client.getJsonAny('${_app(userId, appId)}/preview');
    if (body is! Map) return const AppPreview(available: false, url: '');
    return AppPreview(
      available: body['available'] == true,
      url: '${body['url'] ?? ''}',
    );
  }

  @override
  Future<List<AppBuild>> builds(String userId, String appId) async {
    final body = await _client.getJsonAny('${_app(userId, appId)}/builds');
    if (body is! List) throw const ApiException('رد غير متوقع من السيرفر');
    return [for (final e in body) AppBuild.fromJson(e as Map<String, dynamic>)];
  }

  @override
  Future<String?> buildLog(
    String userId,
    String appId,
    String buildId,
  ) async {
    try {
      final bytes = await _client.getBytes(
        '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}/log',
      );
      return utf8.decode(bytes, allowMalformed: true);
    } on ApiException {
      // A build that has not written a log yet answers with an error; that is
      // "no log", not a failure the screen should shout about.
      return null;
    }
  }

  @override
  Future<ApkLink> downloadLink(
    String userId,
    String appId,
    String buildId, {
    String? artifact,
  }) async {
    final path =
        '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}/download-link';
    final body = await _client.getJson(
      artifact == null || artifact.isEmpty
          ? path
          : '$path?artifact=${Uri.encodeQueryComponent(artifact)}',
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

  @override
  Future<ApkLink> downloadSourceLink(
    String userId,
    String appId,
    String buildId,
  ) async {
    final body = await _client.getJson(
      '${_app(userId, appId)}/builds/${Uri.encodeComponent(buildId)}/download-source-link',
    );
    final url = body['url'];
    if (url is! String || !url.startsWith('https://')) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return ApkLink(
      url: url,
      fileName: (body['fileName'] as String?) ?? 'source.zip',
    );
  }

  @override
  Future<SigningInfo> signing(String userId, String appId) async =>
      SigningInfo.fromJson(
        await _client.getJson('${_app(userId, appId)}/signing'),
      );

  @override
  Future<KeystoreFile> exportKeystore(String userId, String appId) async {
    final body = await _client.postJson('${_app(userId, appId)}/keystore/export');
    final url = body['url'];
    if (url is! String || url.isEmpty) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    final token = _exportToken(url);
    // The passwords come first: a keystore file nobody can open is not worth
    // spending the one-time link on. A backend without the password route yet
    // answers 404 and the card says so instead of pretending.
    String? storePassword;
    String? keyPassword;
    String? passwordError;
    try {
      final secrets = await _client.getJson('keystore-export/$token/password');
      storePassword = secrets['storePassword'] as String?;
      keyPassword = secrets['keyPassword'] as String?;
      if (storePassword == null || keyPassword == null) {
        passwordError = 'السيرفر رجّع باسوردات ناقصة.';
      }
    } on ApiException catch (e) {
      if (e.statusCode == 404 || e.statusCode == 501) {
        passwordError = 'كلمات مرور المفتاح غير متاحة من السيرفر بعد.';
      } else {
        rethrow;
      }
    }
    return KeystoreFile(
      bytes: await _client.getBytes('keystore-export/$token'),
      keyAlias: (body['keyAlias'] as String?) ?? '',
      expiresAt: DateTime.tryParse((body['expiresAt'] as String?) ?? ''),
      storePassword: storePassword,
      keyPassword: keyPassword,
      passwordError: passwordError,
    );
  }

  /// The export link ends in the one-time token the password route also takes,
  /// so the token is read back out of the URL the server handed over.
  String _exportToken(String url) {
    final path = Uri.tryParse(url)?.path ?? url;
    final trimmed = path.endsWith('/')
        ? path.substring(0, path.length - 1)
        : path;
    final at = trimmed.lastIndexOf('/');
    return at >= 0 ? trimmed.substring(at + 1) : trimmed;
  }

  @override
  Future<PaymobSettings> paymobSettings(String userId) async =>
      PaymobSettings.fromJson(
        await _client.getJson('payments/settings/${Uri.encodeComponent(userId)}'),
      );

  @override
  Future<PaymobSettings> savePaymobSettings(
    String userId, {
    String? secretKey,
    String? publicKey,
    String? integrationId,
    String? hmacSecret,
    String? mode,
  }) async => PaymobSettings.fromJson(
    await _client.putJson(
      'payments/settings/${Uri.encodeComponent(userId)}',
      body: {
        if (secretKey != null && secretKey.isNotEmpty) 'secretKey': secretKey,
        if (publicKey != null && publicKey.isNotEmpty) 'publicKey': publicKey,
        if (integrationId != null && integrationId.isNotEmpty)
          'integrationId': integrationId,
        if (hmacSecret != null && hmacSecret.isNotEmpty)
          'hmacSecret': hmacSecret,
        if (mode != null && mode.isNotEmpty) 'mode': mode,
      },
    ),
  );

  @override
  Future<String> uploadImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
  }) async {
    final body = await _client.postMultipart(
      'media/upload',
      field: 'file',
      filename: filename,
      bytes: bytes,
      contentType: contentType,
    );
    final url = body['url'];
    if (url is! String || url.isEmpty) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return url;
  }
}

/// Where the browser fetches the file from, and the name it is saved under.
/// What the server says about an app's signing key. [configured] false means
/// the app has no key yet, so a fingerprint cannot be shown.
class SigningInfo {
  const SigningInfo({
    required this.configured,
    this.keyAlias,
    this.createdAt,
    this.certificateSha256,
  });

  const SigningInfo.notConfigured() : this(configured: false);

  final bool configured;
  final String? keyAlias;
  final String? createdAt;
  final String? certificateSha256;

  factory SigningInfo.fromJson(Map<String, dynamic> j) => SigningInfo(
    configured: j['configured'] == true,
    keyAlias: j['keyAlias'] as String?,
    createdAt: j['createdAt'] as String?,
    certificateSha256: j['certificateSha256'] as String?,
  );
}

class ApkLink {
  const ApkLink({required this.url, required this.fileName});

  final String url;
  final String fileName;
}

/// The app's own signing key, already fetched: the server hands it over once
/// and never again, so the caller must save these bytes immediately.
class KeystoreFile {
  const KeystoreFile({
    required this.bytes,
    required this.keyAlias,
    required this.expiresAt,
    this.storePassword,
    this.keyPassword,
    this.passwordError,
  });

  final List<int> bytes;
  final String keyAlias;
  final DateTime? expiresAt;

  /// The two passwords Play asks for when the key is uploaded. Shown once and
  /// never kept: the caller displays them and drops them.
  final String? storePassword;
  final String? keyPassword;

  /// Why the passwords are missing, when the server has no route for them yet.
  final String? passwordError;

  /// PKCS#12 keystore, named after the key the server keeps.
  String get fileName => '${keyAlias.isEmpty ? 'keystore' : keyAlias}.p12';
}
