import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_screen.dart';

/// Backend base URL, injected at build time:
/// `flutter build web --dart-define API_BASE_URL=https://host`.
/// Empty means the demo runs against the in-memory fake repository.
const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Demo host app: proves the features compose.
///
/// Everything below is host code - it owns the event bus, storage and
/// navigation, and wires feature modules together without any feature
/// importing another feature.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  final eventBus = EventBus();
  final context = FeatureContext(
    eventBus: eventBus,
    storage: SharedPreferencesStore(preferences),
  );

  final features = <FeatureModule>[
    AuthFeature(
      repository: _apiBaseUrl.isEmpty
          ? null
          : SpringBootAuthRepository(
              apiClient: HttpApiClient(baseUrl: _apiBaseUrl),
            ),
    )..init(context),
    ProfileFeature()..init(context),
    SettingsFeature()..init(context),
    NotificationsFeature()..init(context),
  ];

  runApp(DemoApp(eventBus: eventBus, features: features));
}

/// Key-value storage backed by the device's persistent preferences, so demo
/// data (like registered accounts) survives restarts and page reloads.
final class SharedPreferencesStore implements KeyValueStore {
  SharedPreferencesStore(this._preferences);

  final SharedPreferences _preferences;

  @override
  String? read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> delete(String key) => _preferences.remove(key);
}

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, required this.eventBus, required this.features});

  final EventBus eventBus;
  final List<FeatureModule> features;

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  ProfileFeature? get _profileFeature =>
      widget.features.whereType<ProfileFeature>().firstOrNull;

  SettingsFeature? get _settingsFeature =>
      widget.features.whereType<SettingsFeature>().firstOrNull;

  NotificationsFeature? get _notificationsFeature =>
      widget.features.whereType<NotificationsFeature>().firstOrNull;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    // Host-level routing driven by feature events: the auth feature never
    // knows what comes after login.
    widget.eventBus.on<UserSignedIn>().listen((event) {
      // Host-level forwarding: the profile feature never imports the auth
      // feature, so the host maps the session onto its incoming contract.
      _profileFeature?.onUserSignedIn(UserIdentity(
        userId: event.session.userId,
        email: event.session.email,
        displayName: event.session.displayName,
      ));
      _settingsFeature?.loadFor(event.session.userId);
      _notificationsFeature?.loadFor(event.session.userId);
      _navigatorKey.currentState
          ?.pushNamedAndRemoveUntil('/home', (_) => false);
    });
    widget.eventBus.on<UserSignedOut>().listen((event) {
      _profileFeature?.onUserSignedOut();
      _navigatorKey.currentState
          ?.pushNamedAndRemoveUntil(AuthFeature.loginRoute, (_) => false);
    });
    // Host-level application of preference changes: the settings feature
    // emits; the host applies theme and locale to the whole app.
    widget.eventBus.on<SettingsUpdated>().listen((event) {
      setState(() {
        _themeMode = switch (event.settings.themeMode) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
        };
        _locale = Locale(event.settings.language);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feature Library Demo',
      navigatorKey: _navigatorKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      locale: _locale,
      initialRoute: AuthFeature.loginRoute,
      routes: {
        for (final feature in widget.features) ...feature.routes,
        '/home': (_) => HomeScreen(features: widget.features),
      },
    );
  }
}
