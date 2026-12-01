import 'apps_api.dart';
import 'api_base.dart';
import 'apps_store.dart';
import 'feature_groups.dart';
import 'version_guard.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_coupons/feature_coupons.dart';
import 'package:feature_loyalty/feature_loyalty.dart';
import 'package:feature_store_catalog/feature_store_catalog.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_coupons/feature_store_coupons.dart';
import 'package:feature_store_favorites/feature_store_favorites.dart';
import 'package:feature_store_support/feature_store_support.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:feature_booking_rating/feature_booking_rating.dart';
import 'package:feature_booking_branches/feature_booking_branches.dart';
import 'package:feature_booking_chat/feature_booking_chat.dart';
import 'package:feature_booking_search/feature_booking_search.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:feature_support/feature_support.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_rating/feature_rating.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'components_screen.dart';
import 'preview_session.dart';
import 'shell/more_screen.dart';
import 'shell/preview_shell.dart';
import 'shell/inline_preview.dart';
import 'shell/embed_host.dart';
import 'shell/embed_route.dart';
import 'build_config.dart';
import 'connectors/core_connector.dart';
import 'connectors/connector.dart';
import 'connectors/connector_host.dart';
import 'connectors/connectors.g.dart';
import 'home_screen.dart';

/// Backend base URL, injected at build time:
/// `flutter build web --dart-define API_BASE_URL=https://host`.
/// Empty means the app runs against the in-memory fake repository.
const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Host app: proves the features compose.
///
/// Everything below is host code - it owns the event bus, storage and
/// navigation, and wires feature modules together without any feature
/// importing another feature.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The preview embedded in the platform is this same app loaded in an
  // iframe at `/#/preview-embed/tpl-<template>`. It never reads the owner's
  // saved state: no stored session, in-memory storage, its own client.
  final embed = EmbedRoute.parse(Uri.base);
  if (embed != null && !embed.isValid) {
    runApp(const EmbedRejectedApp());
    return;
  }
  BuildConfig.applyTheme();
  if (embed != null) {
    BuildConfig.applyEmbedTheme(
      AppTemplate.all.firstWhere((t) => t.id == embed.templateId).colorValue,
    );
  }
  final preferences = embed == null
      ? await SharedPreferences.getInstance()
      : null;

  final eventBus = EventBus();
  // One shared client per host: features never build their own, and the
  // host stamps the signed-in user's bearer token on it (see below).
  // The embedded preview talks to the backend only when its template needs a
  // session of its own (the store); the others show the template's sample
  // data and never call the backend with anyone's token.
  final embedNeedsApi =
      embed != null && PreviewSession.needsSession(embed.templateId!);
  final apiClient = _apiBaseUrl.isEmpty || (embed != null && !embedNeedsApi)
      ? null
      : HttpApiClient(baseUrl: apiBaseWithVersion(_apiBaseUrl));
  if (apiClient != null && embed == null) {
    AppsStore.instance.api = HttpAppsApi(apiClient);
  }
  PreviewSession.client = apiClient;
  final context = FeatureContext(
    eventBus: eventBus,
    storage: preferences == null
        ? InMemoryKeyValueStore()
        : SharedPreferencesStore(preferences),
    apiClient: apiClient,
  );

  final bookingFlow = BookingFlowFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingFlowRepository(apiClient: apiClient),
  )..init(context);
  final myBookings = MyBookingsFeature(
    repository: apiClient == null
        ? null
        : SpringBootMyBookingsRepository(apiClient: apiClient),
  )..init(context);
  final bookingReminders = BookingRemindersFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingRemindersRepository(apiClient: apiClient),
  )..init(context);
  final bookingRating = BookingRatingFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingRatingRepository(apiClient: apiClient),
  )..init(context);
  final bookingSearch = BookingSearchFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingSearchRepository(apiClient: apiClient),
  )..init(context);
  final bookingBranches = BookingBranchesFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingBranchesRepository(apiClient: apiClient),
  )..init(context);
  final bookingChat = BookingChatFeature(
    repository: apiClient == null
        ? null
        : SpringBootBookingChatRepository(apiClient: apiClient),
  )..init(context);
  final features = <FeatureModule>[
    AuthFeature(
      config: AuthConfig(
        socialLogin: !BuildConfig.isGenerated,
        appName: BuildConfig.isGenerated && BuildConfig.appName.isNotEmpty
            ? BuildConfig.appName
            : null,
      ),
      repository: apiClient == null
          ? null
          : SpringBootAuthRepository(
              apiClient: apiClient,
              basePath: BuildConfig.authBasePath,
            ),
    )..init(context),
    ProfileFeature(
      repository: apiClient == null
          ? null
          : SpringBootProfileRepository(apiClient: apiClient),
    )..init(context),
    SettingsFeature(
      repository: apiClient == null
          ? null
          : SpringBootSettingsRepository(apiClient: apiClient),
    )..init(context),
    NotificationsFeature(
      repository: apiClient == null
          ? null
          : SpringBootNotificationsRepository(apiClient: apiClient),
    )..init(context),
    ThemeModeFeature(
      config: ThemeModeConfig(
        defaultMode: BuildConfig.isGenerated && BuildConfig.darkByDefault
            ? AppearanceMode.dark
            : AppearanceMode.light,
      ),
    )..init(context),
    CatalogFeature(
      repository: apiClient == null
          ? null
          : SpringBootCatalogRepository(apiClient: apiClient),
    )..init(context),
    CartFeature(
      repository: apiClient == null
          ? null
          : SpringBootCartRepository(apiClient: apiClient),
    )..init(context),
    OrdersFeature(
      repository: apiClient == null
          ? null
          : SpringBootOrdersRepository(apiClient: apiClient),
      changeAddressRoute: AddressesFeature.addressesRoute,
    )..init(context),
    FavoritesFeature(
      repository: apiClient == null
          ? null
          : SpringBootFavoritesRepository(apiClient: apiClient),
    )..init(context),
    RatingFeature(
      repository: apiClient == null
          ? null
          : SpringBootRatingsRepository(apiClient: apiClient),
    )..init(context),
    AddressesFeature(
      repository: apiClient == null
          ? null
          : SpringBootAddressesRepository(apiClient: apiClient),
    )..init(context),
    CouponsFeature(
      repository: apiClient == null
          ? null
          : SpringBootCouponsRepository(apiClient: apiClient),
    )..init(context),
    LoyaltyFeature(
      repository: apiClient == null
          ? null
          : SpringBootLoyaltyRepository(apiClient: apiClient),
    )..init(context),
    SupportFeature(
      repository: apiClient == null
          ? null
          : SpringBootSupportRepository(apiClient: apiClient),
    )..init(context),
    StoreCatalogFeature(
      cartRoute: StoreCartFeature.homeRoute,
      repository: apiClient == null
          ? null
          : SpringBootStoreCatalogRepository(apiClient: apiClient),
    )..init(context),
    StoreCartFeature(
      repository: apiClient == null
          ? null
          : SpringBootStoreCartRepository(apiClient: apiClient),
    )..init(context),
    StorePaymentFeature(
      repository: apiClient == null
          ? null
          : SpringBootStorePaymentRepository(apiClient: apiClient),
    )..init(context),
    StoreOrdersFeature(
      repository: apiClient == null
          ? null
          : SpringBootStoreOrdersRepository(apiClient: apiClient),
    )..init(context),
    StoreFavoritesFeature(
      repository: apiClient == null
          ? null
          : SpringBootStoreFavoritesRepository(apiClient: apiClient),
    )..init(context),
    StoreCouponsFeature(
      repository: apiClient == null
          ? null
          : SpringBootStoreCouponsRepository(apiClient: apiClient),
    )..init(context),
    StoreSupportFeature(
      repository: apiClient == null
          ? null
          : SpringBootStoreSupportRepository(apiClient: apiClient),
    )..init(context),
    BookingCatalogFeature(
      repository: apiClient == null
          ? null
          : SpringBootBookingCatalogRepository(apiClient: apiClient),
    )..init(context),
    bookingFlow,
    myBookings,
    bookingReminders,
    bookingRating,
    bookingSearch,
    bookingBranches,
    bookingChat,
  ];

  // Host wiring (rule 11): the loaded upcoming bookings feed the
  // reminders screen; reminder settings load with the app.
  eventBus.on<MyBookingsLoaded>().listen((event) {
    bookingReminders.cubit.setUpcoming([
      for (final u in event.upcoming)
        UpcomingReminder(title: u.title, whenLabel: u.whenLabel),
    ]);
  });

  // Host wiring (rule 11): a confirmed booking refreshes حجوزاتي.
  eventBus.on<BookingConfirmed>().listen((_) {
    myBookings.loadFor(myBookings.userId);
  });

  // Host wiring (rule 11): a moved booking refreshes حجوزاتي (the open
  // detail follows the fresh list).
  eventBus.on<BookingRescheduled>().listen((_) {
    myBookings.loadFor(myBookings.userId);
  });

  // Host wiring (rule 11): the catalog's اختار الموعد request starts
  // the flow over the bus; the two features never import each other.
  // Specialist, venue and duration come from the design's b2 package.
  eventBus.on<BookingSlotSelectionRequested>().listen((event) {
    bookingFlow.startFlow(
      serviceId: event.serviceId,
      packageName: event.packageName,
      specialistName: event.specialistName ?? 'أي أخصائي متاح',
      venueName: event.venueName,
      durationMin: event.durationMin,
      priceEgp: event.priceEgp,
    );
  });

  runApp(
    BannaApp(
      eventBus: eventBus,
      features: features,
      apiClient: apiClient,
      embed: embed,
    ),
  );
}

/// Key-value storage backed by the device's persistent preferences, so sample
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

/// The user id a lazy-loaded group fetches with. During a preview the HTTP
/// client carries the au_ preview token, so every group (store, and core:
/// settings, notifications, profile) loads with that au_ id, not the Owner's.
String? groupUserId(
  String group,
  String? previewUserId,
  String? sessionUserId,
) => previewUserId ?? sessionUserId;

class BannaApp extends StatefulWidget {
  const BannaApp({
    super.key,
    required this.eventBus,
    required this.features,
    this.apiClient,
    this.embed,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;
  final HttpApiClient? apiClient;

  /// Set when this page is the embedded preview (an iframe of the platform).
  final EmbedRoute? embed;

  @override
  State<BannaApp> createState() => _BannaAppState();
}

String _arDigits(Object n) => n.toString().split('').map((c) {
  final i = int.tryParse(c);
  return i == null ? c : '٠١٢٣٤٥٦٧٨٩'[i];
}).join();

class _BannaAppState extends State<BannaApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  SettingsFeature? get _settingsFeature =>
      widget.features.whereType<SettingsFeature>().firstOrNull;

  NotificationsFeature? get _notificationsFeature =>
      widget.features.whereType<NotificationsFeature>().firstOrNull;

  CatalogFeature? get _catalogFeature =>
      widget.features.whereType<CatalogFeature>().firstOrNull;

  Widget _buildCartBar(BuildContext context) {
    final cubit = _cartFeature?.cubit;
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<CartCubit, CartState>(
      bloc: cubit,
      builder: (context, state) {
        final count = state.cart.entries.fold<int>(
          0,
          (sum, e) => sum + e.quantity,
        );
        if (count == 0) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: GestureDetector(
              onTap: () =>
                  _navigatorKey.currentState?.pushNamed(CartFeature.cartRoute),
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: MidnightTint.amber.acc,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Text(
                      'عرض السلة — ${_arDigits(count)} ${count == 1 ? 'صنف' : 'أصناف'}',
                      style: TextStyle(
                        color: MidnightTint.amber.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_arDigits(state.cart.total.round())} ج',
                      style: TextStyle(
                        color: MidnightTint.amber.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  CartFeature? get _cartFeature =>
      widget.features.whereType<CartFeature>().firstOrNull;

  OrdersFeature? get _ordersFeature =>
      widget.features.whereType<OrdersFeature>().firstOrNull;

  FavoritesFeature? get _favoritesFeature =>
      widget.features.whereType<FavoritesFeature>().firstOrNull;

  RatingFeature? get _ratingFeature =>
      widget.features.whereType<RatingFeature>().firstOrNull;

  AddressesFeature? get _addressesFeature =>
      widget.features.whereType<AddressesFeature>().firstOrNull;

  CouponsFeature? get _couponsFeature =>
      widget.features.whereType<CouponsFeature>().firstOrNull;

  LoyaltyFeature? get _loyaltyFeature =>
      widget.features.whereType<LoyaltyFeature>().firstOrNull;

  SupportFeature? get _supportFeature =>
      widget.features.whereType<SupportFeature>().firstOrNull;

  // The restaurant glue is wired inline below for this app, so the data
  // table's restaurant connector is left out (it is for generated apps).
  late final _connectorHost = ConnectorHost(
    withoutInlineGlue(
      buildDataConnectors(
        ConnectorEnv(
          eventBus: widget.eventBus,
          features: widget.features,
          // Inside a platform preview the store routes only accept the app user
          // (au_...) of the preview login, never the owner's platform id (403).
          sessionUserId: () => PreviewSession.userId ?? _sessionUserId,
        ),
      ),
    ),
  );

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _catalogFeature?.cartBarBuilder = _buildCartBar;
    // The catalog only emits the request; the host opens the wizard (the
    // flow is started by the listener in main()).
    widget.eventBus.on<BookingSlotSelectionRequested>().listen((_) {
      _navigatorKey.currentState?.pushNamed(BookingFlowFeature.homeRoute);
    });
    // إعادة جدولة in حجوزاتي: same calendar and slot screens, in
    // reschedule mode (rule 11: the two features never import each other).
    widget.eventBus.on<MyBookingRescheduleRequested>().listen((event) {
      widget.features
          .whereType<BookingFlowFeature>()
          .firstOrNull
          ?.startReschedule(
            bookingId: event.bookingId,
            serviceId: event.serviceId,
            packageName: event.packageName,
            specialistName: event.specialistName,
            venueName: event.venueName,
            durationMin: event.durationMin,
            priceEgp: event.priceEgp,
          );
      _navigatorKey.currentState?.pushNamed(BookingFlowFeature.homeRoute);
    });
    // Bookings home controls (tabs, avatar, search) -> the matching feature
    // route; the catalog only emits the request (rule 11).
    widget.eventBus.on<BookingNavRequested>().listen((event) {
      final route = switch (event.destination) {
        BookingNavDestination.myBookings => MyBookingsFeature.homeRoute,
        BookingNavDestination.profile => ProfileFeature.profileRoute,
        BookingNavDestination.search => BookingSearchFeature.homeRoute,
      };
      _navigatorKey.currentState?.pushNamed(route);
    });
    // قيّم on a past booking opens the rating screen for that booking.
    widget.eventBus.on<MyBookingRateRequested>().listen((event) {
      widget.features
          .whereType<BookingRatingFeature>()
          .firstOrNull
          ?.startReview(
            ReviewTarget(
              bookingId: event.bookingId,
              title: event.title,
              subtitle: event.subtitle,
            ),
          );
      _navigatorKey.currentState?.pushNamed(BookingRatingFeature.homeRoute);
    });
    widget.eventBus.on<BookingFlowFinished>().listen((_) {
      _navigatorKey.currentState?.popUntil(
        (route) =>
            route.isFirst ||
            (route.settings.name?.startsWith('/preview/') ?? false) ||
            route.settings.name == '/booking-home' ||
            route.settings.name == '/my-bookings',
      );
    });
    // Host-level routing driven by feature events: the auth feature never
    // knows what comes after login.
    // Registered last in initState (see restoreSavedSession below).
    CoreConnector(
      eventBus: widget.eventBus,
      features: widget.features,
      apiClient: widget.apiClient,
      navigator: () => _navigatorKey.currentState,
      embedded: widget.embed != null,
      onSessionStarted: (session) {
        // Everything else loads lazily, per template, the first time one of
        // its routes opens (see _ensureGroup): a cold start only pays for what
        // the user actually opens, which keeps shared-IP rate limits safe.
        final uid = session.userId;
        _sessionUserId = uid;
        _loadedGroups.clear();
        _ensureGroup('core');
        widget.features
                .whereType<BookingCatalogFeature>()
                .firstOrNull
                ?.userName
                .value =
            session.displayName;
        widget.features
            .whereType<BookingFlowFeature>()
            .firstOrNull
            ?.onUserSignedIn(uid);
        widget.features
            .whereType<BookingRatingFeature>()
            .firstOrNull
            ?.onUserSignedIn(uid);
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          '/home',
          (_) => false,
        );
      },
      onSessionEnding: () {
        _sessionUserId = null;
        _loadedGroups.clear();
      },
      onSessionEnded: () {
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AuthFeature.loginRoute,
          (_) => false,
        );
      },
      onSettingsApplied: (mode, locale) {
        setState(() {
          _themeMode = mode;
          _locale = locale;
        });
      },
      onLightChanged: (light) {
        setState(() => MidnightThemeConfig.light = light);
      },
    ).mount();
    _connectorHost.mountAll({for (final f in widget.features) f.id});
    // A preview login changes which user the store data belongs to: reload
    // the store group with the au_ id on open, forget it on exit.
    // The core group (settings, notifications) is per user too and was
    // loaded with the owner's id at sign-in: under the au_ token that PUT is
    // a 403, so it reloads with the au_ id on open and with the owner's id
    // again on exit.
    // The profile has no app-user id, so inside any preview it shows a
    // sample customer from memory: the owner's name, email and account are
    // never shown or edited there.
    PreviewSession.onPreviewOpened = () =>
        widget.features.whereType<ProfileFeature>().firstOrNull?.enterPreview(
          const UserIdentity(
            userId: 'preview-customer',
            email: 'preview@example.invalid',
            displayName: 'عميل المعاينة',
          ),
        );
    PreviewSession.onPreviewClosed = () =>
        widget.features.whereType<ProfileFeature>().firstOrNull?.exitPreview();
    PreviewSession.onUserChanged = () {
      // The groups of the presets whose preview signs in as an app user.
      final previewGroups = PreviewSession.appIds.keys;
      _loadedGroups
        ..removeAll(previewGroups)
        ..remove('core');
      if (PreviewSession.userId != null) previewGroups.forEach(_ensureGroup);
      _ensureGroup('core');
    };
    // Host-level forwarding: the cart never imports the catalog, so the
    // host maps DishAddedToCart onto the cart's incoming contract.
    widget.eventBus.on<DishAddedToCart>().listen((event) {
      _cartFeature?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        sizeLabel: event.sizeLabel,
        extraLabels: event.extraLabels,
        quantity: event.quantity,
        unitPrice: event.totalPrice / event.quantity,
      );
    });
    // Host-level forwarding: the orders feature never imports the cart,
    // so the host snapshots the cart state into the orders incoming
    // contract when checkout is requested.
    widget.eventBus.on<CheckoutRequested>().listen((event) {
      final cart = _cartFeature?.cubit.state.cart;
      if (cart == null || cart.isEmpty) return;
      _ordersFeature?.onCheckoutRequested(
        CheckoutCart(
          restaurantName: BuildConfig.restaurantName,
          lines: [
            for (final entry in cart.entries)
              OrderLine(
                itemName: entry.itemName,
                quantity: entry.quantity,
                customization: entry.customizationSummary.isEmpty
                    ? null
                    : entry.customizationSummary,
                unitPrice: entry.unitPrice,
              ),
          ],
          subtotal: cart.subtotal,
          couponCode: cart.coupon?.code,
          discount: cart.discount,
          serviceFee: cart.serviceFee,
        ),
      );
      _navigatorKey.currentState?.pushNamed(OrdersFeature.checkoutRoute);
    });
    // Host-level forwarding: favorites never imports the cart, so its
    // "أضف للسلة" event lands on the cart's incoming contract here.
    widget.eventBus.on<FavoriteAddToCartRequested>().listen((event) {
      _cartFeature?.onDishAdded(
        itemId: event.itemId,
        itemName: event.itemName,
        quantity: 1,
        unitPrice: event.unitPrice,
      );
    });
    // Host-level reaction: a placed order empties the cart and shows the
    // confirmation screen; neither feature imports the other.
    widget.eventBus.on<OrderPlaced>().listen((event) {
      _cartFeature?.cubit.clearAll();
      _navigatorKey.currentState?.pushNamed(OrdersFeature.confirmRoute);
    });
    // Host-level forwarding (rule 11): the user's default address becomes the
    // checkout's delivery address. Read from the addresses state so loads,
    // adds and deletes are all covered.
    final addressesCubit = _addressesFeature?.cubit;
    if (addressesCubit != null) {
      void forward(AddressesState st) {
        final d = st.defaultAddress;
        _ordersFeature?.onDeliveryAddressChanged(
          d == null ? null : '${d.label} — ${d.details}',
        );
      }

      forward(addressesCubit.state);
      addressesCubit.stream.listen(forward);
    }
    if (BuildConfig.isGenerated &&
        BuildConfig.enabledFeatures.contains('theme_mode')) {
      widget.features.whereType<ThemeModeFeature>().firstOrNull?.announce();
    }
    // Keep the user signed in across reloads: once every listener above is
    // registered and the navigator exists, restore the saved session.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.features
          .whereType<AuthFeature>()
          .firstOrNull
          ?.restoreSavedSession();
    });
  }

  String? _sessionUserId;
  final Set<String> _loadedGroups = <String>{};

  /// Which loader group a feature belongs to for lazy loading: its manifest
  /// `group` (features of category core load as `core`). A feature without a
  /// manifest entry throws; it is never treated as another group's.
  String _groupOf(String featureId) => loaderGroupOf(featureId);

  /// Loads one group's data for the signed-in user, once per session, the
  /// first time a route of that group opens. Catalog features load through
  /// the entry-route wrappers in _ensureLoadedRoutes.
  void _ensureGroup(String group) {
    final uid = groupUserId(group, PreviewSession.userId, _sessionUserId);
    if (uid == null || !_loadedGroups.add(group)) return;
    T? f<T extends FeatureModule>() =>
        widget.features.whereType<T>().firstOrNull;
    switch (group) {
      case 'core':
        _settingsFeature?.loadFor(uid);
        _notificationsFeature?.loadFor(uid);
      case 'restaurant':
        _cartFeature?.loadFor(uid);
        _ordersFeature?.loadFor(uid);
        _favoritesFeature?.loadFor(uid);
        _ratingFeature?.loadFor(uid);
        _addressesFeature?.loadFor(uid);
        _couponsFeature?.loadFor(uid);
        _loyaltyFeature?.loadFor(uid);
        _supportFeature?.loadFor(uid);
      case 'bookings':
        f<BookingBranchesFeature>()?.load();
        f<BookingChatFeature>()?.loadFor(uid);
        f<BookingRemindersFeature>()?.loadFor(uid);
        f<MyBookingsFeature>()?.loadFor(uid);
      case 'shared':
        break; // admin, theme mode: nothing to preload
      default:
        if (!_connectorHost.loadFor(group, uid)) {
          throw StateError('unknown loader group "$group"');
        }
    }
  }

  /// Previews can be opened from the dashboard at any time, so each catalog
  /// entry route (re)loads its data when it opens without content.
  Map<String, WidgetBuilder> _ensureLoadedRoutes() {
    final out = <String, WidgetBuilder>{};
    void wrap(FeatureModule? f, void Function() ensure) {
      if (f == null) return;
      final base = f.routes[f.initialRoute];
      if (base == null) return;
      out[f.initialRoute] = (context) {
        _ensureGroup(_groupOf(f.id));
        ensure();
        return base(context);
      };
    }

    final catalog = _catalogFeature;
    wrap(catalog, () {
      final s = catalog!.cubit.state.status;
      if ((s == CatalogStatus.initial || s == CatalogStatus.failure) &&
          BuildConfig.restaurantId.isNotEmpty) {
        catalog.loadRestaurant(BuildConfig.restaurantId);
      }
    });
    for (final h in _connectorHost.entryHooks) {
      wrap(featureById(widget.features, h.featureId), h.ensure);
    }
    final booking = widget.features
        .whereType<BookingCatalogFeature>()
        .firstOrNull;
    wrap(booking, () {
      final s = booking!.cubit.state.status;
      if (s != BookingCatalogStatus.ready) {
        booking.load();
      }
    });
    return out;
  }

  List<FeatureModule> get _enabled {
    final ids = BuildConfig.enabledFeatures;
    return widget.features.where((f) => ids.contains(f.id)).toList();
  }

  /// The embedded preview: the template's tabs as an app of its own, in the
  /// light template look, after its own session started (store only).
  Widget _embedApp(String id, Map<String, WidgetBuilder> routeMap) {
    final tabs = tabsWithRoutes(previewTabs[id]!, routeMap.keys);
    final shellRoute = '/preview/$id';
    final theme = Midnight.theme(MidnightTint.platform);
    final client = widget.apiClient;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigatorKey,
      theme: theme,
      darkTheme: theme,
      themeMode: ThemeMode.light,
      locale: _locale,
      initialRoute: shellRoute,
      onGenerateRoute: (settings) {
        final name = settings.name;
        // On web the browser URL (`/preview-embed/tpl-x`) is the first route
        // name, so it is the shell too.
        if (name == shellRoute ||
            (name != null && name.startsWith(EmbedRoute.prefix))) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => EmbedGate(
              start: () async {
                PreviewSession.onPreviewOpened?.call();
                final appId = PreviewSession.appIds[id];
                if (appId == null || client == null) return;
                await PreviewSession.start(api: client, appId: appId);
              },
              builder: (_) => PreviewShell(
                tabs: tabs,
                builders: routeMap,
                notice: previewDataNotice,
              ),
            ),
          );
        }
        final builder = name == null ? null : routeMap[name];
        if (builder == null) return null;
        return MaterialPageRoute<void>(settings: settings, builder: builder);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseRoutes = <String, WidgetBuilder>{
      for (final feature in widget.features)
        for (final e in feature.routes.entries)
          e.key: (context) {
            _ensureGroup(_groupOf(feature.id));
            return e.value(context);
          },
      ..._ensureLoadedRoutes(),
    };
    // The "المزيد" tab (settings, theme, notifications...) exists in the
    // preview exactly as in the generated app: same entries, same rule.
    final routeMap = {...baseRoutes, ...moreRoutes(baseRoutes)};
    // The wide details page shows the preview beside it, built exactly like
    // the framed full-page one.
    final embed = widget.embed;
    if (embed != null) return _embedApp(embed.templateId!, routeMap);
    return MaterialApp(
      title: BuildConfig.title,
      navigatorKey: _navigatorKey,
      theme: Midnight.theme(MidnightTint.platform),
      darkTheme: Midnight.theme(MidnightTint.platform),
      themeMode: _themeMode == ThemeMode.light ? ThemeMode.dark : _themeMode,
      locale: _locale,
      builder: (context, child) =>
          VersionGuard(child: child ?? const SizedBox.shrink()),
      initialRoute: AuthFeature.loginRoute,
      routes: {
        ...routeMap,
        // Deep link to a preview: the same iframe panel, on its own page.
        for (final e in previewTabs.entries)
          '/preview/${e.key}': (ctx) => EmbeddedPreviewPage(templateId: e.key),
        '/home': (_) => BuildConfig.isGenerated
            ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
            : HomeScreen(features: widget.features),
        '/components': (_) => BuildConfig.isGenerated
            ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
            : ComponentsScreen(features: widget.features),
      },
    );
  }
}
