import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/core_connector.dart';
import 'package:banna_app/connectors/core_connector_base.dart';
import 'package:banna_app/push/push_service.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _session = AuthSession(
  userId: 'u1',
  email: 'a@b.c',
  displayName: 'A',
  token: 'tok-1',
);

void main() {
  late EventBus bus;
  late HttpApiClient api;
  late List<FeatureModule> features;
  late List<String> log;

  CoreConnector build({List<FeatureModule>? only}) => CoreConnector(
    eventBus: bus,
    features: only ?? features,
    apiClient: api,
    navigator: () => null,
    onSessionStarted: (s) => log.add('started ${s.userId}'),
    onSessionEnding: () => log.add('ending'),
    onSessionEnded: () => log.add('ended'),
    onSettingsApplied: (m, l) =>
        log.add('settings ${m.name} ${l.languageCode}'),
    onLightChanged: (light) => log.add('light $light'),
  );

  setUp(() {
    bus = EventBus();
    api = HttpApiClient(baseUrl: 'http://localhost:1');
    final ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    features = [AuthFeature()..init(ctx), ProfileFeature()..init(ctx)];
    log = [];
  });

  test(
    'stamps the bearer token on sign-in and clears it on sign-out',
    () async {
      build().mount();
      bus.emit(const UserSignedIn(_session));
      await Future<void>.delayed(Duration.zero);
      expect(api.bearerToken, 'tok-1');
      expect(log, ['started u1']);
      bus.emit(const UserSignedOut());
      await Future<void>.delayed(Duration.zero);
      expect(api.bearerToken, isNull);
      expect(log, ['started u1', 'ending', 'ended']);
    },
  );

  test('settings and theme events reach the host callbacks', () async {
    build().mount();
    bus.emit(
      const SettingsUpdated(
        UserSettings(
          userId: 'u1',
          themeMode: AppThemeMode.dark,
          language: 'ar',
          notificationsEnabled: true,
        ),
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(log, ['settings dark ar']);
  });

  test('works with no profile or auth feature mounted', () async {
    build(only: const []).mount();
    bus.emit(const UserSignedIn(_session));
    bus.emit(const ProfileSignOutRequested());
    bus.emit(const UserSignedOut());
    await Future<void>.delayed(Duration.zero);
    expect(log, ['started u1', 'ending', 'ended']);
  });

  test('a 401 hook is installed for the session-expired sign-out', () {
    expect(api.onSessionExpired, isNull);
    build().mount();
    expect(api.onSessionExpired, isNotNull);
  });

  test('sign-out order: bearer cleared, ids cleared, profile reset, then nav', () async {
    final order = <String>[];
    final profile = ProfileFeature()
      ..init(FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore()));
    CoreConnector(
      eventBus: bus,
      features: [profile],
      apiClient: api,
      navigator: () => null,
      onSessionStarted: (_) {},
      onSessionEnding: () => order.add(
        'ending bearer=${api.bearerToken} profile=${profile.cubit.state.status.name}',
      ),
      onSessionEnded: () =>
          order.add('ended profile=${profile.cubit.state.status.name}'),
      onSettingsApplied: (_, _) {},
      onLightChanged: (_) {},
    ).mount();
    bus.emit(const UserSignedIn(_session));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(profile.cubit.state.status, ProfileStatus.ready);
    bus.emit(const UserSignedOut());
    await Future<void>.delayed(Duration.zero);
    expect(order, [
      'ending bearer=null profile=ready',
      'ended profile=initial',
    ]);
  });

  testWidgets('a sign-out asked for inside the preview explains itself', (
    tester,
  ) async {
    // The preview's tabs are the first route, so the tap used to change
    // nothing at all: a button that looks dead. It now says why.
    final connector = CoreConnector(
      embedded: true,
      eventBus: bus,
      features: features,
      apiClient: api,
      navigator: () => null,
      onSessionStarted: (_) {},
      onSessionEnding: () {},
      onSessionEnded: () {},
      onSettingsApplied: (_, _) {},
      onLightChanged: (_) {},
    );
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: PushService.instance.messengerKey,
        home: const Scaffold(body: SizedBox.shrink()),
      ),
    );
    connector.handleSignOutRequest();
    await tester.pump();
    expect(find.text(signOutInPreviewMessage), findsOneWidget);
  });
}
