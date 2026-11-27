import 'package:app_core/app_core.dart';

import '../../domain/entities/app_notification.dart';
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
    return _seed();
  }

  @override
  Future<List<AppNotification>> markAllRead(String userId) async {
    await _simulateLatency();
    final items = _seed();
    _readIds.addAll(items.map((item) => item.id));
    await _persist();
    return [for (final item in items) item.markRead()];
  }
}
