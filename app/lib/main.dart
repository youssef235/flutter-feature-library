import 'apps_api.dart';
import 'api_base.dart';
import 'apps_store.dart';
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
import 'preview_shell.dart';
import 'build_config.dart';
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
  BuildConfig.applyTheme();
  final preferences = await SharedPreferences.getInstance();

  final eventBus = EventBus();
  // One shared client per host: features never build their own, and the
  // host stamps the signed-in user's bearer token on it (see below).
  final apiClient = _apiBaseUrl.isEmpty
      ? null
      : HttpApiClient(baseUrl: apiBaseWithVersion(_apiBaseUrl));
  if (apiClient != null) AppsStore.instance.api = HttpAppsApi(apiClient);
  final context = FeatureContext(
    eventBus: eventBus,
    storage: SharedPreferencesStore(preferences),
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
          : SpringBootAuthRepository(apiClient: apiClient),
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
    BannaApp(eventBus: eventBus, features: features, apiClient: apiClient),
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

class BannaApp extends StatefulWidget {
  const BannaApp({
    super.key,
    required this.eventBus,
    required this.features,
    this.apiClient,
  });

  final EventBus eventBus;
  final List<FeatureModule> features;
  final HttpApiClient? apiClient;

  @override
  State<BannaApp> createState() => _BannaAppState();
}

String _arDigits(Object n) => n.toString().split('').map((c) {
  final i = int.tryParse(c);
  return i == null ? c : '٠١٢٣٤٥٦٧٨٩'[i];
}).join();

class _BannaAppState extends State<BannaApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  ProfileFeature? get _profileFeature =>
      widget.features.whereType<ProfileFeature>().firstOrNull;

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

  StoreCatalogFeature? get _storeCatalogFeature =>
      widget.features.whereType<StoreCatalogFeature>().firstOrNull;

  StoreCartFeature? get _storeCartFeature =>
      widget.features.whereType<StoreCartFeature>().firstOrNull;

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    BuildConfig.rebuildHost = () {
      if (mounted) setState(() {});
    };
    // A 401 on a signed-in request means the session is over: sign out and
    // show the sign-in screen with an explanation, not a generic error.
    widget.apiClient?.onSessionExpired = () {
      widget.features.whereType<AuthFeature>().firstOrNull?.cubit.signOut(
        message: sessionExpiredMessage,
      );
    };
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
    widget.eventBus.on<UserSignedIn>().listen((event) {
      // The backend verifies this JWT on every feature call; the host
      // stamps it on the shared client so features never handle tokens.
      widget.apiClient?.bearerToken = event.session.token;
      // Host-level forwarding: the profile feature never imports the auth
      // feature, so the host maps the session onto its incoming contract.
      _profileFeature?.onUserSignedIn(
        UserIdentity(
          userId: event.session.userId,
          email: event.session.email,
          displayName: event.session.displayName,
        ),
      );
      // Everything else loads lazily, per template, the first time one of
      // its routes opens (see _ensureGroup): a cold start only pays for what
      // the user actually opens, which keeps shared-IP rate limits safe.
      final uid = event.session.userId;
      _sessionUserId = uid;
      _loadedGroups.clear();
      _ensureGroup('core');
      widget.features
              .whereType<BookingCatalogFeature>()
              .firstOrNull
              ?.userName
              .value =
          event.session.displayName;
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
    });
    // Host-level wiring (rule 11): the catalog's heart asks, the favorites
    // feature persists, and the real set of hearted ids flows back.
    final favs = widget.features
        .whereType<StoreFavoritesFeature>()
        .firstOrNull;
    final catalogForFavs = _storeCatalogFeature;
    if (favs != null && catalogForFavs != null) {
      favs.cubit.stream.listen((s) {
        catalogForFavs.cubit.setFavoriteIds({
          for (final f in s.favorites) f.productId,
        });
      });
      widget.eventBus.on<StoreFavoriteToggleRequested>().listen((e) async {
        final uid = _sessionUserId;
        if (uid == null) {
          catalogForFavs.cubit.setFavoriteIds({
            for (final f in favs.cubit.state.favorites) f.productId,
          });
          return;
        }
        if (e.favorite) {
          final ok = await favs.cubit.add(
            uid,
            productId: e.productId,
            name: e.productName,
            price: e.price,
            rating: e.rating,
          );
          if (!ok) {
            catalogForFavs.cubit.setFavoriteIds({
              for (final f in favs.cubit.state.favorites) f.productId,
            });
          }
        } else {
          await favs.cubit.remove(uid, e.productId);
          catalogForFavs.cubit.setFavoriteIds({
            for (final f in favs.cubit.state.favorites) f.productId,
          });
        }
      });
    }
    // Host-level forwarding (rule 11): the store catalog never imports
    // the store cart, so the host maps StoreProductAddedToCart onto the
    // cart's incoming contract.
    widget.eventBus.on<StoreProductAddedToCart>().listen((event) {
      _storeCartFeature?.cubit.addProduct(
        productId: event.productId,
        quantity: event.quantity,
        sizeLabel: event.sizeLabel,
        colorLabel: event.colorLabel,
      );
    });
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
          restaurantName: 'مطعم الشرق',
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
    // Host-level reaction (rule 11): a placed store order must show up in
    // «طلباتي» right away, so the host reloads the store orders list.
    widget.eventBus.on<StoreOrderPlaced>().listen((_) {
      final uid = _sessionUserId;
      if (uid == null) return;
      widget.features
          .whereType<StoreOrdersFeature>()
          .firstOrNull
          ?.loadFor(uid);
    });
    // Host mapping: the profile screen asks, the auth feature signs out.
    widget.eventBus.on<ProfileSignOutRequested>().listen((event) {
      // Inside an app preview the signed-in account is the platform owner's,
      // not the previewed app's customer. Signing out there only leaves the
      // preview; it must never end the owner's platform session.
      final nav = _navigatorKey.currentState;
      var inPreview = false;
      nav?.popUntil((route) {
        inPreview = route.settings.name?.startsWith('/preview/') ?? false;
        return true;
      });
      if (inPreview) {
        nav?.pop();
        return;
      }
      widget.features.whereType<AuthFeature>().firstOrNull?.cubit.signOut();
    });
    widget.eventBus.on<UserSignedOut>().listen((event) {
      widget.apiClient?.bearerToken = null;
      _sessionUserId = null;
      _loadedGroups.clear();
      _profileFeature?.onUserSignedOut();
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AuthFeature.loginRoute,
        (_) => false,
      );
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
    // Optional theme_mode feature: the host maps the choice onto the theme.
    widget.eventBus.on<ThemeModeChanged>().listen((event) {
      final light = switch (event.mode) {
        AppearanceMode.light => true,
        AppearanceMode.dark => false,
        AppearanceMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.light,
      };
      setState(() => MidnightThemeConfig.light = light);
    });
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

  /// Which template a feature belongs to for lazy loading. Auth, profile,
  /// settings and notifications are platform-level ("core").
  String _groupOf(String featureId) {
    if (featureId.startsWith('booking_') || featureId == 'my_bookings') {
      return 'booking';
    }
    if (featureId.startsWith('store_')) return 'store';
    if (const {
      'auth',
      'profile',
      'settings',
      'notifications',
    }.contains(featureId)) {
      return 'core';
    }
    return 'restaurant';
  }

  /// Loads one group's data for the signed-in user, once per session, the
  /// first time a route of that group opens. Catalog features load through
  /// the entry-route wrappers in _ensureLoadedRoutes.
  void _ensureGroup(String group) {
    final uid = _sessionUserId;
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
      case 'store':
        _storeCartFeature?.loadFor(uid);
        f<StoreCouponsFeature>()?.loadFor(uid);
        f<StoreFavoritesFeature>()?.loadFor(uid);
        f<StorePaymentFeature>()?.loadFor(uid, total: 0);
        f<StoreOrdersFeature>()?.loadFor(uid);
        f<StoreSupportFeature>()?.loadFor(uid);
      case 'booking':
        f<BookingBranchesFeature>()?.load();
        f<BookingChatFeature>()?.loadFor(uid);
        f<BookingRemindersFeature>()?.loadFor(uid);
        f<MyBookingsFeature>()?.loadFor(uid);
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
      if (s == CatalogStatus.initial || s == CatalogStatus.failure) {
        catalog.loadRestaurant(BuildConfig.restaurantId);
      }
    });
    final store = _storeCatalogFeature;
    wrap(store, () {
      final s = store!.cubit.state.status;
      if (s != StoreCatalogStatus.ready) {
        store.load();
      }
    });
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

  @override
  Widget build(BuildContext context) {
    final routeMap = <String, WidgetBuilder>{
      for (final feature in widget.features)
        for (final e in feature.routes.entries)
          e.key: (context) {
            _ensureGroup(_groupOf(feature.id));
            return e.value(context);
          },
      ..._ensureLoadedRoutes(),
    };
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
        for (final e in previewTabs.entries)
          '/preview/${e.key}': (_) {
            final tabs = e.value
                .where((t) => routeMap.containsKey(t.route))
                .toList();
            return PreviewShell(tabs: tabs, builders: routeMap);
          },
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
