import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  static const restaurant = AppTemplate(
    id: 'restaurant',
    title: 'مطعم وتوصيل',
    kind: 'مطعم وتوصيل',
    blurb: 'قائمة طعام، سلة، دفع، تتبّع الطلب، مفضلة وكوبونات.',
    screens: 26,
    colorValue: 0xFFFB923C,
    components: [
      'auth',
      'catalog',
      'cart',
      'orders',
      'favorites',
      'rating',
      'addresses',
      'coupons',
      'loyalty',
      'support',
    ],
    previewFeature: 'catalog',
  );

  static const store = AppTemplate(
    id: 'store',
    title: 'متجر إلكتروني',
    kind: 'متجر إلكتروني',
    blurb: 'كتالوج منتجات، سلة، دفع، طلبات وكوبونات ودعم.',
    screens: 24,
    colorValue: 0xFF8B5CF6,
    components: [
      'auth',
      'store_catalog',
      'store_cart',
      'store_payment',
      'store_orders',
      'store_favorites',
      'store_coupons',
      'store_support',
    ],
    previewFeature: 'store_catalog',
  );

  static const bookings = AppTemplate(
    id: 'bookings',
    title: 'حجوزات ومواعيد',
    kind: 'حجوزات ومواعيد',
    blurb: 'كتالوج خدمات، حجز بخطوات، تذكيرات، فروع ودردشة.',
    screens: 22,
    colorValue: 0xFF38BDF8,
    components: [
      'auth',
      'booking_catalog',
      'booking_flow',
      'my_bookings',
      'booking_reminders',
      'booking_rating',
      'booking_search',
      'booking_branches',
      'booking_chat',
    ],
    previewFeature: 'booking_catalog',
  );

  static const blank = AppTemplate(
    id: 'blank',
    title: 'تطبيق فارغ',
    kind: 'تطبيق مخصص',
    blurb: 'ابدأ بالحسابات والإشعارات وأضف المكوّنات اللي تحتاجها.',
    screens: 6,
    colorValue: 0xFF2DD4BF,
    components: ['auth', 'profile', 'settings', 'notifications'],
    previewFeature: 'auth',
  );

  static const all = [restaurant, store, bookings, blank];

  /// Platform basics every template may use.
  static const core = [
    'auth',
    'profile',
    'settings',
    'notifications',
    'theme_mode',
  ];

  /// Whether [featureId] belongs to this template. The blank template is
  /// the custom one and may use anything.
  bool allows(String featureId) =>
      id == 'blank' ||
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
    this.buildSeconds = 40,
    this.fixedReady = false,
  });

  final String id;
  String name;
  final String templateId;
  List<String> components;
  final int createdAt;
  final int buildSeconds;
  final bool fixedReady;

  AppTemplate get template => AppTemplate.byId(templateId);

  double progressAt(DateTime now) {
    if (fixedReady) return 1;
    final elapsed = now.millisecondsSinceEpoch - createdAt;
    return (elapsed / (buildSeconds * 1000)).clamp(0.0, 1.0);
  }

  bool isReady(DateTime now) => progressAt(now) >= 1;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'template': templateId,
    'components': components,
    'createdAt': createdAt,
    'buildSeconds': buildSeconds,
    'fixedReady': fixedReady,
  };

  factory AppProject.fromJson(Map<String, dynamic> j) => AppProject(
    id: j['id'] as String,
    name: j['name'] as String,
    templateId: j['template'] as String,
    components: List<String>.from(j['components'] as List),
    createdAt: j['createdAt'] as int,
    buildSeconds: (j['buildSeconds'] as int?) ?? 40,
    fixedReady: (j['fixedReady'] as bool?) ?? false,
  );
}

class ActivityEntry {
  const ActivityEntry(this.text, this.at, this.kind);

  final String text;
  final int at;

  /// ready | building | added
  final String kind;

  Map<String, dynamic> toJson() => {'t': text, 'a': at, 'k': kind};

  factory ActivityEntry.fromJson(Map<String, dynamic> j) =>
      ActivityEntry(j['t'] as String, j['a'] as int, j['k'] as String);
}

/// The signed-in user's apps, kept on this device. A backend module can
/// replace the storage later without touching the screens.
class AppsStore extends ChangeNotifier {
  AppsStore._();

  static final AppsStore instance = AppsStore._();

  /// For tests: a fresh store with no persistence.
  factory AppsStore.memory() => (AppsStore._().._persist = false);

  static const _keyBase = 'banna.apps.v2';
  String? _userId;
  String get _key => '$_keyBase.${_userId ?? 'anonymous'}';

  bool _persist = true;
  bool _loaded = false;
  final List<AppProject> _apps = [];
  final List<ActivityEntry> _activity = [];
  Timer? _ticker;
  int _lastReadyCount = -1;

  List<AppProject> get apps => List.unmodifiable(_apps);
  List<ActivityEntry> get activity => List.unmodifiable(_activity.reversed);
  bool get loaded => _loaded;

  AppProject? byId(String id) => _apps.where((a) => a.id == id).firstOrNull;

  int get readyCount {
    final now = DateTime.now();
    return _apps.where((a) => a.isReady(now)).length;
  }

  int get buildsCount => _apps.length;

  int get componentsUsed => _apps.expand((a) => a.components).toSet().length;

  /// Switches the store to [userId]'s own apps. A new account starts empty.
  void bindUser(String? userId) {
    if (_loaded && userId == _userId) return;
    if (userId == null && _userId == null && _loaded) return;
    _userId = userId;
    _loaded = false;
    _apps.clear();
    _activity.clear();
    _lastReadyCount = -1;
    Future.microtask(load);
  }

  Future<void> load() async {
    if (_loaded) return;
    if (_persist) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final raw = prefs.getString(_key);
        if (raw != null) {
          final j = jsonDecode(raw) as Map<String, dynamic>;
          _apps.addAll(
            (j['apps'] as List).map(
              (e) => AppProject.fromJson(e as Map<String, dynamic>),
            ),
          );
          _activity.addAll(
            (j['activity'] as List).map(
              (e) => ActivityEntry.fromJson(e as Map<String, dynamic>),
            ),
          );
        }
      } catch (_) {}
    }
    _loaded = true;
    _lastReadyCount = readyCount;
    _startTicker();
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      final ready = readyCount;
      final building = _apps.length - ready;
      if (ready != _lastReadyCount) {
        for (final a in _apps) {
          final done = a.isReady(DateTime.now());
          if (done &&
              !a.fixedReady &&
              !_activity.any(
                (e) => e.kind == 'ready' && e.text.contains('«${a.name}»'),
              )) {
            _activity.add(
              ActivityEntry(
                'جهزت مسودة «${a.name}» وهي جاهزة للمراجعة',
                DateTime.now().millisecondsSinceEpoch,
                'ready',
              ),
            );
          }
        }
        _lastReadyCount = ready;
        _save();
      }
      if (building > 0 || ready != _lastReadyCount) notifyListeners();
    });
  }

  AppProject create({
    required String name,
    required AppTemplate template,
    required List<String> components,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    // Two creates in the same millisecond must never share an id (rename and
    // delete act by id), so the id carries the current count of apps.
    var id = 'app-$now';
    var n = 1;
    while (byId(id) != null) {
      id = 'app-$now-${n++}';
    }
    final app = AppProject(
      id: id,
      name: name.trim(),
      templateId: template.id,
      components: List.of(components),
      createdAt: now,
    );
    _apps.add(app);
    _activity.add(
      ActivityEntry('بدأ تجهيز مسودة «${app.name}»', now, 'building'),
    );
    _save();
    notifyListeners();
    return app;
  }

  void setComponents(String id, List<String> components) {
    final app = byId(id);
    if (app == null) return;
    final added = components.where((c) => !app.components.contains(c)).length;
    app.components = List.of(components);
    if (added > 0) {
      _activity.add(
        ActivityEntry(
          'أُضيفت $added مكوّنات إلى «${app.name}»',
          DateTime.now().millisecondsSinceEpoch,
          'added',
        ),
      );
    }
    _save();
    notifyListeners();
  }

  void rename(String id, String name) {
    final app = byId(id);
    if (app == null || name.trim().isEmpty) return;
    app.name = name.trim();
    _save();
    notifyListeners();
  }

  void remove(String id) {
    _apps.removeWhere((a) => a.id == id);
    _save();
    notifyListeners();
  }

  Future<void> _save() async {
    if (!_persist) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode({
          'apps': _apps.map((a) => a.toJson()).toList(),
          'activity': _activity.map((e) => e.toJson()).toList(),
        }),
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
