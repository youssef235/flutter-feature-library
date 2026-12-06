import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:material_ui/material_ui.dart';

import '../connectors/connector.dart';
import '../design/theme/design_theme.dart';
import '../connectors/core_choice.g.dart';
import '../connectors/core_connector_base.dart' show PlainCoreConnector;
import '../connectors/connector_host.dart';
import '../connectors/connectors.g.dart';
import '../push/push_service.dart';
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

  late final ConnectorHost _connectorHost = ConnectorHost(
    buildDataConnectors(
      ConnectorEnv(
        eventBus: widget.eventBus,
        features: widget.features,
        sessionUserId: () => _sessionUserId,
        navigator: () => _navigatorKey.currentState,
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
      ),
    ),
  );

  late final PlainCoreConnector _core;

  Set<String> get _ids => {for (final f in widget.features) f.id};

  T? _feature<T extends FeatureModule>() =>
      widget.features.whereType<T>().firstOrNull;

  @override
  void initState() {
    super.initState();
    // The store's payment step, wired exactly as the platform host wires it:
    // the cart announces a checkout with its total, the payment screen opens,
    // and the order is placed only after the payment completes (or straight
    // away when no payment feature is composed). Without this the tap on
    // تأكيد الطلب went to nobody, and the button looked dead in the built app.
    widget.eventBus.on<StoreCheckoutStarted>().listen((event) {
      final cart = widget.features.whereType<StoreCartFeature>().firstOrNull;
      final payment = widget.features
          .whereType<StorePaymentFeature>()
          .firstOrNull;
      final uid = _sessionUserId;
      if (cart == null) return;
      if (payment == null || uid == null || event.total <= 0) {
        unawaited(cart.cubit.confirmOrder());
        return;
      }
      payment.orderCreator = () async {
        // The order exists before the intent: the server reads the amount
        // from it. Cash on delivery carries its own label, a card pays now.
        cart.cubit.selectPayment(
          payment.cubit.state.choice == StorePaymentChoice.cashOnDelivery
              ? 'الدفع عند الاستلام'
              : 'card',
        );
        await cart.cubit.confirmOrder();
        return cart.cubit.state.lastOrder?.orderNumber;
      };
      payment.loadFor(uid, total: event.total);
      _navigatorKey.currentState?.pushNamed(StorePaymentFeature.homeRoute);
    });
    widget.eventBus.on<StorePaymentCompleted>().listen((event) {
      final cart = widget.features.whereType<StoreCartFeature>().firstOrNull;
      if (cart == null) return;
      // The method the user actually chose is the one the order carries.
      cart.cubit.selectPayment(event.methodLabel);
      unawaited(cart.cubit.confirmOrder());
      _navigatorKey.currentState?.popUntil(
        (route) => route.settings.name != StorePaymentFeature.homeRoute,
      );
    });
    final cartFeature = widget.features
        .whereType<StoreCartFeature>()
        .firstOrNull;
    final paymentsApi = widget.apiClient;
    if (cartFeature != null && paymentsApi != null) {
      final payments = SpringBootStorePaymentRepository(apiClient: paymentsApi);
      cartFeature.paymentMethodsLoader = () async {
        final uid = _sessionUserId;
        if (uid == null) return const <String>[];
        final methods = await payments.methods(uid);
        return [for (final m in methods) m.title];
      };
    }
    _core = AppCoreConnector(
      eventBus: widget.eventBus,
      features: widget.features,
      apiClient: widget.apiClient,
      navigator: () => _navigatorKey.currentState,
      onSessionStarted: _onSessionStarted,
      onSessionEnding: () {
        _sessionUserId = null;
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
    _connectorHost.mountAll(_ids);
    // Apply the saved appearance choice now that its listener exists.
    announceThemeMode(widget.features);
    // Keep the user signed in across restarts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _feature<AuthFeature>()?.restoreSavedSession();
    });
  }

  void _onSessionStarted(AuthSession session) {
    final uid = session.userId;
    _sessionUserId = uid;
    final pushApi = widget.apiClient;
    if (pushApi != null) {
      PushService.instance.attach(
        SpringBootNotificationsRepository(apiClient: pushApi),
      );
    }
    unawaited(PushService.instance.start(uid));
    loadSessionFeatures(widget.features, uid);
    // Each mounted connector loads its data and its entry route (nothing
    // else asks for the store catalog, so the home tab spun forever).
    _connectorHost.sessionStarted(uid, _ids);
    _navigatorKey.currentState?.pushNamedAndRemoveUntil('/home', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final featureRoutes = <String, WidgetBuilder>{
      for (final feature in widget.features) ...feature.routes,
    };
    // Settings, notifications, coupons, favorites... have no tab of their
    // own: the "المزيد" tab is how the user reaches them.
    final routeMap = {
      ...featureRoutes,
      ...moreRoutes(
        featureRoutes,
        // Without the profile feature there is no sign-out button, so the
        // More list carries one (only for an app that has sign-in at all).
        onSignOut: coreHasProfile || !_ids.contains('auth')
            ? null
            : _core.handleSignOutRequest,
      ),
    };
    final tabs = tabsWithRoutes(
      GeneratedConfig.tabsFor(widget.template),
      routeMap.keys,
    );
    // A template with no "المزيد" tab (the store) carries those destinations
    // under the account tab, so orders, settings and notifications never become
    // unreachable just because the nav lost a tab. With no profile screen there
    // is nothing to carry them, so the tab comes back instead.
    final presetHasMoreTab = GeneratedConfig.tabsFor(widget.template)
        .any((t) => t.route == moreRoute);
    final hasAccountTab = tabs.any(
      (t) => t.route == ProfileFeature.profileRoute,
    );
    ProfileFeature.footerBuilder = presetHasMoreTab || !hasAccountTab
        ? null
        : (context) => MoreRows(entries: moreEntriesFor(routeMap.keys));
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
      locale: _locale,
      initialRoute: AuthFeature.loginRoute,
      routes: {
        ...routeMap,
        '/home': (_) => PreviewShell(tabs: tabs, builders: routeMap),
      },
    );
  }
}
