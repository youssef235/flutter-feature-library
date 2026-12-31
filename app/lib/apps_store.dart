import 'dart:async';
import 'dart:convert';

import 'package:app_core/app_core.dart' show ApiException, AppMoney;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_admin_family.dart';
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
    this.iconKey = 'catalog',
    required this.colorValue,
    required this.components,
    required this.previewFeature,
    this.openComponents = false,
    this.pickerOrder,
    this.pickerName,
    this.pickerBackdrop,
    this.pickerLines = const [],
    this.available = true,
  });

  final String id;
  final String title;
  final String kind;
  final String blurb;
  final int screens;

  /// The designer's line icon for this template (a `appIconKeys` key).
  final String iconKey;
  final int colorValue;

  /// Feature ids preselected in the wizard.
  final List<String> components;

  /// Feature id whose entry screen the preview button opens.
  final String previewFeature;

  /// True when any component may be added (the custom template).
  final bool openComponents;

  // The dashboard's template picker: where the card sits (right to left in an
  // RTL row), the card's own name, the three lines under it and the flat
  // colour behind the picture. All four come from the preset data, so no
  // widget carries copy for a template by name.
  final int? pickerOrder;
  final String? pickerName;
  final int? pickerBackdrop;
  final List<String> pickerLines;

  /// Whether this template is offered in the picker at all.
  bool get inPicker => pickerName != null;

  /// Whether the type can be built today. Every template in [all] can be, so
  /// this is true for every card the platform offers; it stays because a type
  /// that cannot be built must never be picked, and a card still says so.
  final bool available;

  // The templates are data (docs/presets/*.json, turned into
  // templates.g.dart by tools/gen_presets.py). These names stay so existing
  // callers and tests keep working.
  static const restaurant = restaurantTemplate;
  static const store = storeTemplate;
  static const bookings = bookingsTemplate;
  static const blank = blankTemplate;

  /// Every template the platform offers. A type with no preset in
  /// `docs/presets/` cannot be built (`gen_app.sh` stops with "unknown
  /// preset"), so it is not here and never becomes a choice; the types
  /// Youssef's guide lists for later are kept in [unbuiltTemplates].
  static const all = builtInTemplates;

  /// How many features an app of each template really gets, as the templates
  /// API reports it, keyed by template id.
  ///
  /// The dashboard used to print a number it knew itself, and that number did
  /// not match what the server stores: the client's idea of a template's
  /// contents is not the server's seed. One field, filled from the API, feeds
  /// the card; until the API answers the card shows what it can honestly show
  /// (the template's own components), never a made-up total.
  static final Map<String, int> serverFeatureCounts = {};

  /// The components a save on each template will keep, as the server answers.
  ///
  /// The picker used to decide this itself, from [allows]: the same rule in
  /// two places, and the two drifted. A template's preset is what a new app
  /// starts with, while the server keeps more than that (theme_mode, the
  /// account surface, banners), so the dashboard could offer a component the
  /// save refused, or hide one it would have kept. Filled from the templates
  /// endpoint; empty for a template the server has not answered for.
  static final Map<String, Set<String>> serverAcceptedComponents = {};

  /// Templates the server was already asked about. Kept apart from the answer
  /// so a template it has nothing to say about is not asked on every load,
  /// and still keeps its own rule.
  static final Set<String> serverAcceptedAsked = {};

  /// The server's feature count for this template, or null before it answers.
  int? get serverFeatureCount => serverFeatureCounts[id];

  /// The types the platform builds today, in the order the carousel names
  /// them. A new template joins the end, so the card the wheel opens on does
  /// not change under the owner's hand.
  static const readyOrder = ['store', 'restaurant', 'bookings', 'pharmacy', 'clinic'];

  /// The order the carousel shows: the templates the platform builds,
  /// in the order the carousel names them. The blank start is the button under
  /// the carousel, and a type with no preset is not a card in it at all.
  static List<AppTemplate> get carousel {
    final ready = all.where((t) => t.id != 'blank').toList()
      ..sort(
        (a, b) => readyOrder.indexOf(a.id).compareTo(readyOrder.indexOf(b.id)),
      );
    return ready;
  }

  /// The card the step opens on: the middle of the three that build today.
  static const openingIndex = 1;

  /// Platform basics every template may use.
  static const core = [
    'auth',
    'profile',
    'settings',
    'notifications',
    'theme_mode',
  ];

  /// Features every template may add and none gets by default: the owner
  /// chooses them in the wizard, and a template's own [components] decide
  /// only what is picked for them.
  static const optional = ['banners'];

  /// Whether [featureId] belongs to this template. A template with
  /// [openComponents] (the custom one) may use anything.
  bool allows(String featureId) {
    // The server's own answer wins: it is the one that decides a save. A
    // template it has not answered for keeps the local rule, so a dashboard
    // without a backend still offers something sensible.
    final accepted = serverAcceptedComponents[id];
    if (accepted != null) return accepted.contains(featureId);
    return openComponents ||
        core.contains(featureId) ||
        optional.contains(featureId) ||
        components.contains(featureId);
  }

  static AppTemplate byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => blank);
}

/// The types Youssef's guide lists that the platform does not build yet, in
/// the guide's order. Each one carries the guide's own line for it; the
/// component count is the guide's MVP read as a feature count.
const AppTemplate deliveryTemplate = AppTemplate(
  id: 'delivery',
  title: 'توصيل ومندوبين',
  kind: 'توصيل ومندوبين',
  blurb:
      'ربط العملاء بمندوبين أو شركات توصيل لنقل الطعام أو الطرود أو المشتريات.',
  screens: 22,
  iconKey: 'delivery',
  colorValue: 0xFF2E7DFF,
  components: [
    'auth',
    'catalog',
    'cart',
    'orders',
    'addresses',
    'rating',
    'notifications',
    'support',
  ],
  previewFeature: 'orders',
  available: false,
);

const AppTemplate realEstateTemplate = AppTemplate(
  id: 'realestate',
  title: 'عقارات',
  kind: 'عقارات',
  blurb: 'عرض وحدات للبيع أو الإيجار وربط الباحثين بالملاك والوسطاء والمطورين.',
  screens: 20,
  iconKey: 'realestate',
  colorValue: 0xFF7A5AF8,
  components: [
    'auth',
    'cart',
    'orders',
    'catalog',
    'favorites',
    'support',
    'notifications',
    'rating',
  ],
  previewFeature: 'catalog',
  available: false,
);

const AppTemplate educationTemplate = AppTemplate(
  id: 'education',
  title: 'تعليم وكورسات',
  kind: 'تعليم وكورسات',
  blurb: 'بيع أو تقديم محتوى تعليمي للطلاب والأفراد والمدارس والأكاديميات.',
  screens: 23,
  iconKey: 'education',
  colorValue: 0xFFF59E0B,
  components: [
    'auth',
    'cart',
    'profile',
    'catalog',
    'orders',
    'rating',
    'notifications',
  ],
  previewFeature: 'catalog',
  available: false,
);

const AppTemplate marketplaceTemplate = AppTemplate(
  id: 'marketplace',
  title: 'إعلانات مبوبة وسوق',
  kind: 'إعلانات مبوبة وسوق',
  blurb: 'منصة تجمع عروض البائعين والمشترين في المستعمل والسيارات والخدمات والمنتجات.',
  screens: 21,
  iconKey: 'marketplace',
  colorValue: 0xFF0EA5E9,
  components: [
    'auth',
    'cart',
    'orders',
    'catalog',
    'favorites',
    'support',
    'rating',
    'notifications',
  ],
  previewFeature: 'catalog',
  available: false,
);

const AppTemplate walletTemplate = AppTemplate(
  id: 'wallet',
  title: 'محفظة ومدفوعات',
  kind: 'محفظة ومدفوعات',
  blurb: 'إدارة رصيد ومدفوعات وتحويلات رقمية، من أكثر الأنواع حساسية تنظيميًا.',
  screens: 18,
  iconKey: 'wallet',
  colorValue: 0xFF16A34A,
  components: [
    'auth',
    'catalog',
    'cart',
    'profile',
    'notifications',
    'support',
    'settings',
    'orders',
  ],
  previewFeature: 'profile',
  available: false,
);

const AppTemplate crmTemplate = AppTemplate(
  id: 'crm',
  title: 'إدارة أعمال CRM',
  kind: 'إدارة أعمال CRM',
  blurb: 'إدارة العملاء والمبيعات والمهام والفواتير والمخزون للشركات الصغيرة.',
  screens: 25,
  iconKey: 'crm',
  colorValue: 0xFF6366F1,
  components: [
    'auth',
    'catalog',
    'cart',
    'profile',
    'orders',
    'notifications',
    'support',
    'settings',
  ],
  previewFeature: 'orders',
  available: false,
);

const AppTemplate homeServicesTemplate = AppTemplate(
  id: 'homeservices',
  title: 'خدمات منزلية وصيانة',
  kind: 'خدمات منزلية وصيانة',
  blurb: 'ربط العملاء بفنيين وشركات للسباكة والكهرباء والتنظيف والتكييف.',
  screens: 22,
  iconKey: 'homeservices',
  colorValue: 0xFFEA580C,
  components: [
    'auth',
    'catalog',
    'cart',
    'orders',
    'addresses',
    'booking_catalog',
    'booking_flow',
    'my_bookings',
    'rating',
  ],
  previewFeature: 'booking_catalog',
  available: false,
);

const AppTemplate islamicTemplate = AppTemplate(
  id: 'islamic',
  title: 'إسلامي ومواقيت الصلاة',
  kind: 'إسلامي ومواقيت الصلاة',
  blurb: 'مواقيت صلاة وقرآن وأذكار وقبلة بإعدادات تختارها حسب موقعك.',
  screens: 16,
  iconKey: 'islamic',
  colorValue: 0xFF0D9488,
  components: [
    'auth',
    'settings',
    'notifications',
    'profile',
    'theme_mode',
    'support',
  ],
  previewFeature: 'settings',
  available: false,
);

const AppTemplate fitnessTemplate = AppTemplate(
  id: 'fitness',
  title: 'لياقة وجيم',
  kind: 'لياقة وجيم',
  blurb: 'متابعة التمارين والاشتراكات والحصص وربط الأعضاء بالنادي أو المدرب.',
  screens: 20,
  iconKey: 'fitness',
  colorValue: 0xFFDB2777,
  components: [
    'auth',
    'profile',
    'booking_catalog',
    'booking_flow',
    'my_bookings',
    'notifications',
  ],
  previewFeature: 'booking_catalog',
  available: false,
);

const AppTemplate travelTemplate = AppTemplate(
  id: 'travel',
  title: 'سفر وحجوزات',
  kind: 'سفر وحجوزات',
  blurb: 'اكتشاف الرحلات والإقامة والأنشطة ومقارنة الخيارات والحجز.',
  screens: 24,
  iconKey: 'travel',
  colorValue: 0xFF2563EB,
  components: [
    'auth',
    'cart',
    'catalog',
    'orders',
    'favorites',
    'support',
    'notifications',
  ],
  previewFeature: 'catalog',
  available: false,
);

/// Types Youssef's guide lists that the platform does not build yet, in the
/// guide's order. None of them has a preset in `docs/presets/` and none is in
/// `docs/composition-supported.json`, so the build stops with "unknown
/// preset": they are kept as the map of what comes next and are offered
/// nowhere (not in [AppTemplate.all], not in the carousel).
const List<AppTemplate> unbuiltTemplates = [
  deliveryTemplate,
  realEstateTemplate,
  educationTemplate,
  marketplaceTemplate,
  walletTemplate,
  crmTemplate,
  homeServicesTemplate,
  islamicTemplate,
  fitnessTemplate,
  travelTemplate,
];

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

  /// True when the last attempt to read the build failed, so [build] being
  /// null means "not known yet", never "never built". The screens say so
  /// instead of offering to start a build that may already be running.
  bool buildUnknown = false;

  /// True while the page is asking the server where the build stands. The
  /// screen says it is asking instead of drawing a default state ("draft",
  /// "no build yet") that the server may contradict a moment later.
  bool buildsLoading = false;

  /// What the last build asked for. Kept on the project because the status
  /// responses of older servers do not say which platform a build is for.
  BuildTarget buildTarget;

  /// False for an app that exists only on this device.
  final bool synced;

  AppTemplate get template => AppTemplate.byId(templateId);

  /// The icon the owner uploaded for this app, if any. The server keeps it in
  /// the app's settings; a missing icon is not an error.
  String? get iconUrl {
    final v = settings['iconUrl'];
    return v is String && v.isNotEmpty ? v : null;
  }

  /// The newest build that finished successfully, when the server's history
  /// still lists one. [build] is the newest build of any state, so a cancelled
  /// or failed retry used to hide the files of the build that did succeed:
  /// the page then offered «بناء نسخة أخرى» and no download at all, although
  /// the APK, the AAB and the source of the earlier build were all there.
  AppBuild? lastSuccess;

  BuildStatus? get buildStatus => build?.status;
  bool get hasSuccessfulBuild => build?.status == BuildStatus.success;

  /// The build whose files the delivery cards hand out: the newest successful
  /// one, which is the build itself when it succeeded.
  AppBuild? get deliverable =>
      build?.status == BuildStatus.success ? build : lastSuccess;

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
  factory AppsStore.memory({required AppsApi api}) {
    final s = AppsStore._().._persist = false;
    s.api = api;
    return s;
  }

  /// For tests: a fresh store that reads and writes device storage.
  factory AppsStore.persisted({required AppsApi api}) =>
      AppsStore._()..api = api;

  /// The platform API. The host sets it once; it carries the user's token.
  AppsApi? api;

  /// How often a running build is checked.
  Duration pollEvery = const Duration(seconds: 4);

  /// How long one build-status read may take before it counts as a failed
  /// poll. Without a limit a hung request left the poll marked as running, so
  /// every later tick returned at once: the screen froze on the last state it
  /// had while the clock kept counting.
  static const Duration buildStatusTimeout = Duration(seconds: 10);

  /// How often the create flow re-reads the app while the server seeds the
  /// template's content into it.
  Duration createPollEvery = const Duration(seconds: 2);

  /// How long the create flow waits for that seeding before it stops polling
  /// and tells the owner the app exists but is not finished. The app is never
  /// created twice because of it.
  Duration createLimit = const Duration(minutes: 5);

  /// A create whose answer we never saw, so a retry can look for the app it
  /// made instead of sending a second create. Cleared as soon as the app is
  /// found or the create is refused outright.
  ({String name, DateTime startedAt})? _pendingCreate;

  /// An app whose content the server is still seeding. A retry after the wait
  /// timed out picks this up and keeps watching it instead of creating again.
  ({String id, String name, DateTime startedAt})? _pendingProvision;

  /// The newest log line of each running build, keyed by build id, read from
  /// the server on every poll. The screen shows it so the wait has a face
  /// instead of a frozen percentage.
  final Map<String, String> _logTails = {};

  /// Builds the server has already answered "no log" for. A build that has not
  /// written a log yet answers 404, and asking again on every poll only
  /// repeats the failure, so each build is asked once.
  final Set<String> _noLogBuilds = {};

  /// The newest log line the server sent for [buildId], null before any.
  String? logTailFor(String? buildId) =>
      buildId == null ? null : _logTails[buildId];

  /// The last line worth showing from a build log: the newest non-empty one,
  /// trimmed and capped. Null when the log is empty or absent.
  static String? _lastLogLine(String? log) {
    if (log == null) return null;
    final lines = [
      for (final l in log.split('\n'))
        if (l.trim().isNotEmpty) l.trim(),
    ];
    if (lines.isEmpty) return null;
    final last = lines.last;
    return last.length > 160 ? last.substring(0, 160) : last;
  }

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

  /// Whether the failed load failed because the session is over (401), which
  /// the page must say plainly: «إعادة المحاولة» can never fix it, only
  /// signing in again can. Every other failure keeps the retry.
  bool get loadNeedsSignIn => _loadNeedsSignIn;
  bool _loadNeedsSignIn = false;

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
    _loadNeedsSignIn = false;
    _poller?.cancel();
    _apps.clear();
    _activity.clear();
    if (userId != null) Future.microtask(load);
  }

  /// The load in flight. A second caller joins it instead of starting a
  /// parallel request, and [reload] waits on it before asking again.
  Future<void>? _pending;

  /// Loads the apps from the server and uploads any device-only ones.
  Future<void> load() {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return Future<void>.value();
    final pending = _pending;
    if (pending != null) return pending;
    final done = Completer<void>();
    _pending = done.future;
    return _loadFrom(uid, api).whenComplete(() {
      _pending = null;
      if (!done.isCompleted) done.complete();
    });
  }

  /// Fills [AppTemplate.serverAcceptedComponents] from the templates endpoint,
  /// for every template this account can meet: the ones its apps use and the
  /// ones the wizard offers. A template the server does not answer for keeps
  /// its own rule, so a failure hides nothing.
  Future<void> loadAcceptedComponents(AppsApi api) async {
    final ids = <String>{
      for (final app in _apps) app.templateId,
      for (final template in AppTemplate.all) template.id,
    }.where((id) => !AppTemplate.serverAcceptedAsked.contains(id)).toList();
    if (ids.isEmpty) return;
    AppTemplate.serverAcceptedAsked.addAll(ids);
    final answers = await Future.wait(ids.map((id) async {
      try {
        final accepted = await api.acceptedComponents(id);
        return accepted.isEmpty ? null : MapEntry(id, accepted.toSet());
      } catch (_) {
        return null;
      }
    }));
    var learned = false;
    for (final answer in answers) {
      if (answer == null) continue;
      AppTemplate.serverAcceptedComponents[answer.key] = answer.value;
      learned = true;
    }
    if (learned) notifyListeners();
  }

  Future<void> _loadFrom(String uid, AppsApi api) async {
    _loading = true;
    _loadError = null;
    _loadNeedsSignIn = false;
    notifyListeners();
    // What a save keeps, per template, asked of the server that decides it.
    // Not awaited: the app list must not wait on the picker's question.
    unawaited(loadAcceptedComponents(api));
    try {
      final local = await _readLocal();
      final server = await api.list(uid);
      if (uid != _userId) return;
      // Keep what the list already knows about each app's build. Without
      // this the rows are rebuilt with build == null and the table paints
      // «مسودة» for a ready app until _refreshBuild answers - an owner looking
      // at his finished app saw it flip to draft, and «كمل» next to it opens
      // the wizard instead of the app.
      final known = {for (final a in _apps) a.id: a};
      _apps
        ..clear()
        ..addAll(server.map((s) {
          final fresh = AppProject.fromServer(s);
          final old = known[s.id];
          if (old != null) {
            fresh.build = old.build;
            fresh.lastSuccess = old.lastSuccess;
            fresh.buildUnknown = old.buildUnknown;
            fresh.buildTarget = old.buildTarget;
          }
          return fresh;
        }));
      _activity
        ..clear()
        ..addAll(local.activity);
      await _uploadLocal(uid, api, local.apps);
      _loaded = true;
      notifyListeners();
      await Future.wait([for (final a in List.of(_apps)) _refreshBuild(a)]);
      _syncPoller();
    } on ApiException catch (e) {
      // 30 Dec 2026: an expired session used to land on the same «تعذّر جلب
      // تطبيقاتك» screen with a «إعادة المحاولة» that could never succeed.
      // The page now says which of the two happened.
      _loadNeedsSignIn = e.statusCode == 401 || e.code == 'SESSION_EXPIRED';
      _loadError = friendlyApiMessage(e);
    } catch (_) {
      _loadNeedsSignIn = false;
      _loadError = 'تعذّر تحميل تطبيقاتك. جرّب مرة أخرى.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Retry after a failed [load]. A retry always reaches the server: a load
  /// still running is awaited first and then asked again, so the button never
  /// just redraws the answer that already failed.
  Future<void> reload() async {
    _loaded = false;
    final pending = _pending;
    if (pending != null) await pending;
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

  /// Creates the app on the server and returns it once the server has finished
  /// seeding its content. Throws [AppsFailure] with a message to show when the
  /// server refuses, cannot be reached, or fails to seed.
  ///
  /// The POST answers as soon as the app row exists; the seeding runs behind
  /// it and is watched here through [awaitProvisioning]. [onPhase] is called
  /// with what is happening now, so the waiting screen can say it.
  Future<AppProject> create({
    required String name,
    required AppTemplate template,
    required List<String> components,
    Map<String, String> theme = const {},
    String? packageId,
    void Function(String phase)? onPhase,
  }) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      throw const AppsFailure('سجّل دخولك الأول.');
    }
    final clean = name.trim();

    // A press that already made the app: keep watching it, never make another.
    final waiting = _pendingProvision;
    if (waiting != null && waiting.name == clean) {
      return awaitProvisioning(waiting.id, onPhase: onPhase);
    }

    // An earlier press whose answer never arrived: the app may exist already.
    // Look for it before sending anything, because a second create is exactly
    // how the same app appeared twice on his account.
    final pending = _pendingCreate;
    if (pending != null && pending.name == clean) {
      onPhase?.call('جارٍ البحث عن التطبيق الذي تم إنشاؤه');
      final lookup = await _findCreated(uid, api, clean, pending.startedAt);
      if (lookup.failed) {
        // Without an answer from the list we cannot tell, and creating again
        // could make the duplicate this is here to prevent.
        throw const AppsFailure(
          'تعذّر التأكد مما إذا كان التطبيق قد أُنشئ أم لا. انتظر لحظة وجرّب مجددًا — '
          'لن نُنشئ تطبيقًا آخر قبل التأكد.',
        );
      }
      final found = lookup.app;
      if (found != null) {
        _pendingCreate = null;
        _adopt(found);
        return _waitForContent(uid, api, found, onPhase);
      }
    }

    onPhase?.call('بنسجّل التطبيق على حسابك');
    final startedAt = DateTime.now();
    final ServerApp created;
    try {
      // A request that never answers used to leave the wizard's button
      // disabled forever with no message: fail loudly instead.
      created = await api
          .create(
            uid,
            name: clean,
            settings: {
              'template': template.id,
              'features': components,
              ..._themeSettings(theme),
              // The owner's own package id; the export derives one from the app's
              // name when this is absent.
              if ((packageId ?? '').trim().isNotEmpty)
                'packageId': packageId!.trim(),
            },
          )
          .timeout(const Duration(seconds: 30));
    } catch (e) {
      // The request may have reached the server with only the answer lost.
      // Remember it so the retry adopts that app instead of making another.
      _pendingCreate = (name: clean, startedAt: startedAt);
      throw AppsFailure(_messageOf(e));
    }
    _pendingCreate = null;
    final app = _adopt(created);
    _log('أُنشئ تطبيق «${app.name}» على حسابك', 'added');
    notifyListeners();
    return _waitForContent(uid, api, created, onPhase);
  }

  /// Watches one app until the server has finished seeding its content.
  ///
  /// A retry after a timeout calls this instead of [create], so pressing again
  /// never sends a second create.
  Future<AppProject> awaitProvisioning(
    String appId, {
    void Function(String phase)? onPhase,
  }) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      throw const AppsFailure('سجّل دخولك الأول.');
    }
    final server = await _readOne(uid, api, appId);
    if (server == null) {
      throw const AppsFailure(
        'لا نجد هذا التطبيق على حسابك. حدّث الصفحة وافتح «تطبيقاتي».',
      );
    }
    return _waitForContent(uid, api, server, onPhase);
  }

  Future<AppProject> _waitForContent(
    String uid,
    AppsApi api,
    ServerApp created,
    void Function(String phase)? onPhase,
  ) async {
    if (created.provisioning != AppProvisioning.provisioning) {
      if (created.provisioning == AppProvisioning.failed) {
        throw AppsFailure(_seedingFailure(created.provisioningReason));
      }
      return _adopt(created);
    }
    _pendingProvision = (
      id: created.id,
      name: created.name,
      startedAt: DateTime.now(),
    );
    final started = DateTime.now();
    onPhase?.call('بنجهّز محتوى التطبيق');
    while (true) {
      await Future<void>.delayed(createPollEvery);
      final server = await _readOne(uid, api, created.id);
      if (server != null) {
        if (server.provisioning == AppProvisioning.failed) {
          // A definitive answer: the app exists but its content failed. The
          // retry is a new app, so nothing stays pending.
          _pendingProvision = null;
          throw AppsFailure(_seedingFailure(server.provisioningReason));
        }
        if (server.provisioning == AppProvisioning.ready) {
          _pendingProvision = null;
          final ready = _adopt(server);
          _log('تطبيق «${ready.name}» جاهز', 'ready');
          notifyListeners();
          return ready;
        }
        _adopt(server);
      }
      if (DateTime.now().difference(started) > createLimit) {
        // The app is real and still seeding: the retry keeps watching it.
        throw const AppsFailure(
          'أُنشئ التطبيق على حسابك، وما زلنا نجهّز محتواه. ستجده في '
          '«تطبيقاتي» — واضغط «كمّل التجهيز» وهنكمل من غير ما نعمل تطبيق جديد.',
        );
      }
      onPhase?.call('بنجهّز محتوى التطبيق');
    }
  }

  /// One app's current state from the server, or null when the read did not
  /// answer. A poll that cannot answer is not a failed create: the loop keeps
  /// trying until [createLimit] and says so at the end.
  Future<ServerApp?> _readOne(String uid, AppsApi api, String appId) async {
    try {
      if (api case final AppsApiOne one) return await one.fetchOne(uid, appId);
      final all = await api.list(uid);
      return all.where((a) => a.id == appId).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  /// Looks for an app a lost create may have made: same name, created no
  /// earlier than a minute before the request went out. [failed] says the
  /// list itself could not be read, which is different from "not there".
  Future<({ServerApp? app, bool failed})> _findCreated(
    String uid,
    AppsApi api,
    String name,
    DateTime since,
  ) async {
    try {
      final all = await api.list(uid);
      final floor = since
          .subtract(const Duration(minutes: 1))
          .millisecondsSinceEpoch;
      final matches =
          all
              .where((a) => a.name.trim() == name && a.createdAt >= floor)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return (app: matches.firstOrNull, failed: false);
    } catch (_) {
      return (app: null, failed: true);
    }
  }

  /// Puts the server's newest word on an app into the list, keeping what the
  /// build screens already know about it.
  AppProject _adopt(ServerApp server) {
    final fresh = AppProject.fromServer(server);
    final i = _apps.indexWhere((a) => a.id == server.id);
    if (i < 0) {
      _apps.add(fresh);
      notifyListeners();
      return fresh;
    }
    final old = _apps[i];
    fresh.build = old.build;
    fresh.lastSuccess = old.lastSuccess;
    fresh.buildUnknown = old.buildUnknown;
    fresh.buildTarget = old.buildTarget;
    _apps[i] = fresh;
    notifyListeners();
    return fresh;
  }

  /// What to show when the server could not finish seeding an app.
  String _seedingFailure(String? reason) {
    final r = (reason ?? '').trim();
    if (r.isEmpty) {
      return 'التطبيق اتعمل، بس تجهيز محتواه فشل. جرّب تاني، ولو اتكرر ابعتلي '
          'هذه الرسالة.';
    }
    final arabic = RegExp(r'[\u0600-\u06FF]').hasMatch(r);
    final shown = r.length > 140 ? '${r.substring(0, 140)}…' : r;
    return arabic
        ? 'التطبيق اتعمل، بس تجهيز محتواه فشل: $shown'
        : 'التطبيق اتعمل، بس تجهيز محتواه فشل (سبب السيرفر: $shown).';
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
    // Before the try: the refusal is this method's own answer, not a server
    // error to be re-worded by the catch below.
    final app = byId(appId);
    _requireNotificationsFeature(app);
    try {
      final families = adminFamiliesFor(
        app?.components ?? const <String>[],
        templateId: app?.templateId ?? '',
      );
      return await onAdminFamily(
        families,
        (family) => api.sendNotification(
          appId,
          title: title,
          body: body,
          customerId: customerId,
          family: family,
        ),
      );
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Whether this app can be opened in a browser right now, and where. The
  /// answer comes from the server, which looks at the folder it serves, so a
  /// button is only offered when it works.
  Future<AppPreview> preview(String appId) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      return const AppPreview(available: false, url: '');
    }
    try {
      return await api.preview(uid, appId);
    } on ApiException {
      return const AppPreview(available: false, url: '');
    }
  }

  /// The app's builds, newest first, as the server lists them. Empty when the
  /// platform has no history for it yet.
  Future<List<AppBuild>> buildHistory(String appId) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return const [];
    try {
      return await api.builds(uid, appId);
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    }
  }

  /// Whether the app chose the notifications feature. The platform has no
  /// separate flag: the app's own components are the state.
  static bool _hasNotificationsFeature(AppProject? app) =>
      app?.components.contains('notifications') ?? false;

  static void _requireNotificationsFeature(AppProject? app) {
    if (!_hasNotificationsFeature(app)) {
      throw const AppsFailure('الإشعارات غير مفعّلة في هذا التطبيق.');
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
      final app = byId(appId);
      // An app that never chose the notifications feature has no inbox to
      // read: the server refuses the route with 403 FEATURE_NOT_ENABLED, so
      // asking would put a failing request on every page that shows the app.
      if (!_hasNotificationsFeature(app)) {
        return const SentNotificationsPage(items: [], total: 0);
      }
      final families = adminFamiliesFor(
        app?.components ?? const <String>[],
        templateId: app?.templateId ?? '',
      );
      return await onAdminFamily(
        families,
        (family) => api.sentNotifications(
          appId,
          page: page,
          size: size,
          family: family,
        ),
      );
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
    String? fontFamily,
    String? radiusScale,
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
    for (final entry in {
      'fontFamily': fontFamily,
      'radiusScale': radiusScale,
    }.entries) {
      final v = entry.value;
      if (v == null) continue;
      if (v.isEmpty) {
        settings.remove(entry.key);
      } else {
        settings[entry.key] = v;
      }
    }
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

  /// Saves the app's currency and language. They are the app's own: every
  /// price and every number in the built app is written with them, and the
  /// build reads them from the app's settings. An empty value clears the key,
  /// so the app falls back to the platform default (EGP, Egyptian Arabic)
  /// instead of carrying a setting nobody chose.
  Future<void> setMoney(
    String id, {
    String? currency,
    String? language,
  }) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    final settings = _settingsWith(app, app.components);
    for (final entry in {'currency': currency, 'language': language}.entries) {
      final v = entry.value?.trim();
      if (v == null) continue;
      if (v.isEmpty) {
        settings.remove(entry.key);
      } else {
        settings[entry.key] = v;
      }
    }
    try {
      final saved = await api.update(
        uid,
        id,
        name: app.name,
        settings: settings,
      );
      app.settings = saved.settings;
      _log('اتغيّرت عملة «${app.name}» ولغته', 'edited');
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Saves one setting of one feature the app carries: `catalog.calories` =
  /// `hidden`. The choices live on the app (`settings.featureSettings`), keyed
  /// by feature id, so the preview reads them at once and the next build bakes
  /// them in. A null or blank value removes the key, which puts the feature
  /// back on the default its manifest declares instead of storing a choice
  /// nobody made.
  Future<void> setFeatureSetting(
    String id,
    String featureId,
    String key,
    String? value,
  ) async {
    final app = byId(id);
    if (app == null) return;
    final uid = _userId;
    final api = this.api;
    final settings = _settingsWith(app, app.components);
    final saved = settings['featureSettings'];
    final byFeature = <String, dynamic>{
      if (saved is Map)
        for (final e in saved.entries)
          if (e.value is Map) '${e.key}': {...(e.value as Map)},
    };
    final existing = byFeature[featureId];
    final chosen = <String, dynamic>{
      if (existing is Map)
        for (final e in existing.entries) '${e.key}': e.value,
    };
    final v = value?.trim();
    if (v == null || v.isEmpty) {
      chosen.remove(key);
    } else {
      chosen[key] = v;
    }
    if (chosen.isEmpty) {
      byFeature.remove(featureId);
    } else {
      byFeature[featureId] = chosen;
    }
    if (byFeature.isEmpty) {
      settings.remove('featureSettings');
    } else {
      settings['featureSettings'] = byFeature;
    }
    if (uid == null || api == null) {
      app.settings = settings;
      notifyListeners();
      return;
    }
    try {
      final updated = await api.update(
        uid,
        id,
        name: app.name,
        settings: settings,
      );
      app.settings = updated.settings;
      _log('اتغيّر إعداد ميزة في «${app.name}»', 'edited');
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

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

  /// Features the server refused for a template, learned from a save that
  /// came back without them. The components picker stops offering them: a
  /// component the server drops must never be offered as if it were a choice.
  final Map<String, Set<String>> _refusedByTemplate = {};

  Set<String> refusedComponents(String templateId) =>
      Set.unmodifiable(_refusedByTemplate[templateId] ?? const <String>{});

  void noteRefused(String templateId, Iterable<String> ids) {
    if (ids.isEmpty) return;
    (_refusedByTemplate[templateId] ??= <String>{}).addAll(ids);
  }

  /// Saves [components] and returns the features the server actually kept.
  /// Anything the server dropped is missing from the answer, so the caller
  /// can say so instead of showing it as saved.
  Future<List<String>> setComponents(String id, List<String> components) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    // No server bound (preview, a host without a backend): the device's own
    // state is the whole truth, so nothing can be refused.
    if (app == null || uid == null || api == null) return components;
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
      return saved.features;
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
    BuildArtifact artifact = BuildArtifact.apk,
  }) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    // One build at a time: a running build is not asked for again, so a
    // second press can never queue a second build.
    if (app.building) return;
    var ignoredIos = false;
    try {
      app.lastSuccess = app.deliverable;
      app.build = await api.startBuild(
        uid,
        id,
        abi: abi,
        target: target,
        artifact: artifact,
      );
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
        throw const AppsFailure('يوجد بناء جارٍ لهذا التطبيق الآن. نتابعه.');
      }
      // The server builds one app at a time for the whole account, and refuses
      // the next one with CLOUD_BUILD_BUSY. Say which build holds the slot
      // instead of letting a 409 read as a broken connection.
      if (e.code == 'CLOUD_BUILD_BUSY') {
        await _refreshBuild(app);
        notifyListeners();
        _syncPoller();
        final busy = _apps.where((a) => a.building).toList();
        throw AppsFailure(
          busy.isEmpty
              ? 'يوجد بناء جارٍ بالفعل على حسابك. انتظر انتهاءه ثم ابدأ البناء.'
              : 'يوجد بناء جارٍ الآن لـ«${busy.first.name}». انتظر انتهاءه ثم ابدأ هذا البناء.',
        );
      }
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
    if (ignoredIos) {
      throw const AppsFailure(
        'السيرفر الحالي لا يدعم بناء iOS بعد، لذا فالبناء الذي بدأ هو APK أندرويد.',
      );
    }
  }

  /// Reads this app's builds from the server, so a build that started on
  /// another device (or before a reload) shows up as a running build instead
  /// of the page saying «لم يبدأ البناء».
  Future<void> loadBuilds(String appId) async {
    final app = byId(appId);
    if (app == null) return;
    // Before the answer: the page is asking, not "no build yet". A page that
    // draws the default first shows the owner a state that was never true.
    // No notify here: this is called from initState, and notifying mid-build
    // is an error. The build that follows reads the flag.
    app.buildsLoading = true;
    try {
      await _refreshBuild(app);
    } finally {
      app.buildsLoading = false;
    }
    notifyListeners();
    _syncPoller();
  }

  /// Asks the server to cancel a build that has not finished. The answer is
  /// the build's own state: a build that already finished comes back with its
  /// real state, so the screen never says "ملغي" for something that built.
  Future<void> cancelBuild(String id) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = app?.build;
    if (app == null || uid == null || api == null || build == null) return;
    try {
      app.build = await api.cancelBuild(uid, id, build.buildId);
      if (app.build?.status == BuildStatus.success) app.lastSuccess = app.build;
      _log('طلب إلغاء بناء «${app.name}»', 'cancel');
      notifyListeners();
      _syncPoller();
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  Future<void> _refreshBuild(AppProject app) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return;
    try {
      final current = app.build;
      if (current != null && !current.status.terminal) {
        app.build = await api
            .build(uid, app.id, current.buildId)
            .timeout(buildStatusTimeout);
      } else {
        // A finished build is not the whole truth: a newer one may have
        // started since (another tab, another device, the create flow). The
        // list is asked and a running build wins, so the header and the build
        // list can never disagree about whether something is building.
        final all = await api.builds(uid, app.id);
        // An empty answer never erases what the page already knows: a list
        // that came back empty is not a build that was undone.
        if (all.isNotEmpty) {
          // A running build is the one that matters, whatever order the
          // server lists the history in: it is what the list and the page
          // must show.
          final running = all.where((b) => !b.status.terminal).toList();
          app.build = running.isNotEmpty ? running.first : all.first;
          app.lastSuccess = all
              .where((b) => b.status == BuildStatus.success)
              .firstOrNull;
        }
      }
      app.buildUnknown = false;
      if (app.build?.status == BuildStatus.success) {
        app.lastSuccess = app.build;
      } else if (current != null &&
          app.build?.status.terminal == true &&
          app.lastSuccess == null) {
        // The retry the owner just watched failed or was cancelled: the files
        // of the earlier successful build are still his, so the history is
        // asked once for the newest successful row.
        try {
          final all = await api.builds(uid, app.id);
          app.lastSuccess = all
              .where((b) => b.status == BuildStatus.success)
              .firstOrNull;
        } catch (_) {
          // No history answer: the cards stay hidden rather than guess.
        }
      }
      if (app.build?.target == BuildTarget.ios) {
        app.buildTarget = BuildTarget.ios;
      }
      final b = app.build;
      if (b != null &&
          !b.status.terminal &&
          b.status != BuildStatus.queued &&
          !_noLogBuilds.contains(b.buildId)) {
        // The log is a nicety; the status is the answer. The tail is fetched
        // behind the poll so a slow log endpoint cannot hold the state back.
        unawaited(_tailLog(uid, api, app, b.buildId));
      }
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
      _pollFailures.remove(app.id);
    } catch (_) {
      // A failed check keeps the last known build, and the next poll retries.
      // With no build to keep, the state is unknown, not "never built".
      app.buildUnknown = app.build == null;
      _pollFailures[app.id] = (_pollFailures[app.id] ?? 0) + 1;
    }
  }

  /// Reads the running build's last log line behind the poll, so the status
  /// on screen never waits for it.
  Future<void> _tailLog(
    String uid,
    AppsApi api,
    AppProject app,
    String buildId,
  ) async {
    try {
      final tail = _lastLogLine(
        await api.buildLog(uid, app.id, buildId).timeout(buildStatusTimeout),
      );
      if (tail != null) {
        _logTails[buildId] = tail;
        if (!_disposed) notifyListeners();
      } else {
        _noLogBuilds.add(buildId);
      }
    } catch (_) {
      // A log that cannot be read is not a build that stopped.
    }
  }

  void _syncPoller() {
    // Nothing is polled while the tab is in the background.
    final any = _visible && _apps.any((a) => a.building);
    if (!any) {
      _poller?.cancel();
      _poller = null;
      return;
    }
    _poller ??= Timer.periodic(pollEvery, (_) => _poll());
  }

  /// Consecutive failed build-status polls per app id. The screen reads this
  /// so a build whose state cannot be read stops looking like a running one:
  /// a server that cannot answer is not a build that is still going.
  final Map<String, int> _pollFailures = {};

  /// After this many failed polls in a row the build's state is shown as
  /// unknown instead of running.
  static const int staleAfterFailedPolls = 3;

  /// Whether [appId]'s build status could not be read for the last
  /// [staleAfterFailedPolls] polls.
  bool buildStatusStale(String appId) =>
      (_pollFailures[appId] ?? 0) >= staleAfterFailedPolls;

  /// False while the tab is hidden: the poller stops and resumes on return.
  bool _visible = true;

  /// The app tells the store when the tab goes away or comes back.
  void setVisible(bool visible) {
    if (_visible == visible) return;
    _visible = visible;
    if (!visible) {
      _poller?.cancel();
      _poller = null;
      return;
    }
    _syncPoller();
    if (_apps.any((a) => a.building)) unawaited(_poll());
  }

  bool _polling = false;

  /// Set by [dispose]: a poll already in flight must not touch a dead store.
  bool _disposed = false;

  Future<void> _poll() async {
    if (_polling) return;
    _polling = true;
    try {
      await Future.wait([
        for (final a in _apps.where((a) => a.building)) _refreshBuild(a),
      ]);
      if (_disposed) return;
      notifyListeners();
      // The build that just turned terminal stops the timer here instead of
      // leaving it to ask a question whose answer cannot change.
      _syncPoller();
    } finally {
      _polling = false;
      _syncPoller();
    }
  }

  /// Asks the server for a fresh signed link to the APK of the successful
  /// build and hands it to the browser, which shows its own progress bar.
  /// Returns false when the platform cannot open downloads here.
  Future<bool> downloadApk(String id, {String? buildId}) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = _buildFor(app, buildId);
    if (app == null || uid == null || api == null || build == null) {
      throw const AppsFailure('لا يوجد بناء جاهز للتحميل.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('لم يكتمل البناء بعد.');
    }
    try {
      if (build.target != BuildTarget.android) {
        throw const AppsFailure('هذا البناء ليس بناء أندرويد.');
      }
      final link = await api.downloadLink(
        uid,
        id,
        build.buildId,
        artifact: 'apk',
      );
      if (!link.fileName.toLowerCase().endsWith('.apk')) {
        throw const AppsFailure('ملف APK غير متاح لهذا البناء.');
      }
      return await openDownload(link.url, link.fileName);
    } on AppsFailure {
      rethrow;
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// The build a download hands out: the one named by the caller, else the
  /// newest successful build of the app.
  AppBuild? _buildFor(AppProject? app, String? buildId) {
    if (app == null) return null;
    if (buildId != null) {
      if (app.build?.buildId == buildId) return app.build;
      if (app.lastSuccess?.buildId == buildId) return app.lastSuccess;
      return null;
    }
    return app.deliverable ?? app.build;
  }

  /// The Play bundle of the same finished build. One build produces the APK,
  /// the AAB and the source together, so this is a download of a file that
  /// already exists — it never starts a build of its own.
  Future<bool> downloadAab(String id, {String? buildId}) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = _buildFor(app, buildId);
    if (app == null || uid == null || api == null || build == null) {
      throw const AppsFailure('لا يوجد بناء جاهز للتحميل.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('لم يكتمل البناء بعد.');
    }
    if (build.target != BuildTarget.android) {
      throw const AppsFailure('هذا البناء ليس بناء أندرويد.');
    }
    try {
      final link = await api.downloadLink(
        uid,
        id,
        build.buildId,
        artifact: 'aab',
      );
      if (!link.fileName.toLowerCase().endsWith('.aab')) {
        throw const AppsFailure('ملف AAB غير متاح لهذا البناء.');
      }
      return await openDownload(link.url, link.fileName);
    } on AppsFailure {
      rethrow;
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Hands the app's own signing key to the owner. The server's link works
  /// once and dies after five minutes, so the file is fetched and saved in the
  /// same press; a second try on the same link comes back 410.
  Future<KeystoreDownload> downloadKeystore(String id) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) {
      throw const AppsFailure('لا يوجد تطبيق لتصدير مفتاح له.');
    }
    try {
      final file = await api.exportKeystore(uid, id);
      // A browser that cannot save the file still has to show the passwords:
      // they are the only copy the owner will ever get.
      final saved = await saveBytes(file.bytes, file.fileName);
      return KeystoreDownload(file, saved: saved);
    } on ApiException catch (e) {
      if (e.statusCode == 410 || e.code == 'SIGNING_LINK_INVALID') {
        throw const AppsFailure('انتهت صلاحية الرابط، اضغط مجددًا.');
      }
      if (e.statusCode == 404 || e.statusCode == 401 || e.statusCode == 501) {
        throw const AppsFailure('المفتاح غير متاح.');
      }
      throw AppsFailure(friendlyApiMessage(e));
    }
  }

  /// Same as [downloadApk] for an unsigned iOS build: the file is a zip that
  /// holds the app without a signature, so it cannot be installed on an
  /// iPhone until someone signs it with an Apple Developer account.
  Future<bool> downloadIos(String id, {String? buildId}) async {
    final app = byId(id);
    final build = _buildFor(app, buildId);
    if (app == null || build == null) {
      throw const AppsFailure('لا يوجد بناء جاهز للتحميل.');
    }
    if (build.target != BuildTarget.ios) {
      throw const AppsFailure('هذا البناء APK أندرويد، وليس ملف iOS.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('لم يكتمل البناء بعد.');
    }
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      throw const AppsFailure('لا يوجد بناء جاهز للتحميل.');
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

  /// The owner's Paymob keys as the server reports them (masked, last 4 only).
  /// A server without the endpoint is not an error: nothing is configured.
  Future<PaymobSettings> loadPaymob() async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return const PaymobSettings.empty();
    try {
      return await api.paymobSettings(uid);
    } catch (_) {
      return const PaymobSettings.empty();
    }
  }

  /// Saves the Paymob keys the owner typed; a field left empty keeps the value
  /// already saved on the server.
  Future<PaymobSettings> savePaymob({
    String? secretKey,
    String? publicKey,
    String? integrationId,
    String? hmacSecret,
    String? mode,
  }) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) {
      throw const AppsFailure('سجّل دخولك الأول.');
    }
    try {
      final saved = await api.savePaymobSettings(
        uid,
        secretKey: secretKey,
        publicKey: publicKey,
        integrationId: integrationId,
        hmacSecret: hmacSecret,
        mode: mode,
      );
      notifyListeners();
      return saved;
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Uploads an image and answers its URL on the server. Used for the app
  /// icon; the bytes never leave this method.
  Future<String> uploadIcon(
    List<int> bytes, {
    String filename = 'icon.png',
    String contentType = 'image/png',
  }) async {
    final api = this.api;
    if (api == null) throw const AppsFailure('سجّل دخولك الأول.');
    try {
      return await api.uploadImage(
        bytes: bytes,
        filename: filename,
        contentType: contentType,
      );
    } on ApiException catch (e) {
      throw AppsFailure(friendlyApiMessage(e));
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// Saves the uploaded icon on the app; a null [url] removes it and the app
  /// falls back to the generated letter tile.
  Future<void> setIcon(String id, String? url) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    if (app == null || uid == null || api == null) return;
    final settings = _settingsWith(app, app.components);
    if (url == null || url.isEmpty) {
      settings.remove('iconUrl');
    } else {
      settings['iconUrl'] = url;
    }
    try {
      final saved = await api.update(
        uid,
        id,
        name: app.name,
        settings: settings,
      );
      app.name = saved.name;
      app.settings = saved.settings;
      _log('أيقونة «${app.name}» اتحدّثت', 'settings');
      notifyListeners();
    } catch (e) {
      throw AppsFailure(_messageOf(e));
    }
  }

  /// The file name the server would hand out for the newest successful build,
  /// so a screen can tell an APK from an AAB without downloading it. Null when
  /// there is no build or the server cannot answer.
  Future<String?> downloadFileName(String id) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = app?.build;
    if (app == null || uid == null || api == null || build == null) return null;
    if (build.status != BuildStatus.success) return null;
    try {
      return (await api.downloadLink(uid, id, build.buildId)).fileName;
    } catch (_) {
      return null;
    }
  }

  /// The app's signing key as the server reports it. A server without the
  /// signing endpoint, or a key that is not set up yet, is not an error: the
  /// screen says the fingerprint is not available.
  Future<SigningInfo> signingInfo(String id) async {
    final uid = _userId;
    final api = this.api;
    if (uid == null || api == null) return const SigningInfo.notConfigured();
    try {
      return await api.signing(uid, id);
    } catch (_) {
      return const SigningInfo.notConfigured();
    }
  }

  /// Same as [downloadApk] for the source zip of the successful build.
  /// BUILD_NOT_READY here also means an older build that has no source zip.
  Future<bool> downloadSource(String id, {String? buildId}) async {
    final app = byId(id);
    final uid = _userId;
    final api = this.api;
    final build = _buildFor(app, buildId);
    if (app == null || uid == null || api == null || build == null) {
      throw const AppsFailure('لا يوجد بناء جاهز لتنزيل الكود.');
    }
    if (build.status != BuildStatus.success) {
      throw const AppsFailure('لم يكتمل البناء بعد.');
    }
    try {
      final link = await api.downloadSourceLink(uid, id, build.buildId);
      return await openDownload(link.url, link.fileName);
    } on ApiException catch (e) {
      if (e.code == 'BUILD_NOT_READY') {
        throw const AppsFailure(
          'كود المصدر غير متاح لهذا البناء. إذا بُني التطبيق قبل ميزة الكود، '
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
    // A poll that was already in flight when the screen went away must not
    // notify a store that is gone: that is a red screen in release and a
    // "used after being disposed" crash in tests.
    _disposed = true;
    _poller?.cancel();
    super.dispose();
  }
}

/// A user-presentable reason an apps action failed.
/// Arabic text for a failed platform call. Known backend codes and statuses
/// get a specific message; any other English or empty backend text is never
/// shown raw. A request that never reached the server is the only thing
/// called "could not connect"; every other failure names the reason the
/// server gave.
/// The dashboard's own lines for a failed call, in its own language.
///
/// The dashboard has an English switch, and these lines were Arabic only: an
/// owner reading the dashboard in English met Arabic exactly when something
/// went wrong (31 Dec 2026).
String _pick(String arabic, String english) =>
    AppMoney.language.isArabic ? arabic : english;

const Map<String, String> _friendlyByCodeAr = {
  'DOWNLOAD_MOVED': 'صفحتك قديمة. حدّث الصفحة وجرّب التحميل مجددًا.',
  'BUILD_NOT_READY': 'لم يكتمل البناء بعد.',
  'BUILD_LIMIT_REACHED':
      'انتهى عدد مرات البناء المتاح هذا الشهر. يتجدد أول الشهر القادم.',
  'ENGINE_REQUIRED': 'يحتاج الطلب إلى تحديد محرك البناء. حدّث الصفحة وجرّب مجددًا.',
  'BUILD_ALREADY_RUNNING': 'يوجد بناء جارٍ لهذا التطبيق الآن. نتابعه.',
  'FEATURE_DEPENDENCY_MISSING':
      'في مميزات مختارة محتاجة مميزات أخرى. افتح «تعديل المكوّنات» وضيف الناقص، وبعدها ابني.',
  'FEATURE_NOT_ENABLED':
      'هذه الميزة غير مفعّلة في هذا التطبيق. فعّلها من «تعديل المكوّنات» أولًا.',
  'CLOUD_BUILD_BUSY':
      'يوجد بناء جارٍ بالفعل على حسابك. انتظر انتهاءه ثم ابدأ البناء.',
  'APP_NOT_FOUND': 'هذا التطبيق غير موجود. ربما حُذف. حدّث الصفحة.',
  'BUILD_NOT_FOUND': 'هذا البناء غير موجود. حدّث الصفحة وجرّب مجددًا.',
  'INVALID_TRANSITION':
      'هذه الحالة نهائية ولا يمكن تغييرها مجددًا. حدّث الصفحة واطّلع على الحالة الحالية.',
  'APP_NAME_REQUIRED': 'اكتب اسم التطبيق.',
  'FEATURES_REQUIRED': 'اختار مكوّن واحد على الأقل.',
  'APP_FEATURES_INVALID':
      'يوجد مكوّن غير مناسب لقالب هذا التطبيق أو غير معروف. راجع المكوّنات وجرّب مجددًا.',
  'INVALID_ABI': 'نوع الـAPK هذا غير مدعوم. اختر نوعًا آخر.',
  'APP_FIREBASE_REGISTRATION_FAILED':
      'تعذّر تسجيل التطبيق في Firebase، فلم يبدأ البناء. المشكلة من السيرفر لا منك.',
};

const Map<String, String> _friendlyByCodeEn = {
  'DOWNLOAD_MOVED': 'Your page is out of date. Refresh it and try the download again.',
  'BUILD_NOT_READY': 'The build is not finished yet.',
  'BUILD_LIMIT_REACHED':
      "You have used this month's builds. They renew on the first of next month.",
  'ENGINE_REQUIRED':
      'The request needs a build engine. Refresh the page and try again.',
  'BUILD_ALREADY_RUNNING': 'A build for this app is running now. We are following it.',
  'FEATURE_DEPENDENCY_MISSING':
      'Some selected features need other features. Open "Edit components", add the missing ones, then build.',
  'FEATURE_NOT_ENABLED':
      'This feature is turned off for this app. Turn it on from "Edit components" first.',
  'CLOUD_BUILD_BUSY':
      'A build is already running on your account. Wait for it to finish, then start the build.',
  'APP_NOT_FOUND': 'This app does not exist. It may have been deleted. Refresh the page.',
  'BUILD_NOT_FOUND': 'This build does not exist. Refresh the page and try again.',
  'INVALID_TRANSITION':
      'This state is final and cannot be changed again. Refresh the page to see the current state.',
  'APP_NAME_REQUIRED': 'Write the app name.',
  'FEATURES_REQUIRED': 'Choose at least one component.',
  'APP_FEATURES_INVALID':
      'A component is not valid for this app template or is not known. Check the components and try again.',
  'INVALID_ABI': 'This APK type is not supported. Choose another one.',
  'APP_FIREBASE_REGISTRATION_FAILED':
      'The app could not be registered in Firebase, so the build did not start. The problem is on the server, not yours.',
};

/// A user-presentable reason an apps action failed, in the dashboard's
/// language. Known backend codes and statuses get a specific message; any
/// other English or empty backend text is never shown raw. A request that
/// never reached the server is the only thing called "could not connect";
/// every other failure names the reason the server gave.
String friendlyApiMessage(Object e) {
  if (e is! ApiException) {
    // Something broke on our side (a parse, a null, a bug): not the network.
    return _pick(
      'حدث خطأ غير متوقع. جرّب مجددًا، وإذا تكرر أرسل لي هذه الرسالة.',
      'Something unexpected broke. Try again, and send me this message if it keeps happening.',
    );
  }

  if (e.statusCode == null) {
    // The transport layer says so in its own words when the request never
    // got an answer (no connection, CORS, DNS, timeout). Anything else with
    // no status came from our side and must not be blamed on the network.
    if (e.message.contains('تعذّر الاتصال') ||
        e.message.contains('could not reach the server')) {
      return _pick(
        'تعذّر الاتصال بالسيرفر. جرّب مرة أخرى.',
        'We could not reach the server. Try again.',
      );
    }
    final arabic = RegExp(r'[\u0600-\u06FF]').hasMatch(e.message);
    final english = !arabic;
    if (AppMoney.language.isArabic) {
      return arabic ? e.message : 'حصل خطأ. جرّب مرة أخرى.';
    }
    // An English dashboard keeps an English line it already has.
    return english && e.message.trim().isNotEmpty
        ? e.message
        : 'Something went wrong. Try again.';
  }
  final byKnown = (AppMoney.language.isArabic
      ? _friendlyByCodeAr
      : _friendlyByCodeEn)[e.code];
  if (byKnown != null) return byKnown;
  switch (e.statusCode) {
    case 401:
      return _pick(
        'انتهت جلستك. سجّل دخولك من جديد.',
        'Your session ended. Sign in again.',
      );
    case 403:
      return _pick('غير مسموح لك بهذا الإجراء.', 'You are not allowed to do this.');
    case 404:
      return _pick(
        'لا نجد المطلوب. حدّث الصفحة وجرّب مجددًا.',
        'We cannot find what you asked for. Refresh the page and try again.',
      );
    case 409:
      return _pick(
        'هذا الإجراء غير متاح الآن. جرّب بعد قليل.',
        'This action is not available right now. Try again shortly.',
      );
    case 410:
      return _pick(
        'صفحتك قديمة. حدّث الصفحة وجرّب مجددًا.',
        'Your page is out of date. Refresh it and try again.',
      );
    case 429:
      return _pick(
        'طلبات كثيرة. انتظر قليلًا وجرّب مجددًا.',
        'Too many requests. Wait a moment and try again.',
      );
    case final int c when c >= 500:
      return _pick(
        'لدى السيرفر مشكلة مؤقتة. جرّب بعد قليل.',
        'The server has a temporary problem. Try again shortly.',
      );
  }
  // A 400/422 and anything unmapped: the server said why, so say it.
  final hasArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(e.message);
  if (AppMoney.language.isArabic) {
    if (hasArabic) return e.message;
  } else if (e.message.trim().isNotEmpty && !hasArabic) {
    return e.message;
  }
  if (e.code != null) {
    // The code is the part a customer can quote back: the server's English
    // text never reaches the screen (backend_error_messages_test).
    return _pick(
      'رفض السيرفر الطلب (${e.code}). جرّب مجددًا، وإذا تكرر أرسل هذا الكود.',
      'The server refused the request (${e.code}). Try again, and send this code if it keeps happening.',
    );
  }
  return _pick(
    'رفض السيرفر الطلب (${e.statusCode}). جرّب مجددًا.',
    'The server refused the request (${e.statusCode}). Try again.',
  );
}

class AppsFailure implements Exception {
  const AppsFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// A signing key the server handed over, plus whether this platform could put
/// the file on disk. The passwords inside [file] are shown once either way.
class KeystoreDownload {
  const KeystoreDownload(this.file, {required this.saved});

  final KeystoreFile file;
  final bool saved;
}
