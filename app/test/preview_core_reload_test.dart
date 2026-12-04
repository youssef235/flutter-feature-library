import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:banna_app/preview_session.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter_test/flutter_test.dart';

final class _SettingsRepo implements SettingsRepository {
  final loaded = <String>[];
  @override
  Future<UserSettings> getSettings(String userId) async {
    loaded.add(userId);
    return UserSettings.defaults(userId);
  }

  @override
  Future<UserSettings> saveSettings(UserSettings settings) async => settings;
}

final class _NotificationsRepo implements NotificationsRepository {
  final loaded = <String>[];
  @override
  Future<List<AppNotification>> fetchNotifications(String userId) async {
    loaded.add(userId);
    return const [];
  }

  @override
  Future<List<AppNotification>> markAllRead(String userId) async => const [];

  @override
  Future<AppNotification> send(
    String userId, {
    required String title,
    required String body,
  }) async => AppNotification(
    id: 'n-sent',
    title: title,
    body: body,
    createdAt: DateTime.utc(2026, 12, 4),
    isRead: false,
  );

  @override
  Future<PushDevices> devices(String userId) async =>
      const PushDevices.none();

  @override
  Future<PushDevice> registerDevice(
    String userId, {
    required String token,
    required String platform,
  }) async => PushDevice(
    platform: platform.toUpperCase(),
    tokenFingerprint: '000000000000',
    lastSeenAt: DateTime.utc(2026, 12, 4),
  );

  @override
  Future<PushDevices> removeDevice(
    String userId, {
    required String token,
    required String platform,
  }) async => const PushDevices.none();
}

/// Full path: the owner signs in, a preview opens (au_ token), the preview
/// closes. Settings and notifications must be loaded with the au_ id while
/// the preview is open (an owner-id PUT under the au_ token is a 403) and
/// with the owner's id again afterwards.
void main() {
  testWidgets('opening a preview reloads settings and notifications with the '
      'au_ id, closing it restores the owner id', (tester) async {
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final settings = _SettingsRepo();
    final notifications = _NotificationsRepo();
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      SettingsFeature(repository: settings)..init(context),
      NotificationsFeature(repository: notifications)..init(context),
    ];
    final api = HttpApiClient(baseUrl: 'https://x.test');
    await tester.pumpWidget(
      BannaApp(eventBus: eventBus, features: features, apiClient: api),
    );
    await tester.pumpAndSettle();

    eventBus.emit(
      const UserSignedIn(
        AuthSession(
          userId: 'owner-1',
          email: 'o@x.test',
          displayName: 'Owner',
          token: 'owner-token',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(settings.loaded, ['owner-1']);
    expect(notifications.loaded, ['owner-1']);

    PreviewSession.debugUserId = 'au_preview';
    addTearDown(() {
      PreviewSession.debugUserId = null;
      PreviewSession.debugFetchToken = null;
    });
    await PreviewSession.run(
      api: api,
      appId: 'tpl-store',
      fetchToken: (_) async => 'au-token',
      open: () async {
        await tester.pump(const Duration(milliseconds: 100));
        expect(api.bearerToken, 'au-token');
        expect(settings.loaded.last, 'au_preview');
        expect(notifications.loaded.last, 'au_preview');
      },
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(settings.loaded.last, 'owner-1');
    expect(notifications.loaded.last, 'owner-1');
    expect(api.bearerToken, 'owner-token');
  });
}
