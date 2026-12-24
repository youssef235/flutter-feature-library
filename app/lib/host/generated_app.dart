import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../connectors/connector.dart';
import '../design/theme/design_theme.dart';
import '../connectors/core_choice.g.dart';
import '../connectors/core_connector_base.dart' show PlainCoreConnector;
import '../connectors/connector_host.dart';
import '../connectors/connectors.g.dart';
import '../push/push_service.dart';
import '../preview_session.dart';
import '../shell/more_screen.dart';
import '../shell/preview_shell.dart';
import 'feature_hooks.g.dart';
import 'generated_config.dart';

/// Host of a generated store app: the registry's features, the connectors
/// whose `requires` are composed, and the store shell as the home screen.
/// It imports no builder code (D9).
class GeneratedApp extends StatefulWidget {
  const GeneratedApp({
    super.key,
    required this.eventBus,
    required this.features,
    required this.template,
    this.apiClient,
    this.restaurantId = '',
    this.restaurantName = '',
  });

  final EventBus eventBus;
  final List<FeatureModule> features;
  final HttpApiClient? apiClient;

  /// The build's template id. Its preset decides the tabs. There is no
  /// default: an unknown one throws (GeneratedConfig.tabsFor).
  final String template;

  /// The restaurant of a restaurant app (empty otherwise). Passed to the
  /// restaurant connector.
  final String restaurantId;
  final String restaurantName;

  @override
  State<GeneratedApp> createState() => _GeneratedAppState();
}

class _GeneratedAppState extends State<GeneratedApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;
  String? _sessionUserId;
  String _customerName = '';

  late final ConnectorHost _connectorHost = ConnectorHost(
    buildDataConnectors(
      ConnectorEnv(
        eventBus: widget.eventBus,
        features: widget.features,
        // A preview signs in as a customer of the app (an `au_` id) and never
        // runs the platform's own sign-in, so the id has to come from the
        // preview session too: without it the cart, favourites and orders had
        // no user, and «أضف للسلة» was dropped while the cart stayed empty.
        sessionUserId: () => PreviewSession.userId ?? _sessionUserId,
        navigator: () => _navigatorKey.currentState,
        customerName: () => _customerName,
        apiClient: widget.apiClient,
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
      ),
    ),
  );

  late final PlainCoreConnector _core;

  Set<String> get _ids => {for (final f in widget.features) f.id};

  /// A feature that links to the profile learns whether this app has one, so
  /// nothing is offered that goes nowhere.
  void _wireProfileAware() {
    final hasProfile = _ids.contains('profile');
    for (final f in widget.features.whereType<ProfileAwareFeature>()) {
      f.profileEnabled = hasProfile;
    }
  }

  T? _feature<T extends FeatureModule>() =>
      widget.features.whereType<T>().firstOrNull;

  @override
  void initState() {
    super.initState();
    _core = AppCoreConnector(
      eventBus: widget.eventBus,
      features: widget.features,
      apiClient: widget.apiClient,
      navigator: () => _navigatorKey.currentState,
      onSessionStarted: _onSessionStarted,
      onSessionEnding: () {
        _sessionUserId = null;
        _customerName = '';
        unawaited(PushService.instance.stop());
      },
      onSessionEnded: () => _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AuthFeature.loginRoute,
        (_) => false,
      ),
      onSettingsApplied: (mode, locale) => setState(() {
        _themeMode = mode;
        _locale = locale;
        // The Midnight tokens, not Flutter's ThemeMode, draw light and
        // dark. When theme_mode is composed it owns the choice; without
        // it the Settings picker has to set it.
        if (!hasThemeMode(widget.features)) {
          MidnightThemeConfig.light = switch (mode) {
            ThemeMode.light => true,
            ThemeMode.dark => false,
            ThemeMode.system =>
              WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                  Brightness.light,
          };
        }
      }),
      onLightChanged: (light) =>
          setState(() => MidnightThemeConfig.light = light),
    );
    if (_ids.containsAll(_core.requires)) _core.mount();
    // The restaurant menu's cart entry points are the host's job (rule 11:
    // the catalog draws the slots, the cart draws what goes in them). Without
    // this a generated restaurant app ships a cart screen that nothing opens:
    // no pinned bar and no header button, while the platform preview had both.
    wireMenuCart(
      widget.features,
      open: (route) => _navigatorKey.currentState?.pushNamed(route),
    );
    // The pharmacy's order card: «ارفع صورة الروشتة» opens the upload screen
    // here, because the navigator is the host's. A build without orders or
    // prescription gets a no-op.
    wireStorePrescription(
      widget.features,
      navigator: () => _navigatorKey.currentState,
    );
    _connectorHost.mountAll(_ids);
    // Apply the saved appearance choice now that its listener exists.
    announceThemeMode(widget.features);
    _wireProfileAware();
    // Keep the user signed in across restarts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _feature<AuthFeature>()?.restoreSavedSession();
    });
  }

  void _onSessionStarted(AuthSession session) {
    final uid = session.userId;
    _sessionUserId = uid;
    _customerName = session.displayName;
    final pushApi = widget.apiClient;
    final registrar = pushApi == null ? null : pushRegistrarFor(pushApi);
    if (registrar != null) PushService.instance.attach(registrar);
    unawaited(PushService.instance.start(uid));
    loadSessionFeatures(widget.features, uid);
    // Each mounted connector loads its data and its entry route (nothing
    // else asks for the store catalog, so the home tab spun forever).
    _connectorHost.sessionStarted(uid, _ids);
    _navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final featureRoutes = mergeFeatureRoutes(widget.features);
    // The tabs come first: a route the nav already draws must not come back
    // as a «المزيد» row (the same screen twice in one app is noise).
    final tabs = tabsWithRoutes(
      GeneratedConfig.tabsFor(widget.template),
      featureRoutes.keys,
    );
    // Settings, notifications, coupons, favorites... have no tab of their
    // own: the "المزيد" tab is how the user reaches them.
    final routeMap = {
      ...featureRoutes,
      ...moreRoutes(
        featureRoutes,
        tabs: tabs.map((t) => t.route),
        // Without the profile feature there is no sign-out button, so the
        // More list carries one (only for an app that has sign-in at all).
        onSignOut: coreHasProfile || !_ids.contains('auth')
            ? null
            : _core.handleSignOutRequest,
      ),
    };
    // A template with no "المزيد" tab (the store) carries those destinations
    // under the account tab, so orders, settings and notifications never become
    // unreachable just because the nav lost a tab. With no profile screen there
    // is nothing to carry them, so the tab comes back instead.
    final presetHasMoreTab = GeneratedConfig.tabsFor(widget.template)
        .any((t) => t.route == moreRoute);
    final profileRoute = profileRouteId();
    final hasAccountTab =
        profileRoute != null && tabs.any((t) => t.route == profileRoute);
    setProfileFooter(
      presetHasMoreTab || !hasAccountTab
          ? null
          : (context) => MoreRows(
              entries: moreEntriesFor(
                routeMap.keys,
                tabs: tabs.map((t) => t.route),
              ),
            ),
    );
    if (!presetHasMoreTab && !hasAccountTab) {
      tabs.add(const PreviewTab('المزيد', Icons.grid_view_rounded, moreRoute));
    }
    return MaterialApp(
      title: GeneratedConfig.title,
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: PushService.instance.messengerKey,
      theme: designTheme(),
      darkTheme: DesignTheme.dark(),
      // The Material theme and the Midnight tokens must agree: the tokens
      // paint the backgrounds and text, the Material theme paints the cards
      // and dialogs. A "system" choice resolves to whichever token is live, so
      // the two never disagree.
      themeMode: _themeMode == ThemeMode.system
          ? (MidnightThemeConfig.light ? ThemeMode.light : ThemeMode.dark)
          : _themeMode,
      // Arabic is the app's language: without delegates and a supported
      // locale, Material's own words (the back button's label, pickers) stay
      // English inside an Arabic app.
      locale: _locale ?? const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      initialRoute: AuthFeature.loginRoute,
      routes: {
        ...routeMap,
        '/home': (_) => PreviewShell(tabs: tabs, builders: routeMap),
      },
    );
  }
}

/// Every feature's routes in one table, refusing two features that register
/// the same path.
///
/// A spread map would have let the last feature win silently, so an app that
/// composed two templates' features could lose a screen (or send the user to
/// the wrong one) with no error anywhere. Mixing is opt-in, and this is the
/// guard that makes it safe to look at: a collision stops the build's own test
/// run and the app in debug, naming both features.
Map<String, WidgetBuilder> mergeFeatureRoutes(List<FeatureModule> features) {
  final routes = <String, WidgetBuilder>{};
  final owner = <String, String>{};
  for (final feature in features) {
    feature.routes.forEach((path, builder) {
      final first = owner[path];
      if (first != null && first != feature.id) {
        throw StateError(
          'two features register the same route "$path": '
          '"$first" and "${feature.id}"',
        );
      }
      owner[path] = feature.id;
      routes[path] = builder;
    });
  }
  return routes;
}
