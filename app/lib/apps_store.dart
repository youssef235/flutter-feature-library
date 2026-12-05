import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart' show ApiException;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apps_api.dart';
import 'save_file.dart';
import 'templates.g.dart';

/// A starting point offered by the "new app" wizard and the templates page.
class AppTemplate {
  const AppTemplate({
    required this.id,
    required this.title,
    required this.kind,
    required this.blurb,
    required this.screens,
    required this.colorValue,
    required this.components,
    required this.previewFeature,
    this.openComponents = false,
  });

  final String id;
  final String title;
  final String kind;
  final String blurb;
  final int screens;
  final int colorValue;

  /// Feature ids preselected in the wizard.
  final List<String> components;

  /// Feature id whose entry screen the preview button opens.
  final String previewFeature;

  /// True when any component may be added (the custom template).
  final bool openComponents;

  // The templates are data (docs/presets/*.json, turned into
  // templates.g.dart by tools/gen_presets.py). These names stay so existing
  // callers and tests keep working.
  static const restaurant = restaurantTemplate;
  static const store = storeTemplate;
  static const bookings = bookingsTemplate;
  static const blank = blankTemplate;

  static const all = builtInTemplates;

  /// Platform basics every template may use.
  static const core = [
    'auth',
    'profile',
    'settings',
    'notifications',
    'theme_mode',
  ];

  /// Whether [featureId] belongs to this template. A template with
  /// [openComponents] (the custom one) may use anything.
  bool allows(String featureId) =>
      openComponents ||
      core.contains(featureId) ||
      components.contains(featureId);

  static AppTemplate byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => blank);
}

class AppProject {
  AppProject({
    required this.id,
    required this.name,
    required this.templateId,
    required this.components,
    required this.createdAt,
    this.settings = const {},
    this.build,
    this.synced = true,
    this.buildTarget = BuildTarget.android,
  });

  /// The server's id (a UUID). Legacy device-only apps keep their old
  /// `app-…` id until they are uploaded, and have [synced] false.
  final String id;
  String name;
  final String templateId;
  List<String> components;
  final int createdAt;

  /// The settings object the server stores verbatim; edits send it back with
  /// only the keys we own changed, so nothing else is lost.
  Map<String, dynamic> settings;

  /// The newest build the server reported, null before the first build.
  AppBuild? build;

  /// What the last build asked for. Kept on the project because the status
  /// responses of older servers do not say which platform a build is for.
  BuildTarget buildTarget;

  /// False for an app that exists only on this device.
  final bool synced;

  AppTemplate get template => AppTemplate.byId(templateId);

  BuildStatus? get buildStatus => build?.status;
  bool get hasSuccessfulBuild => build?.status == BuildStatus.success;
  bool get building => build != null && !build!.status.terminal;

  Map<String, dynamic> toLocalJson() => {
    'id': id,
    'name': name,
    'template': templateId,
    'components': components,
    'createdAt': createdAt,
  };

  factory AppProject.fromLocalJson(Map<String, dynamic> j) => AppProject(
    id: j['id'] as String,
    name: j['name'] as String,
    templateId: j['template'] as String,
    components: List<String>.from(j['components'] as List),
    createdAt: j['createdAt'] as int,
    synced: false,
  );

  factory AppProject.fromServer(ServerApp a) => AppProject(
    id: a.id,
    name: a.name,
    templateId: a.template,
    components: a.features,
    createdAt: a.createdAt,
    settings: a.settings,
  );
}

class ActivityEntry {
  const ActivityEntry(this.text, this.at, this.kind);

  final String text;
  final int at;

  /// ready | building | added | failed
  final String kind;

  Map<String, dynamic> toJson() => {'t': text, 'a': at, 'k': kind};

  factory ActivityEntry.fromJson(Map<String, dynamic> j) =>
      ActivityEntry(j['t'] as String, j['a'] as int, j['k'] as String);
}

/// The signed-in user's apps. The server owns them (`/apps/{userId}`); this
/// store caches them for the screens, polls running builds and keeps a small
/// activity log on the device. Apps created before the server existed live
/// only on the device; they are uploaded once, the first time they are seen.
class AppsStore extends ChangeNotifier {
  AppsStore._();

  static final AppsStore instance = AppsStore._();

  /// For tests: a fresh store with no persistence, over [api].
  factory AppsStore.memory({AppsApi? api}) {
    final s = AppsStore._().._persist = false;
    s.api = api ?? MemoryAppsApi();
    return s;
  }

  /// For tests: a fresh store that reads and writes device storage.
  factory AppsStore.persisted({required AppsApi api}) =>
      AppsStore._()..api = api;

  /// The platform API. The host sets it once; it carries the user's token.
  AppsApi? api;

  /// How often a running build is checked.
  Duration pollEvery = const Duration(seconds: 4);

  static const _keyBase = 'banna.apps.v2';
  String? _userId;
  String get _key => '$_keyBase.${_userId ?? 'anonymous'}';

  bool _persist = true;
  bool _loaded = false;
  bool _loading = false;
  String? _loadError;
  final List<AppProject> _apps = [];
  final List<ActivityEntry> _activity = [];
  Timer? _poller;

  List<AppProject> get apps => List.unmodifiable(_apps);
  List<ActivityEntry> get activity => List.unmodifiable(_activity.reversed);
  bool get loaded => _loaded;
  bool get loading => _loading;

  /// Why the list could not be loaded, null when it loaded.
  String? get loadError => _loadError;

  /// The signed-in owner whose apps this store holds, or null when signed
  /// out. Owner-side tools (sending a notification) need it.
  String? get userId => _userId;

  AppProject? byId(String id) => _apps.where((a) => a.id == id).firstOrNull;

  /// Apps whose newest build finished successfully.
  int get readyCount => _apps.where((a) => a.hasSuccessfulBuild).length;

  int get buildsCount => _apps.where((a) => a.build != null).length;

  int get componentsUsed => _apps.expand((a) => a.components).toSet().length;

  /// Switches the store to [userId]'s own apps. A new account starts empty.
  void bindUser(String? userId) {
    if (userId == _userId && (_loaded || _loading)) return;
    if (userId == null && _userId == null) return;
    _userId = userId;
    _loaded = false;
    _loading = false;
    _loadError = null;
    _poller?.cancel();
    _apps.clear();
    _activity.clear();
    if (userId != null) Future.microtask(load);
  }

  /// Loads the apps from the server and uploads any device-only ones.
  Future<void> load() async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null || _loading) return;
    _loading = true;
    _loadError = null;
    notifyListeners();
    try {
      final local = await _readLocal();
      final server = await api.list(uid);
      if (uid != _userId) return;
      _apps
        ..clear()
        ..addAll(server.map(AppProject.fromServer));
      _activity
        ..clear()
        ..addAll(local.activity);
      await _uploadLocal(uid, api, local.apps);
      _loaded = true;
      notifyListeners();
      await Future.wait([for (final a in List.of(_apps)) _refreshBuild(a)]);
      _syncPoller();
    } on ApiException catch (e) {
      _loadError = friendlyApiMessage(e);
    } catch (_) {
      _loadError = 'تعذّر تحميل تطبيقاتك. جرّب مرة تانية.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Retry after a failed [load].
  Future<void> reload() async {
    _loaded = false;
    await load();
  }

  String get _activityKey => 'banna.activity.v3.${_userId ?? 'anonymous'}';

  /// Device-only apps (saved before the server existed) and the activity log.
  Future<({List<AppProject> apps, List<ActivityEntry> activity})>
  _readLocal() async {
    final apps = <AppProject>[];
    final activity = <ActivityEntry>[];
    if (!_persist) return (apps: apps, activity: activity);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        for (final e in (j['apps'] as List? ?? const [])) {
          apps.add(AppProject.fromLocalJson(e as Map<String, dynamic>));
        }
      }
      final act = prefs.getString(_activityKey);
      if (act != null) {
        for (final e in (jsonDecode(act) as List)) {
          activity.add(ActivityEntry.fromJson(e as Map<String, dynamic>));
        }
      }
    } catch (_) {}
    return (apps: apps, activity: activity);
  }

  /// One-time upload of apps that were saved on this device before the
  /// server existed. Each one is removed from the device only after the
  /// server accepted it, so a failure loses nothing and retries next load.
  Future<void> _uploadLocal(
    String uid,
    AppsApi api,
    List<AppProject> local,
  ) async {
    if (local.isEmpty) return;
    var uploaded = 0;
    final remaining = List<AppProject>.of(local);
    for (final app in local) {
      try {
        // Another tab or an older page may have uploaded this app since we
        // read the list: look at storage again right before sending it, so
        // one device app becomes one server app.
        final claim = '$uid/${app.id}';
        // Someone else is sending it right now: leave it in storage, that
        // run removes it once the server accepts it.
        if (!_claimed.add(claim)) continue;
        if (!await _stillOnDevice(app.id)) {
          _claimed.remove(claim);
          remaining.remove(app);
          continue;
        }
        final created = await api.create(
          uid,
          name: app.name,
          settings: {'template': app.templateId, 'features': app.components},
        );
        _apps.add(AppProject.fromServer(created));
        remaining.remove(app);
        uploaded++;
        await _writeDeviceOnly(remaining);
        _claimed.remove('$uid/${app.id}');
      } catch (_) {
        _claimed.remove('$uid/${app.id}');
        break;
      }
    }
    if (uploaded > 0) {
      _activity.add(
        ActivityEntry(
          'رفعنا $uploaded ${uploaded == 1 ? 'تطبيق' : 'تطبيقات'} كانت محفوظة على جهازك إلى حسابك',
          DateTime.now().millisecondsSinceEpoch,
          'added',
        ),
      );
      await _saveActivity();
    }
  }

  static final Set<String> _claimed = <String>{};

  Future<bool> _stillOnDevice(String id) async {
    if (!_persist) return true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(_key);
      if (raw == null) return false;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return (j['apps'] as List? ?? const []).any(
        (e) => (e as Map<String, dynamic>)['id'] == id,
      );
    } catch (_) {
      return true;
    }
  }

  Future<void> _writeDeviceOnly(List<AppProject> deviceOnly) async {
    if (!_persist) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (deviceOnly.isEmpty) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(
          _key,
          jsonEncode({'apps': deviceOnly.map((a) => a.toLocalJson()).toList()}),
        );
      }
    } catch (_) {}
  }

  Future<void> _saveActivity() async {
    if (!_persist) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final recent = _activity.length > 50
          ? _activity.sublist(_activity.length - 50)
          : _activity;
      await prefs.setString(
        _activityKey,
        jsonEncode(recent.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  String _messageOf(Object e) => friendlyApiMessage(e);

  void _log(String text, String kind) {
    _activity.add(
      ActivityEntry(text, DateTime.now().millisecondsSinceEpoch, kind),
    );
    _saveActivity();
  }

  /// Creates the app on the server and returns it. Throws [AppsFailure] with
  /// a message to show when the server refuses or cannot be reached.
  Future<AppProject> create({
    required String name,
    required AppTemplate template,
    required List<String> components,
    Map<String, String> theme = const {},
  }) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      throw const AppsFailure('سجّل دخولك الأول.');
    }
    try {
      final created = await api.create(
        uid,
        name: name.trim(),
        settings: {
          'template': template.id,
          'features': components,
          ..._themeSettings(theme),
        },
      );
      final app = AppProject.fromServer(created);
      _apps.add(app);
      _log('أُنشئ تطبيق «${app.name}» على حسابك', 'added');
      notifyListeners();
      return app;
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Sends a notification to the app's customers; returns how many got it.
  Future<int> sendNotification(
    String appId, {
    required String title,
    required String body,
    String? customerId,
  }) async {
    final api = this.api;
    if (api == null) throw const AppsFailure('سجّل دخولك الأول.');
    try {
      return await api.sendNotification(
        appId,
        title: title,
        body: body,
        customerId: customerId,
      );
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// What this app's owner already sent, newest first, one page at a time.
  Future<SentNotificationsPage> sentNotifications(
    String appId, {
    int page = 0,
    int size = 20,
  }) async {
    final api = this.api;
    if (api == null) throw const AppsFailure('سجّل دخولك الأول.');
    try {
      return await api.sentNotifications(appId, page: page, size: size);
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// The theme keys a build reads. Empty values are left out so the build
  /// keeps its own defaults.
  static Map<String, String> _themeSettings(Map<String, String> theme) => {
    for (final e in theme.entries)
      if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
  };

  /// Saves the app's colors and mode. They reach the next build through the
  /// app's settings (local runner, Codemagic, export all read them there).
  Future<void> setTheme(
    String id, {
    String? themeMode,
    String? primaryColor,
    String? secondaryColor,
    String? cardColor,
    String? backgroundColor,
  }) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    final settings = _settingsWith(app, app.components);
    if (themeMode != null) settings['themeMode'] = themeMode;
    settings['primaryColor'] = primaryColor ?? '';
    settings['secondaryColor'] = secondaryColor ?? '';
    settings['cardColor'] = cardColor ?? '';
    settings['backgroundColor'] = backgroundColor ?? '';
    if ((settings['primaryColor'] as String).isEmpty) {
      settings.remove('primaryColor');
    }
    if ((settings['secondaryColor'] as String).isEmpty) {
      settings.remove('secondaryColor');
    }
    if ((settings['cardColor'] as String).isEmpty) {
      settings.remove('cardColor');
    }
    if ((settings['backgroundColor'] as String).isEmpty) {
      settings.remove('backgroundColor');
    }
    try {
      final saved = await api.update(
        uid,
        id,
        name: app.name,
        settings: settings,
      );
      app.settings = saved.settings;
      _log('اتغيّر شكل «${app.name}»', 'edited');
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  Map<String, dynamic> _settingsWith(AppProject app, List<String> components) =>
      {...app.settings, 'template': app.templateId, 'features': components};

  /// Saves the app's own dashboard: which pages it shows, in which order, and
  /// what each page is called. The app's settings carry it, so the dashboard
  /// config for this app is built from its own words, not a shared default.
  Future<void> setDashboard(
    String id, {
    List<String> order = const [],
    List<String> hidden = const [],
    Map<String, String> labels = const {},
  }) async {
    final app = byId(id);
    if (app == null) return;
    final clean = {
      if (order.isNotEmpty) 'order': order,
      if (hidden.isNotEmpty) 'hidden': hidden,
      if (labels.isNotEmpty)
        'labels': {
          for (final e in labels.entries)
            if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
        },
    };
    final settings = _settingsWith(app, app.components);
    if (clean.isEmpty) {
      settings.remove('dashboard');
    } else {
      settings['dashboard'] = clean;
    }
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      app.settings = settings;
      notifyListeners();
      return;
    }
    try {
      final saved = await api.update(
        uid,
        id,
        name: app.name,
        settings: settings,
      );
      app.settings = saved.settings;
      _log('اتظبطت لوحة تحكم «${app.name}»', 'edited');
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  Future<void> setComponents(String id, List<String> components) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    try {
      final saved = await api.update(
        uid,
        id,
        name: app.name,
        settings: _settingsWith(app, components),
      );
      final added = components.where((c) => !app.components.contains(c)).length;
      app.components = saved.features;
      app.settings = saved.settings;
      if (added > 0) {
        _log('أُضيفت $added مكوّنات إلى «${app.name}»', 'added');
      }
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  Future<void> rename(String id, String name) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null || name.trim().isEmpty) {
      return;
    }
    try {
      final saved = await api.update(
        uid,
        id,
        name: name.trim(),
        settings: _settingsWith(app, app.components),
      );
      app.name = saved.name;
      app.settings = saved.settings;
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  Future<void> remove(String id) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return;
    try {
      await api.delete(uid, id);
    } on ApiException catch (e) {
      // Already gone on the server: the list should match.
      if (e.statusCode != 404) throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
    _apps.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // ── builds ──

  /// Asks the server to build the app. The status then follows the server.
  Future<void> startBuild(
    String id, {
    ApkAbi abi = ApkAbi.arm,
    BuildTarget target = BuildTarget.android,
  }) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    var ignoredIos = false;
    try {
      app.build = await api.startBuild(uid, id, abi: abi, target: target);
      app.buildTarget = app.build?.target ?? target;
      _log(
        target == BuildTarget.ios
            ? 'بدأ بناء iOS (ملف غير موقّع) لـ «${app.name}»'
            : 'بدأ بناء «${app.name}»',
        'building',
      );
      notifyListeners();
      _syncPoller();
      // An older server ignores the platform field and builds an APK. Say so
      // instead of letting an APK pass for an iOS file.
      ignoredIos =
          target == BuildTarget.ios && app.build?.target != BuildTarget.ios;
    } on ApiException catch (e) {
      if (e.code == 'BUILD_ALREADY_RUNNING') {
        await _refreshBuild(app);
        notifyListeners();
        _syncPoller();
        throw const AppsFailure('في بناء شغال دلوقتي لهذا التطبيق. بنتابعه.');
      }
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
    if (ignoredIos) {
      throw const AppsFailure(
        'السيرفر الحالي لسه مش بيدعم بناء iOS، فالبناء اللي بدأ ده APK أندرويد.',
      );
    }
  }

  Future<void> _refreshBuild(AppProject app) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return;
    try {
      final current = app.build;
      if (current != null && !current.status.terminal) {
        app.build = await api.build(uid, app.id, current.buildId);
      } else if (current == null) {
        final all = await api.builds(uid, app.id);
        app.build = all.isEmpty ? null : all.first;
      }
      if (app.build?.target == BuildTarget.ios) {
        app.buildTarget = BuildTarget.ios;
      }
      final b = app.build;
      if (b != null &&
          current != null &&
          !current.status.terminal &&
          b.status.terminal) {
        _log(
          b.status == BuildStatus.success
              ? 'اكتمل بناء «${app.name}» وملف الـ APK جاهز'
              : '${b.status.label}: «${app.name}»',
          b.status == BuildStatus.success ? 'ready' : 'failed',
        );
      }
    } catch (_) {
      // A failed check keeps the last known state; the next poll retries.
    }
  }

  void _syncPoller() {
    final any = _apps.any((a) => a.building);
    if (!any) {
      _poller?.cancel();
      _poller = null;
      return;
    }
    _poller ??= Timer.periodic(pollEvery, (_) => _poll());
  }

  bool _polling = false;

  Future<void> _poll() async {
    if (_polling) return;
    _polling = true;
    try {
      await Future.wait([
        for (final a in _apps.where((a) => a.building)) _refreshBuild(a),
      ]);
      notifyListeners();
    } finally {
      _polling = false;
      _syncPoller();
    }
  }

  /// Asks the server for a fresh signed link to the APK of the successful
  /// build and hands it to the browser, which shows its own progress bar.
  /// Returns false when the platform cannot open downloads here.
  Future<bool> downloadApk(String id) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = app?.build;
    if (app == null || uid == null || api == null || build == null) {
      throw const AppsFailure('مفيش بناء جاهز للتحميل.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('البناء لسه ما اكتملش.');
    }
    try {
      final link = await api.downloadLink(uid, id, build.buildId);
      return await openDownload(link.url, link.fileName);
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Same as [downloadApk] for an unsigned iOS build: the file is a zip that
  /// holds the app without a signature, so it cannot be installed on an
  /// iPhone until someone signs it with an Apple Developer account.
  Future<bool> downloadIos(String id) async {
    final app = byId(id);
    final build = app?.build;
    if (app == null || build == null) {
      throw const AppsFailure('مفيش بناء جاهز للتحميل.');
    }
    if (app.buildTarget != BuildTarget.ios && build.target != BuildTarget.ios) {
      throw const AppsFailure('البناء ده APK أندرويد، مش ملف iOS.');
    }
    return downloadApk(id);
  }

  /// Same as [downloadApk] for the source zip of the successful build.
  /// BUILD_NOT_READY here also means an older build that has no source zip.
  Future<bool> downloadSource(String id) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = app?.build;
    if (app == null || uid == null || api == null || build == null) {
      throw const AppsFailure('مفيش بناء جاهز لتنزيل الكود.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('البناء لسه ما اكتملش.');
    }
    try {
      final link = await api.downloadSourceLink(uid, id, build.buildId);
      return await openDownload(link.url, link.fileName);
    } on ApiException catch (e) {
      if (e.code == 'BUILD_NOT_READY') {
        throw const AppsFailure(
          'كود المصدر مش متاح للبناء ده. لو التطبيق اتبنى قبل ميزة الكود، '
          'ابنِه من جديد وهيتولّد الكود.',
        );
      }
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }
}

/// A user-presentable reason an apps action failed.
/// Arabic text for a failed platform call. Known backend codes and statuses
/// get a specific message; any other English or empty backend text is never
/// shown raw.
String friendlyApiMessage(Object e) {
  if (e is! ApiException) return 'تعذّر الاتصال بالسيرفر. جرّب مرة تانية.';
  const byCode = <String, String>{
    'DOWNLOAD_MOVED': 'صفحتك قديمة. حدّث الصفحة وجرّب التحميل تاني.',
    'BUILD_NOT_READY': 'البناء لسه ما اكتملش.',
    'BUILD_ALREADY_RUNNING': 'في بناء شغال دلوقتي لهذا التطبيق. بنتابعه.',
    'APP_NOT_FOUND': 'التطبيق ده مش موجود. يمكن اتحذف. حدّث الصفحة.',
    'BUILD_NOT_FOUND': 'البناء ده مش موجود. حدّث الصفحة وجرّب تاني.',
    'APP_NAME_REQUIRED': 'اكتب اسم التطبيق.',
    'FEATURES_REQUIRED': 'اختار مكوّن واحد على الأقل.',
    'APP_FEATURES_INVALID': 'في مكوّن مش مناسب لقالب التطبيق ده أو مش معروف. راجع المكوّنات وجرّب تاني.',
    'INVALID_ABI': 'نوع الـAPK ده مش مدعوم. اختار نوع تاني.',
  };
  final byKnown = byCode[e.code];
  if (byKnown != null) return byKnown;
  switch (e.statusCode) {
    case 401:
      return 'انتهت جلستك. سجّل دخولك من جديد.';
    case 403:
      return 'مش مسموح لك بالإجراء ده.';
    case 404:
      return 'مش لاقيين المطلوب. حدّث الصفحة وجرّب تاني.';
    case 409:
      return 'الإجراء ده مش متاح دلوقتي. جرّب بعد شوية.';
    case 410:
      return 'صفحتك قديمة. حدّث الصفحة وجرّب تاني.';
    case 429:
      return 'طلبات كتير. استنى شوية وجرّب تاني.';
    case final int c when c >= 500:
      return 'السيرفر عنده مشكلة مؤقتة. جرّب بعد شوية.';
  }
  final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(e.message);
  return hasArabic ? e.message : 'حصل خطأ. جرّب مرة تانية.';
}

class AppsFailure implements Exception {
  const AppsFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// In-memory [AppsApi] for tests and for hosts started without a backend.
class MemoryAppsApi implements AppsApi {
  final Map<String, List<ServerApp>> _apps = {};
  final Map<String, List<AppBuild>> _builds = {};
  int _n = 0;

  /// Statuses the next [build] polls return, per build id, in order.
  final Map<String, List<BuildStatus>> script = {};

  /// Makes the named call fail once with this error.
  final Map<String, ApiException> failNext = {};

  void _maybeFail(String op) {
    final e = failNext.remove(op);
    if (e != null) throw e;
  }

  @override
  Future<List<ServerApp>> list(String userId) async {
    _maybeFail('list');
    return List.of(_apps[userId] ?? const []);
  }

  @override
  Future<ServerApp> create(
    String userId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async {
    _maybeFail('create');
    final app = ServerApp(
      id: 'srv-${++_n}',
      name: name,
      template: (settings['template'] as String?) ?? 'blank',
      features: List<String>.from(settings['features'] as List? ?? const []),
      settings: settings,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    (_apps[userId] ??= []).add(app);
    return app;
  }

  @override
  Future<ServerApp> update(
    String userId,
    String appId, {
    required String name,
    required Map<String, dynamic> settings,
  }) async {
    _maybeFail('update');
    final list = _apps[userId] ?? [];
    final i = list.indexWhere((a) => a.id == appId);
    if (i < 0) throw const ApiException('not found', statusCode: 404);
    list[i] = ServerApp(
      id: appId,
      name: name,
      template: (settings['template'] as String?) ?? list[i].template,
      features: List<String>.from(settings['features'] as List? ?? const []),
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
  }) async {
    _maybeFail('startBuild');
    lastAbi = abi;
    lastTarget = target;
    final b = AppBuild(
      buildId: 'b-${++_n}',
      appId: appId,
      status: BuildStatus.queued,
      target: echoesTarget ? target : BuildTarget.android,
    );
    (_builds[appId] ??= []).insert(0, b);
    return b;
  }

  @override
  Future<AppBuild> build(String userId, String appId, String buildId) async {
    _maybeFail('build');
    final steps = script[buildId];
    final current = (_builds[appId] ?? []).firstWhere(
      (b) => b.buildId == buildId,
    );
    if (steps == null || steps.isEmpty) return current;
    final next = AppBuild(
      buildId: buildId,
      appId: appId,
      status: steps.removeAt(0),
      target: current.target,
    );
    final list = _builds[appId]!;
    list[list.indexWhere((b) => b.buildId == buildId)] = next;
    return next;
  }

  @override
  Future<List<AppBuild>> builds(String userId, String appId) async {
    _maybeFail('builds');
    return List.of(_builds[appId] ?? const []);
  }

  @override
  Future<ApkLink> downloadLink(
    String userId,
    String appId,
    String buildId,
  ) async {
    _maybeFail('download');
    linksIssued++;
    return ApkLink(
      url: 'https://signed.example/$buildId?n=$linksIssued',
      fileName: 'app-$appId.apk',
    );
  }

  @override
  Future<ApkLink> downloadSourceLink(
    String userId,
    String appId,
    String buildId,
  ) async {
    _maybeFail('downloadSource');
    sourceLinksIssued++;
    return ApkLink(
      url: 'https://signed.example/src/$buildId?n=$sourceLinksIssued',
      fileName: 'source-$appId.zip',
    );
  }

  /// How many signed links were requested (each click asks for a fresh one).
  int linksIssued = 0;
  int sourceLinksIssued = 0;
}
