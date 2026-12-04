import 'package:app_core/app_core.dart';

import '../../domain/entities/app_notification.dart';
import '../../domain/entities/push_device.dart';
import '../../domain/repositories/notifications_repository.dart';

/// In-memory repository for previews, previews and tests.
///
/// Seeds a small Arabic inbox per user (matching the design's sample
/// content) so the app shows a realistic screen; read state persists in
/// [store] when provided.
final class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({
    Duration latency = const Duration(milliseconds: 300),
    KeyValueStore? store,
    DateTime Function()? clock,
  }) : _latency = latency,
       _store = store,
       _clock = clock ?? DateTime.now {
    _restore();
  }

  static const String _storeKey = 'feature_notifications.read_ids.v1';

  final Duration _latency;
  final KeyValueStore? _store;
  final DateTime Function() _clock;

  /// Ids the user marked read, restored across restarts.
  final Set<String> _readIds = {};

  /// Entries created in this session, newest first, shown above the seed.
  final List<AppNotification> _sent = [];

  /// Devices registered in this session, keyed by token fingerprint. The
  /// fake backend sends nothing, so `sender` stays `log`.
  final Map<String, PushDevice> _devices = {};

  /// A zero latency stays on microtasks only, so widget tests (which run
  /// on a FakeAsync zone where timers never fire by themselves) can use
  /// `latency: Duration.zero` without hanging.
  Future<void> _simulateLatency() {
    if (_latency == Duration.zero) return Future<void>.value();
    return Future<void>.delayed(_latency);
  }

  void _restore() {
    final raw = _store?.read(_storeKey);
    if (raw == null || raw.isEmpty) return;
    _readIds.addAll(raw.split(',').where((id) => id.isNotEmpty));
  }

  Future<void> _persist() async {
    await _store?.write(_storeKey, _readIds.join(','));
  }

  /// Sample content, built relative to the current day so the day grouping
  /// (today / yesterday) always renders. Times are display-only.
  List<AppNotification> _seed() {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    AppNotification entry(
      String id,
      String title,
      String body,
      DateTime day,
      int hour,
      int minute,
    ) => AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: DateTime(day.year, day.month, day.day, hour, minute),
      isRead: _readIds.contains(id),
    );
    return [
      entry(
        'seed-1',
        'طلبك بيتجهز دلوقتي',
        'مطعم الشرق قبل طلبك وبدأ التحضير - حوالي ٢٥ دقيقة',
        today,
        now.hour,
        (now.minute - 5).clamp(0, 59),
      ),
      entry(
        'seed-2',
        'الطيار في الطريق إليك',
        'محمد استلم طلبك وهيوصل خلال ١٢ دقيقة تقريبًا',
        today,
        (now.hour - 1).clamp(0, 23),
        now.minute,
      ),
      entry(
        'seed-3',
        'طلبك اتسلّم',
        'بالهنا والشفا - قيّم تجربتك وساعدنا نحسّن',
        yesterday,
        21,
        12,
      ),
      entry(
        'seed-4',
        'عرض نهاية الأسبوع بدأ',
        'خصومات لحد ٤٠٪ على الوجبات العائلية',
        yesterday,
        12,
        0,
      ),
    ];
  }

  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async {
    await _simulateLatency();
    return [..._sent, ..._seed()];
  }

  @override
  Future<AppNotification> send(
    String userId, {
    required String title,
    required String body,
  }) async {
    await _simulateLatency();
    final entry = AppNotification(
      id: 'sent-${_sent.length + 1}',
      title: title,
      body: body,
      createdAt: _clock(),
      isRead: false,
    );
    _sent.insert(0, entry);
    return entry;
  }

  /// Twelve characters of a stable hash, mirroring the backend's
  /// fingerprint so a screen never handles the token itself.
  static String fingerprintOf(String token) {
    // 32-bit FNV-1a: the same hash must run on the VM and in dart2js, which
    // cannot represent 64-bit integer literals.
    var hash = 0x811c9dc5;
    for (final unit in token.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    final first = hash.toRadixString(16).padLeft(8, '0');
    final second = ((hash * 31 + 7) & 0xFFFF).toRadixString(16).padLeft(4, '0');
    return '$first$second';
  }

  @override
  Future<PushDevices> devices(String userId) async {
    await _simulateLatency();
    return PushDevices(devices: _devices.values.toList(), sender: 'log');
  }

  @override
  Future<PushDevice> registerDevice(
    String userId, {
    required String token,
    required String platform,
  }) async {
    await _simulateLatency();
    final device = PushDevice(
      platform: platform.toUpperCase(),
      tokenFingerprint: fingerprintOf(token),
      lastSeenAt: _clock(),
    );
    _devices[device.tokenFingerprint] = device;
    return device;
  }

  @override
  Future<PushDevices> removeDevice(
    String userId, {
    required String token,
    required String platform,
  }) async {
    await _simulateLatency();
    _devices.remove(fingerprintOf(token));
    return PushDevices(devices: _devices.values.toList(), sender: 'log');
  }

  @override
  Future<List<AppNotification>> markAllRead(String userId) async {
    await _simulateLatency();
    final items = [..._sent, ..._seed()];
    _readIds.addAll(items.map((item) => item.id));
    await _persist();
    return [for (final item in items) item.markRead()];
  }
}
