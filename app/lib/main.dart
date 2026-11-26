import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

/// Demo host app: proves the features compose.
///
/// Everything below is host code - it owns the event bus, storage and
/// navigation, and wires feature modules together without any feature
/// importing another feature.
/// Backend base URL, injected at build time:
/// `flutter build web --dart-define API_BASE_URL=https://host`.
/// Empty means the demo runs against the in-memory fake repository.
const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

void main() {
  final eventBus = EventBus();
  final context = FeatureContext(
    eventBus: eventBus,
    storage: InMemoryKeyValueStore(),
  );

  final features = <FeatureModule>[
    AuthFeature(
      repository: _apiBaseUrl.isEmpty
          ? null
          : SpringBootAuthRepository(
              apiClient: HttpApiClient(baseUrl: _apiBaseUrl),
            ),
    )..init(context),
  ];

  runApp(DemoApp(eventBus: eventBus, features: features));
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

  @override
  void initState() {
    super.initState();
    // Host-level routing driven by feature events: the auth feature never
    // knows what comes after login.
    widget.eventBus.on<UserSignedIn>().listen((event) {
      _navigatorKey.currentState?.pushReplacementNamed('/home');
    });
    widget.eventBus.on<UserSignedOut>().listen((event) {
      _navigatorKey.currentState
          ?.pushNamedAndRemoveUntil(AuthFeature.loginRoute, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Feature Library Demo',
      navigatorKey: _navigatorKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      initialRoute: AuthFeature.loginRoute,
      routes: {
        for (final feature in widget.features) ...feature.routes,
        '/home': (_) => const HomeScreen(),
      },
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Demo Home')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Signed in. This screen is host-app code - it replaced the auth '
            'feature after UserSignedIn arrived on the shared event bus.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
