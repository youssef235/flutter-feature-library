import 'dart:async';

import 'app_visibility.dart';
import 'apps_api.dart';
import 'composition_closure.dart';
import 'presets/presets.dart';
import 'api_base.dart';
import 'fonts.dart';
import 'apps_store.dart';
import 'ui/dash/store_pages.dart';
import 'ui/dash/app_details_page.dart';
import 'feature_groups.dart';
import 'preview_wiring.dart';
import 'feature_settings_catalog.dart';
import 'version_guard.dart';
import 'push/push_service.dart';

import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_banners/feature_banners.dart';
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
import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:feature_prescription/feature_prescription.dart';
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
import 'preview_samples/preview_sample_data.dart';
import 'preview_session.dart';
import 'prescription_picker.dart';
import 'shell/more_screen.dart';
import 'shell/preview_shell.dart';
import 'shell/inline_preview.dart';
import 'shell/embed_host.dart';
import 'shell/embed_frame.dart';
import 'shell/embed_route.dart';
import 'shell/app_config.dart';
import 'shell/embed_session.dart';
import 'build_config.dart';
import 'connectors/core_connector.dart';
import 'connectors/connector.dart';
import 'host/feature_hooks.g.dart';
import 'connectors/connector_host.dart';
import 'connectors/connectors.g.dart';
import 'ui/dash/apps_page.dart';
import 'app_deep_link.dart';
import 'app_pages.dart';
import 'ui/platform_home_page.dart';
import 'ui/arabic_text.dart';
import 'ui/pui.dart';
import 'ui/platform_login_page.dart';
import 'ui/not_found_page.dart';
import 'ui/platform_register_page.dart';

/// Backend base URL, injected at build time:
/// `flutter build web --dart-define API_BASE_URL=https://host`.
/// Empty means the app runs against the in-memory fake repository.
const String _apiBaseUrl = String.fromEnvironment('API_BASE_URL');

/// Kept alive so the semantics handle is not garbage collected.
// ignore: unused_element
SemanticsHandle? _semantics;

/// Host app: proves the features compose.
///
/// Everything below is host code - it owns the event bus, storage and
/// navigation, and wires feature modules together without any feature
/// importing another feature.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Screens ask for the newest data when the app comes back to the front.
  AppRefresh.install();
  // `?a11y=1` turns the semantics tree on at boot. Without it Flutter web
  // keeps accessibility off until the user finds the hidden "Enable
  // accessibility" button, which leaves automated checks and screen readers
  // with nothing to read on canvas-rendered pages like the store dashboard.
  if (Uri.base.queryParameters.containsKey('a11y')) {
    _semantics = WidgetsBinding.instance.ensureSemantics();
  }
  // The preview embedded in the platform is this same app loaded in an
  // iframe at `/#/preview-embed/tpl-<template>`. It never reads the owner's
  // saved state: no stored session, in-memory storage, its own client.
  final embed = EmbedRoute.parse(Uri.base);
  if (embed != null && !embed.isValid) {
    runApp(const EmbedRejectedApp());
    return;
  }
  // A template preview shows the app's own data, and the template's sample
  // data only where the app has none yet (owner decision, 7 Dec).
  final previewMode = embed != null;
  // `?screen=login`: the preview starts on the app's own sign-in screens. No
  // preview customer is signed in, so the owner sees the login and
  // «نسيت كلمة المرور» their customers get. Preview-only, and it never touches
  // the owner's platform session.
  final authPreview = embed?.authPreview ?? false;
  Connector.previewSignOutAllowed = authPreview;
  // The banners strip belongs only to an app that picked the feature. A
  // generated app carries its list at build time; a preview carries the
  // owner's selection in `?f=` (and a bare template preview carries none).
  // Registering the module anyway made every home ask for banners an app does
  // not have, and the owner saw «تعذّر تحميل العروض» on their own app.
  final wantsBanners = BuildConfig.isGenerated
      ? BuildConfig.enabledFeatures.contains('banners')
      : (embed?.features?.contains('banners') ?? false);
  BuildConfig.applyTheme();
  // The families the first screen draws with, before anything paints; the
  // rest of the bundled families arrive after the first frame.
  await loadFonts();
  if (embed != null) {
    BuildConfig.applyEmbedTheme(
      AppTemplate.all.firstWhere((t) => t.id == embed.templateId).colorValue,
    );
    // The app's own colors win over the template color, so the preview
    // matches the app the owner built.
    BuildConfig.applyEmbedLook(embed.look);
    // The preview shows the app's own name, not the template's.
    StoreCatalogFeature.storeNameOverride = embed.look['n'];
    // The same gate a built app runs: a choice the app's manifests no longer
    // offer (a stale app, a hand-made URL) is dropped before any feature reads
    // it, so the preview cannot be taken down by a value it does not know.
    BuildConfig.embedFeatureSettings = (await FeatureSettingsCatalog.load())
        .sanitize(BuildConfig.embedFeatureSettings);
  }
  final preferences = await SharedPreferences.getInstance();

  final eventBus = EventBus();
  // One shared client per host: features never build their own, and the
  // host stamps the signed-in user's bearer token on it (see below).
  // The embedded preview talks to the backend only when its template needs a
  // session of its own (the store); the others show the template's sample
  // data and never call the backend with anyone's token.
  // A preview of the owner's own app needs a session of its own too: the
  // backend signs a customer of that app in, so the preview shows the
  // app's real catalog instead of the template's sample data.
  final embedNeedsApi =
      embed != null &&
      (embed.ownerAppId != null ||
          PreviewSession.needsSession(embed.templateId!));
  final apiClient = _apiBaseUrl.isEmpty || (embed != null && !embedNeedsApi)
      ? null
      : HttpApiClient(baseUrl: apiBaseWithVersion(_apiBaseUrl));
  if (apiClient != null && embed == null) {
    AppsStore.instance.api = HttpAppsApi(apiClient);
  }
  PreviewSession.client = apiClient;
  // An owner app's preview opened on its own (no page around it) signs in
  // here, before any feature mounts. Signing in later, inside the embed
  // gate, was too late: a feature that loads at start called with the
  // owner's token (or none), took a 401, and the app showed its own sign-in
  // screen with «انتهت الجلسة» instead of the app.
  if (embed?.ownerAppId != null &&
      !embedIsFramed() &&
      apiClient != null &&
      !authPreview) {
    final own = ownerTokenHere();
    if (own != null) {
      apiClient.bearerToken = own;
      await PreviewSession.start(api: apiClient, appId: embed!.ownerAppId!);
    }
  }
  final context = FeatureContext(
    eventBus: eventBus,
    // A preview keeps its own slice of the device preferences: the choice a
    // visitor makes there survives a reload the way it does in the real app,
    // and one previewed app never reads another's saved state.
    storage: embed == null
        ? SharedPreferencesStore(preferences)
        : PrefixedKeyValueStore(
            SharedPreferencesStore(preferences),
            'preview:${embed.ownerAppId ?? embed.templateId}:',
          ),
    apiClient: apiClient,
  );

  final bookingFlow = BookingFlowFeature(
      config: BookingFlowConfig.fromMap(BuildConfig.featureSettingsFor('booking_flow')),
    repository: apiClient == null
        ? null
        : SpringBootBookingFlowRepository(apiClient: apiClient),
  )..init(context);
  final myBookings = MyBookingsFeature(
      config: MyBookingsConfig.fromMap(BuildConfig.featureSettingsFor('my_bookings')),
    repository: apiClient == null
        ? null
        : SpringBootMyBookingsRepository(apiClient: apiClient),
  )..init(context);
  final bookingReminders = BookingRemindersFeature(
      config: BookingRemindersConfig.fromMap(BuildConfig.featureSettingsFor('booking_reminders')),
    repository: apiClient == null
        ? null
        : SpringBootBookingRemindersRepository(apiClient: apiClient),
  )..init(context);
  final bookingRating = BookingRatingFeature(
      config: BookingRatingConfig.fromMap(BuildConfig.featureSettingsFor('booking_rating')),
    repository: apiClient == null
        ? null
        : SpringBootBookingRatingRepository(apiClient: apiClient),
  )..init(context);
  // Built before the feature list so the orders cards can ask it whether a
  // delivered order already carries a rating.
  final rating = RatingFeature(
      config: RatingConfig.fromMap(BuildConfig.featureSettingsFor('rating')),
    repository: apiClient == null
        ? null
        : SpringBootRatingsRepository(apiClient: apiClient),
  )..init(context);
  final bookingSearch = BookingSearchFeature(
      config: BookingSearchConfig.fromMap(BuildConfig.featureSettingsFor('booking_search')),
    repository: apiClient == null
        ? null
        : SpringBootBookingSearchRepository(apiClient: apiClient),
  )..init(context);
  final bookingBranches = BookingBranchesFeature(
      config: BookingBranchesConfig.fromMap(BuildConfig.featureSettingsFor('booking_branches')),
    repository: previewRepository(
      preview: previewMode,
      live: apiClient == null
          ? null
          : SpringBootBookingBranchesRepository(apiClient: apiClient),
      sample: (live) => PreviewBookingBranchesRepository(
        live: live,
        sampleWhenEmpty: embed?.ownerAppId == null,
      ),
    ),
  )..init(context);
  final bookingChat = BookingChatFeature(
      config: BookingChatConfig.fromMap(BuildConfig.featureSettingsFor('booking_chat')),
    repository: apiClient == null
        ? null
        : SpringBootBookingChatRepository(apiClient: apiClient),
  )..init(context);
  // The menu is built before the list so the support chat can name the
  // business the catalog actually loads, not a build-time title.
  final catalog = CatalogFeature(
      config: CatalogConfig.fromMap(BuildConfig.featureSettingsFor('catalog')),
    repository: previewRepository(
      preview: previewMode,
      live: apiClient == null
          ? null
          : SpringBootCatalogRepository(apiClient: apiClient),
      sample: (live) => PreviewCatalogRepository(
        live: live,
        // The template gallery shows the sample restaurant; a preview of the
        // owner's own app shows that app's real (even empty) menu.
        sampleWhenEmpty: embed?.ownerAppId == null,
      ),
    ),
  )..init(context);
  // The preview's cart is the in-memory fake, which knows only the store
  // demo's eight products. It is priced from the app's own catalog once that
  // feature is built (see the wiring below): a pharmacy's sunscreen was
  // refused with «هذا المنتج غير موجود» and the add said it failed.
  final previewCartRepo = previewMode && embed.ownerAppId == null
      ? previewStoreCartRepository(seeded: false)
      : null;
  final features = <FeatureModule>[
    AuthFeature(
      config: () {
        final saved = AuthConfig.fromMap(
          BuildConfig.featureSettingsFor('auth', {
            'social_login': BuildConfig.isGenerated ? 'disabled' : 'enabled',
          }),
        );
        return AuthConfig(
          identifierMode: saved.identifierMode,
          socialLogin: saved.socialLogin,
          // The platform's own screens name themselves here; a generated app
          // passes its own brand and never inherits this one. A preview of an
          // owner's app is that app: its name travels in the preview's own
          // look, so the owner reads his app's name and not the platform's.
          appName: BuildConfig.isGenerated
              ? (BuildConfig.appName.isEmpty ? null : BuildConfig.appName)
              : (embed?.look['n'] ?? 'بَنّاء'),
        );
      }(),
      repository: apiClient == null
          ? null
          // On the sign-in preview the customers are the previewed app's own,
          // so the screens call that app's pool, not the platform's.
          : (authPreview && embed?.ownerAppId != null
                ? SpringBootAuthRepository.forApp(
                    apiClient: apiClient,
                    appId: embed!.ownerAppId!,
                  )
                : SpringBootAuthRepository(
                    apiClient: apiClient,
                    basePath: BuildConfig.authBasePath,
                  )),
    )..init(context),
    ProfileFeature(
      config: ProfileConfig.fromMap(BuildConfig.featureSettingsFor('profile')),
      repository: apiClient == null
          ? null
          : SpringBootProfileRepository(apiClient: apiClient),
    )..init(context),
    SettingsFeature(
      // English is not built yet, so the language section is hidden instead of
      // offering a choice that changes nothing. Reopen with enAr when the
      // English strings ship. The app's own settings win when it has them.
      config: SettingsConfig.fromMap(
        BuildConfig.featureSettingsFor('settings', const {
          'languages': 'en_only',
        }),
      ),
      repository: apiClient == null
          ? null
          : SpringBootSettingsRepository(apiClient: apiClient),
    )..init(context),
    NotificationsFeature(
      config: NotificationConfig.fromMap(BuildConfig.featureSettingsFor('notifications')),
      repository: apiClient == null
          ? null
          : SpringBootNotificationsRepository(apiClient: apiClient),
    )..init(context),
    ThemeModeFeature(
      config: ThemeModeConfig.fromMap(
        BuildConfig.featureSettingsFor('theme_mode', {
          'default_mode': BuildConfig.isGenerated && BuildConfig.darkByDefault
              ? 'dark'
              : 'light',
        }),
      ),
    )..init(context),
    // The home strip the owner fills from the dashboard. It reads the app's
    // own token, fills the home slot of a store, a menu and a bookings home,
    // and shows nothing when the app has no banners. Only composed when the
    // app actually picked it, so no home calls a path it has no right to.
    if (wantsBanners) BannersFeature(
      config: BannersConfig.fromMap(BuildConfig.featureSettingsFor('banners')),)..init(context),
    catalog,
    CartFeature(
      config: CartConfig.fromMap(BuildConfig.featureSettingsFor('cart')),
      repository: apiClient == null
          ? null
          : SpringBootCartRepository(apiClient: apiClient),
    )..init(context),
    OrdersFeature(
      config: OrdersConfig.fromMap(BuildConfig.featureSettingsFor('orders')),
      repository: apiClient == null
          ? null
          : SpringBootOrdersRepository(apiClient: apiClient),
      changeAddressRoute: AddressesFeature.addressesRoute,
      // The rating form the «قيم» action on a delivered order opens, and
      // the check that stops an already-rated order offering it again.
      ratingRoute: RatingFeature.ratingRoute,
      isRated: (order) => rating.isRated(order.id),
    )..init(context),
    FavoritesFeature(
      config: FavoritesConfig.fromMap(BuildConfig.featureSettingsFor('favorites')),
      repository: apiClient == null
          ? null
          : SpringBootFavoritesRepository(apiClient: apiClient),
    )..init(context),
    rating,
    AddressesFeature(
      config: AddressesConfig.fromMap(BuildConfig.featureSettingsFor('addresses')),
      repository: apiClient == null
          ? null
          : SpringBootAddressesRepository(apiClient: apiClient),
    )..init(context),
    CouponsFeature(
      config: CouponsConfig.fromMap(BuildConfig.featureSettingsFor('coupons')),
      repository: apiClient == null
          ? null
          : SpringBootCouponsRepository(apiClient: apiClient),
    )..init(context),
    LoyaltyFeature(
      config: LoyaltyConfig.fromMap(BuildConfig.featureSettingsFor('loyalty')),
      repository: apiClient == null
          ? null
          : SpringBootLoyaltyRepository(apiClient: apiClient),
    )..init(context),
    SupportFeature(
      config: SupportConfig.fromMap(BuildConfig.featureSettingsFor('support')),
      repository: apiClient == null
          ? null
          : SpringBootSupportRepository(apiClient: apiClient),
      nameOf: () => catalog.cubit.state.menu?.restaurant.name ?? '',
    )..init(context),
    StoreCatalogFeature(
      config: StoreCatalogConfig.fromMap(BuildConfig.featureSettingsFor('store_catalog')),
      cartRoute: StoreCartFeature.homeRoute,
      repository: previewRepository(
        preview: previewMode,
        live: apiClient == null
            ? null
            : SpringBootStoreCatalogRepository(apiClient: apiClient),
        sample: (live) => PreviewStoreCatalogRepository(
          live: live,
          // The template gallery shows the sample store; a preview of the
          // owner's own app must show that app's real (even empty) store.
          sampleWhenEmpty: embed?.ownerAppId == null,
          // The store's sample banner is the store's own marketing. Another
          // store-type template (the pharmacy) shows its own banner or none.
          storeSample: Presets.showsStoreSample(embed?.templateId),
        ),
      ),
      searchHint: Presets.storeSearchHint(embed?.templateId),
      // Only a preview of the owner's OWN app: its empty store offers the
      // page where he adds the first product. The page around the preview
      // catches the message and opens that page.
      onEmptyStoreAction: embed?.ownerAppId == null
          ? null
          : () => notifyParent(EmbedMessage.openProducts),
    )..init(context),
    StoreCartFeature(
      config: storeCartConfig,
      // A preview has no signed-in user, so its cart runs on the in-memory
      // fake under a preview id (see the wiring below). A real backend cart
      // would return early on every add and leave the add button decoration.
      // A template preview with no app session has no user to bill a real
      // cart to, so it runs on the in-memory fake. A preview of the owner's
      // OWN app signs in as a customer of that app (an `au_` id), so its
      // cart is the real one: on the fake, «أضف للسلة» was dropped and the
      // cart opened empty while the product page said it was added.
      repository: previewMode && embed.ownerAppId == null
          ? previewCartRepo
          : apiClient == null
          ? null
          : SpringBootStoreCartRepository(apiClient: apiClient),
    )..init(context),
    StorePaymentFeature(
      config: StorePaymentConfig.fromMap(BuildConfig.featureSettingsFor('store_payment')),
      repository: apiClient == null
          ? null
          : SpringBootStorePaymentRepository(apiClient: apiClient),
    )..init(context),
    StoreOrdersFeature(
      config: StoreOrdersConfig.fromMap(BuildConfig.featureSettingsFor('store_orders')),
      repository: apiClient == null
          ? null
          : SpringBootStoreOrdersRepository(apiClient: apiClient),
    )..init(context),
    BookingPaymentFeature(
      repository: apiClient == null
          ? null
          : SpringBootBookingPaymentRepository(apiClient: apiClient),
    )..init(context),
    PrescriptionFeature(
      pick: pickPrescriptionPhoto,
      repository: apiClient == null
          ? null
          : SpringBootPrescriptionRepository(apiClient: apiClient),
    )..init(context),
    StoreFavoritesFeature(
      config: StoreFavoritesConfig.fromMap(BuildConfig.featureSettingsFor('store_favorites')),
      repository: apiClient == null
          ? null
          : SpringBootStoreFavoritesRepository(apiClient: apiClient),
    )..init(context),
    StoreCouponsFeature(
      config: StoreCouponsConfig.fromMap(BuildConfig.featureSettingsFor('store_coupons')),
      repository: apiClient == null
          ? null
          : SpringBootStoreCouponsRepository(apiClient: apiClient),
    )..init(context),
    StoreSupportFeature(
      config: StoreSupportConfig.fromMap(BuildConfig.featureSettingsFor('store_support')),
      repository: apiClient == null
          ? null
          : SpringBootStoreSupportRepository(apiClient: apiClient),
    )..init(context),
    BookingCatalogFeature(
      repository: previewRepository(
        preview: previewMode,
        live: apiClient == null
            ? null
            : SpringBootBookingCatalogRepository(apiClient: apiClient),
        sample: (live) => PreviewBookingCatalogRepository(
          live: live,
          // A preview of the owner's own app never shows the template's
          // services: their ids are not this app's, and tapping one asks the
          // app's server for a service it does not have.
          sampleWhenEmpty: embed?.ownerAppId == null,
        ),
      ),
    )..init(context),
    bookingFlow,
    myBookings,
    bookingReminders,
    bookingRating,
    bookingSearch,
    bookingBranches,
    bookingChat,
  ];

  // The card's add button and the header's count are the host's wiring: the
  // catalog never imports the cart (rule 11). Both stay off when there is no
  // cart feature, so no button is ever drawn that cannot do anything.
  // The booking home's avatar opens the profile only when this app has one:
  // measured live on the clinic preview, an app without a profile screen
  // showed «حسابي» and pressing it did nothing.
  // Which features this page really shows is decided below, from the embed's
  // selection; the profile flag is set there, next to that decision.
  final storeCatalog = features.whereType<StoreCatalogFeature>().firstOrNull;
  final storeCart = features.whereType<StoreCartFeature>().firstOrNull;
  if (storeCatalog != null && storeCart != null) {
    final count = ValueNotifier<int>(
      storeCart.cubit.state.cart?.itemCount ?? 0,
    );
    storeCart.cubit.stream.listen(
      (state) => count.value = state.cart?.itemCount ?? 0,
    );
    storeCatalog.cartCount = count;
    // A preview cart prices its lines from the app's own catalog: the fake
    // only carries the store demo's products, so every pharmacy or clinic
    // product was refused before this.
    previewCartRepo?.productLookup = (productId) {
      final product = storeCatalog.cubit.productById(productId);
      if (product == null) return null;
      return (
        name: product.name,
        price: product.price,
        old: product.oldPrice,
      );
    };
    // The add resolves its user through this hook, so a first add before the
    // cart screen ever opened lands on the signed-in customer instead of being
    // dropped. The preview customer comes from PreviewSession; a preview that
    // signed in through the auth feature (the template's own demo customer)
    // answers from that session, which is the one the app is really using.
    storeCart.userIdProvider = () {
      // The customer the app is signed in as comes first: in a template
      // preview that is the app's own session, which is the id every other
      // route already writes with. PreviewSession is the owner-app path.
      final auth = features.whereType<AuthFeature>().firstOrNull;
      final state = auth?.cubit.state;
      final signedIn = state is AuthSignedIn ? state.session.userId : null;
      // A template preview's cart is the in-memory fake (see the feature
      // wiring above), so the sample customer the other preview features use
      // is the right id here: without one the cubit returns before it ever
      // touches the cart and «أضف للسلة» does nothing.
      return signedIn ??
          PreviewSession.userId ??
          (embed != null ? 'preview-customer' : null);
    };
    // A quick-add carries the colour the card shows: the first available
    // one. Without it the cart line was the bare product name, and the
    // customer could not see what colour he was buying.
    storeCatalog.onAddToCart = (product) => storeCart.cubit.addProduct(
      productId: product.id,
      quantity: 1,
      colorLabel: product.colors.firstOrNull ?? '',
    );
    // The product page's own button gets an answer, not a guess: the toast
    // says «اتضاف» only when the cart really took the line.
    storeCatalog.onAddRequest = (
      product, {
      required String sizeLabel,
      required String colorLabel,
      required int quantity,
    }) => storeCart.cubit.addProduct(
      productId: product.id,
      quantity: quantity,
      sizeLabel: sizeLabel,
      colorLabel: colorLabel,
    );
  }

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

/// One previewed app's slice of the device preferences.
final class PrefixedKeyValueStore implements KeyValueStore {
  PrefixedKeyValueStore(this._inner, this._prefix);

  final KeyValueStore _inner;
  final String _prefix;

  @override
  String? read(String key) => _inner.read('$_prefix$key');

  @override
  Future<void> write(String key, String value) =>
      _inner.write('$_prefix$key', value);

  @override
  Future<void> delete(String key) => _inner.delete('$_prefix$key');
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

class _BannaAppState extends State<BannaApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  SettingsFeature? get _settingsFeature =>
      widget.features.whereType<SettingsFeature>().firstOrNull;

  NotificationsFeature? get _notificationsFeature =>
      widget.features.whereType<NotificationsFeature>().firstOrNull;

  CatalogFeature? get _catalogFeature =>
      widget.features.whereType<CatalogFeature>().firstOrNull;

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

  // Every data-table connector (store, restaurant) is mounted from the same
  // table the generated apps use: one source for the glue.
  late final _connectorHost = ConnectorHost(
    buildDataConnectors(
      ConnectorEnv(
        eventBus: widget.eventBus,
        features: widget.features,
        // Inside a platform preview the store routes only accept the app user
        // (au_...) of the preview login, never the owner's platform id (403).
        sessionUserId: () => PreviewSession.userId ?? _sessionUserId,
        navigator: () => _navigatorKey.currentState,
        customerName: () => _customerName,
        restaurantId: BuildConfig.restaurantId,
        restaurantName: BuildConfig.restaurantName,
      ),
    ),
  );

  final List<StreamSubscription<Object?>> _storeFlow = [];

  /// Opens the cart from the menu's bar or the menu header's button.
  void _openCart() =>
      _navigatorKey.currentState?.pushNamed(CartFeature.cartRoute);

  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    // Where the browser asked to be. The app always starts on the sign-in
    // page (initialRoute), so a refresh or a typed address would otherwise
    // lose the page the owner was on and drop him on the home: reloading an
    // app page and then pressing the rail looked like buttons that do
    // nothing, because every press landed somewhere other than where he was.
    // The address is the only record of the destination, so it is kept and
    // the session start sends him there (see onSessionStarted).
    _pendingLink ??= _requestedRoute();
    _catalogFeature?.cartBarBuilder = (context) =>
        MenuCartBar(cubit: _cartFeature?.cubit, onOpen: _openCart);
    _catalogFeature?.headerActionBuilder = (context) =>
        MenuCartIcon(cubit: _cartFeature?.cubit, onOpen: _openCart);
    // The orders card's prescription button: the navigator lives here, so
    // the hook is wired here and not where the features are built.
    for (final f in widget.features.whereType<StoreOrdersFeature>()) {
      f.onPrescriptionTap = _openPrescription;
    }
    // The pharmacy home's own way into the prescription: the store home takes
    // one card from the host, and the host is the one that knows the order and
    // the navigator. While the orders are still idle or loading the card stays
    // away rather than telling the customer they have no order.
    final ordersForPrescription = widget.features
        .whereType<StoreOrdersFeature>()
        .firstOrNull;
    final storeCatalog = widget.features
        .whereType<StoreCatalogFeature>()
        .firstOrNull;
    if (ordersForPrescription != null &&
        storeCatalog != null &&
        widget.features.whereType<PrescriptionFeature>().isNotEmpty) {
      storeCatalog.homeEntry = (context) =>
          BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
            bloc: ordersForPrescription.cubit,
            builder: (context, state) {
              if (state.status == StoreOrdersStatus.idle ||
                  state.status == StoreOrdersStatus.loading) {
                return const SizedBox.shrink();
              }
              // The list arrives newest first, so the top order is the one a
              // prescription would go on.
              final latest = state.orders.isEmpty ? null : state.orders.first;
              return PrescriptionEntryCard(
                orderNumber: latest?.number,
                onUpload: latest == null
                    ? null
                    : () => _openPrescription(latest),
                onOpenOrders: () => Navigator.of(
                  context,
                ).pushNamed(StoreOrdersFeature.homeRoute),
              );
            },
          );
    }
    // The cart -> payment -> order handoff lives in the store connectors
    // (StoreCheckoutLink, mounted by _connectorHost below). It used to be
    // wired here as well, so every checkout was handled twice: the payment
    // screen read its methods and its config twice and was pushed twice.
    // Push: the notification permission, the device token and its refresh
    // follow the signed-in user, so the backend can actually reach a phone.
    final notifications = widget.features
        .whereType<NotificationsFeature>()
        .firstOrNull;
    if (notifications != null) {
      PushService.instance.attach(notifications.repository);
    }
    // The unread count is the shell's to draw (the "الإشعارات" row badge);
    // the feature emits it on every load and mark-all-read, and a build with
    // no notifications feature never emits, so the badge stays away.
    _storeFlow.add(
      widget.eventBus.on<UnreadNotificationsChanged>().listen(
        (event) => unreadNotificationsCount.value = event.count,
      ),
    );
    widget.eventBus.on<UserSignedOut>().listen((_) {
      // Another customer's inbox is not this one's badge.
      unreadNotificationsCount.value = 0;
      unawaited(PushService.instance.stop());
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
        _openSessionGate();
        _customerName = session.displayName;
        unawaited(PushService.instance.start(uid));
        _loadedGroups.clear();
        _ensureGroup('core');
        _loadServerConfig();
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
        // A signed-out visitor who opened an app link lands on it after
        // signing in; anyone else lands on his own apps.
        //
        // It used to be '/home', and that was right while '/home' was the
        // dashboard. '/home' is the public landing page now, so finishing a
        // sign-in dropped the person back on the marketing page with no sign
        // that he was signed in at all — reported on 20 Dec as "a white page
        // and no login". The dashboard is '/apps'.
        _loginNotice = PlatformLoginNotice.none;
        final pending = _pendingLink;
        _pendingLink = null;
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          afterSignInRoute(pending),
          (_) => false,
        );
      },
      onSessionEnding: () {
        _sessionUserId = null;
        _openSessionGate();
        _loadedGroups.clear();
      },
      onSessionEnded: () {
        if (widget.embed?.authPreview ?? false) {
          // A preview has no app-level auth route to push: pop back to the
          // shell and rebuild it, and `?screen=login` draws the login again
          // now that there is no session. Pushing '/home' left the screen
          // where it was, which read as a sign-out that did nothing.
          _navigatorKey.currentState?.popUntil((route) => route.isFirst);
          setState(() {});
          return;
        }
        // The session ended under him: the page he was on can no longer
        // draw, so he signs in again, lands back on that address, and the
        // sign-in page says why it appeared (23 Dec 2026).
        _pendingLink ??= _lastRoute;
        _loginNotice = PlatformLoginNotice.sessionExpired;
        _navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AuthFeature.loginRoute,
          (_) => false,
        );
      },
      onSettingsApplied: (mode, locale) {
        setState(() {
          _themeMode = mode;
          _locale = locale;
          // The preview has to behave exactly like the shipped app: without
          // theme_mode composed, the Settings picker owns the Midnight
          // tokens (host/generated_app.dart does the same). Setting only
          // ThemeMode left a chosen "داكن" with a light app.
          if (!widget.features.any((f) => f.id == 'theme_mode')) {
            MidnightThemeConfig.light = switch (mode) {
              ThemeMode.light => true,
              ThemeMode.dark => false,
              ThemeMode.system =>
                WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                    Brightness.light,
            };
          }
        });
      },
      onLightChanged: (light) {
        setState(() => MidnightThemeConfig.light = light);
      },
    ).mount();
    _connectorHost.mountAll({for (final f in widget.features) f.id});
    // Apply the appearance choice saved on this device now that its listener
    // exists, the same step the generated app runs: without it a preview
    // opened light however «المظهر» was left.
    announceThemeMode(widget.features);
    // A preview login changes which user the store data belongs to: reload
    // the store group with the au_ id on open, forget it on exit.
    // The core group (settings, notifications) is per user too and was
    // loaded with the owner's id at sign-in: under the au_ token that PUT is
    // a 403, so it reloads with the au_ id on open and with the owner's id
    // again on exit.
    // The profile has no app-user id, so inside any preview it shows a
    // sample customer from memory: the owner's name, email and account are
    // never shown or edited there.
    PreviewSession.onPreviewOpened = () => _enterProfilePreview();
    PreviewSession.onPreviewClosed = () =>
        widget.features.whereType<ProfileFeature>().firstOrNull?.exitPreview();
    PreviewSession.onUserChanged = () {
      // A preview of the owner's own app is signed in as that app's customer
      // (au_...): the profile screen then reads and saves THAT customer, the
      // same call the shipped app makes. Only a template preview, which has
      // no app user, shows the sample customer.
      _enterProfilePreview();
      // The groups of the presets whose preview signs in as an app user.
      final previewGroups = PreviewSession.appIds.keys;
      _loadedGroups
        ..removeAll(previewGroups)
        ..remove('core');
      // Only the core group loads up front; each store screen loads its own
      // data when its route opens (see _ensureRouteData).
      _ensureGroup('core');
    };
    if (BuildConfig.isGenerated &&
        BuildConfig.enabledFeatures.contains('theme_mode')) {
      widget.features.whereType<ThemeModeFeature>().firstOrNull?.announce();
    }
    // Keep the user signed in across reloads: once every listener above is
    // registered and the navigator exists, restore the saved session.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = widget.features.whereType<AuthFeature>().firstOrNull;
      try {
        await auth?.restoreSavedSession();
      } catch (_) {
        // A read that throws is not a visitor without a session; the gate
        // opens below and the sign-in page answers, which is where a broken
        // storage already left him.
      } finally {
        _openSessionGate();
      }
    });
    // The read talks to the server on a cold start, and a slow link can keep
    // it waiting far longer than a visitor will wait for a blank screen. The
    // gate opens on its own after this long so the app is never stuck on the
    // loading screen; a session that arrives later still signs him in.
    _sessionGateTimer = Timer(const Duration(seconds: 6), _openSessionGate);
  }

  /// Puts the profile screen into preview mode with the identity the preview
  /// really has: the app's own customer (au_...) when the preview signed one
  /// in, the sample customer when it is a bare template preview. With the
  /// sample id the server answers 403 «مش مسموح لك بالإجراء ده», so an owner
  /// app's preview could not even open the profile screen.
  void _enterProfilePreview() {
    final uid = PreviewSession.userId;
    widget.features.whereType<ProfileFeature>().firstOrNull?.enterPreview(
      uid == null
          ? const UserIdentity(
              userId: 'preview-customer',
              email: 'preview@example.invalid',
              displayName: 'عميل المعاينة',
            )
          : UserIdentity(
              userId: uid,
              email: 'preview@template.invalid',
              displayName: 'Preview',
            ),
    );
  }

  /// Asks the server what this app may show, once a session exists. The
  /// answer can only remove screens: a closed feature's tab and routes are
  /// never built, so an end user never sees a button that leads to nothing.
  Future<void> _loadServerConfig() async {
    final client = widget.apiClient;
    if (client == null || BuildConfig.appId.isEmpty) return;
    try {
      final config = await loadServerAppConfig(client);
      if (config == null || !mounted) return;
      // The server's look wins over the build's defaults: an app the owner
      // re-coloured from the dashboard has to look that way in the app too.
      // A missing theme leaves the build's own colours alone.
      final theme = config.theme;
      if (theme != null && theme.isNotEmpty) {
        applyServerTheme(theme);
        setState(() {});
      }
      final features = config.features;
      if (features == null) return;
      final shown = shownFeatures(BuildConfig.enabledFeatures, features);
      if (shown.length == BuildConfig.enabledFeatures.length) return;
      setState(() => _serverFeatures = shown);
    } catch (_) {
      // The build's list stands: a server that cannot answer closes nothing.
    }
  }

  String? _sessionUserId;

  /// True until the saved session has been read out of storage. The router
  /// must not answer «not signed in» while that read is still in flight: a
  /// cold boot (a reload, or the retry button on the slow-link boot screen)
  /// showed the sign-in page to a visitor whose session was perfectly valid
  /// (26 Dec 2026). The gate opens when the read answers, when a session
  /// arrives, or after the fallback below, whichever comes first.
  bool _sessionRestoring = true;
  String _customerName = '';

  /// The app link a signed-out visitor opened, kept until sign-in.
  String? _pendingLink;

  /// The last address the platform showed. A session that ends under a visitor
  /// sends him back here after he signs in again.
  String? _lastRoute;

  /// Why the app put the sign-in page on screen, when it did.
  PlatformLoginNotice _loginNotice = PlatformLoginNotice.none;

  /// The fallback that opens the gate if the read never answers. Held so a
  /// dispose (or the gate opening first) can cancel it: a timer left running
  /// fails every widget test in the suite with «pending timers».
  Timer? _sessionGateTimer;

  /// Opens the sign-in gate above, once. Called from the read itself, from
  /// the session events, and from the fallback timer; whichever gets there
  /// first wins and the rest are no-ops.
  void _openSessionGate() {
    _sessionGateTimer?.cancel();
    _sessionGateTimer = null;
    if (!mounted || !_sessionRestoring) return;
    setState(() => _sessionRestoring = false);
  }

  late final _RouteTracker _routeTracker = _RouteTracker((name) {
    _lastRoute = name;
  });

  /// The route named by the address the browser opened, or null when the
  /// address is empty or is one of the front doors (sign-in, register, the
  /// landing page): those are where the app starts anyway, and pushing them
  /// again would only stack the same screen twice.
  String? _requestedRoute() {
    final name = WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    if (name.isEmpty || name == '/') return null;
    if (name == AuthFeature.loginRoute || name == AuthFeature.registerRoute) {
      return null;
    }
    // The onboarding screen is not a destination any more: an old link to it
    // goes to the home screen, and nothing opens it by itself.
    if (name == '/welcome') return '/home';
    return name;
  }

  final Set<String> _loadedGroups = <String>{};

  /// Which loader group a feature belongs to for lazy loading: its manifest
  /// `group` (features of category core load as `core`). A feature without a
  /// manifest entry throws; it is never treated as another group's.
  String _groupOf(String featureId) => loaderGroupOf(featureId);

  /// Loads one group's data for the signed-in user, once per session, the
  /// first time a route of that group opens. Catalog features load through
  /// the entry-route wrappers in _ensureLoadedRoutes.
  void _ensureGroup(String group) {
    // An embedded preview without an app session (restaurant, bookings) has
    // no signed-in user at all: it loads its groups as a sample customer so
    // the in-memory fakes still answer and no screen spins on a null user.
    final uid =
        groupUserId(group, PreviewSession.userId, _sessionUserId) ??
        (widget.embed != null ? 'preview-customer' : null);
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
        // The flow and the rating keep their own user id and are created
        // lazily, after the session started: bind them here too, or a
        // signed-in customer confirms as «guest-user» and the server refuses.
        f<BookingFlowFeature>()?.onUserSignedIn(uid);
        f<BookingRatingFeature>()?.onUserSignedIn(uid);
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

  /// Loads just what the screen being opened needs: a store screen loads its
  /// own feature's data, not the whole group. The preview used to wake every
  /// store feature at once (seven parallel calls, store/home took 3.7s);
  /// loading per screen leaves the connection free for the data on show.
  void _ensureRouteData(FeatureModule feature) {
    final uid = PreviewSession.userId ?? _sessionUserId;
    if (uid != null && _connectorHost.loadFeature(feature.id, uid)) {
      _loadedGroups.add(_groupOf(feature.id));
      return;
    }
    _ensureGroup(_groupOf(feature.id));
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
        _ensureRouteData(f);
        ensure();
        return base(context);
      };
    }

    // Each template's entry route loads through its connector's hook.
    for (final h in _connectorHost.entryHooks) {
      wrap(featureById(widget.features, h.featureId), h.ensure);
    }
    return out;
  }

  /// The server's list for this app once it answered, else null. The build
  /// owns what exists; the server can only close a feature of that build
  /// (see shownFeatures).
  Set<String>? _serverFeatures;

  List<FeatureModule> get _enabled {
    final ids = _serverFeatures ?? BuildConfig.enabledFeatures;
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
      scaffoldMessengerKey: PushService.instance.messengerKey,
      theme: theme,
      darkTheme: theme,
      // The tokens draw light and dark, so the Material theme follows them.
      themeMode: _themeMode == ThemeMode.system
          ? (MidnightThemeConfig.light ? ThemeMode.light : ThemeMode.dark)
          : _themeMode,
      // What this preview really shows, for a control that has to know
      // whether it leads anywhere. The catalog is handed `/store-cart`
      // whichever features the page picked, so a preview with no cart drew a
      // bag whose tap did nothing (30 Dec 2026).
      builder: (context, child) => AvailableRoutes(
        routes: routeMap.keys.toSet(),
        child: _debugOverlay(child ?? const SizedBox.shrink(), routeMap),
      ),
      // Arabic is the app's language: without delegates and a supported
      // locale, Material's own words (the back button's label, pickers) stay
      // English inside an Arabic screen.
      locale: _locale ?? const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
                previewSampleShown.value = false;
                PreviewSession.onPreviewOpened?.call();
                final ownerAppId = widget.embed?.ownerAppId;
                if (ownerAppId != null) {
                  if (EmbedRoute.waitsForParent(
                    framed: embedIsFramed(),
                    hasOwnerApp: true,
                  )) {
                    // The page fetched this app's session with the owner's
                    // token; this side only ever holds the customer token.
                    final session = await awaitEmbedSession();
                    if (session == null) {
                      // No session, no preview: an error the owner can read,
                      // never the template's data under his app's name.
                      throw const PreviewSessionRefused(
                        'الصفحة ما باعتتش جلسة التطبيق',
                      );
                    }
                    if (client != null) {
                      PreviewSession.applySession(
                        api: client,
                        session: session,
                      );
                    }
                    return;
                  }
                  // Opened on its own, with no page around it: the sign-in
                  // already happened in main(), before the features mounted.
                  if (PreviewSession.userId != null) return;
                  // The sign-in screens preview: no preview customer, so the
                  // app stays signed out and shows its own login.
                  if (widget.embed?.authPreview ?? false) return;
                  // Opened on its own, with no page around it: sign in from
                  // this origin's own session, the same call the preview
                  // panel makes. No owner token crosses into a frame here.
                  if (client == null) {
                    throw const PreviewSessionRefused('لا يوجد اتصال بالسيرفر');
                  }
                  final own = ownerTokenHere();
                  if (own == null) {
                    throw const PreviewSessionRefused(
                      'لا توجد جلسة للمالك في هذا المتصفح',
                    );
                  }
                  client.bearerToken = own;
                  await PreviewSession.start(api: client, appId: ownerAppId);
                  return;
                }
                final appId = PreviewSession.appIds[id];
                if (appId == null || client == null) return;
                if (widget.embed?.authPreview ?? false) return;
                await PreviewSession.start(api: client, appId: appId);
              },
              builder: (_) {
                // `?screen=login`: the app's own sign-in screens, signed out,
                // so the owner sees the login and «نسيت كلمة المرور» their
                // customers get. No preview customer is signed in and the
                // owner's platform session is never touched.
                // Once a customer signs in the preview is their app again, so
                // the owner sees what a signed-in customer sees.
                if ((widget.embed?.authPreview ?? false) &&
                    _sessionUserId == null) {
                  final auth = widget.features
                      .whereType<AuthFeature>()
                      .firstOrNull;
                  if (auth != null) return PreviewAuthScreens(auth: auth);
                }
                // Same rule as the generated app: a template with no "المزيد"
                // tab carries those rows under the account tab, and a build
                // with no profile screen keeps the tab instead of losing them.
                final presetHasMoreTab = tabs.any((t) => t.route == moreRoute);
                final hasAccountTab = tabs.any(
                  (t) => t.route == ProfileFeature.profileRoute,
                );
                ProfileFeature.footerBuilder =
                    presetHasMoreTab || !hasAccountTab
                    ? null
                    : (context) => MoreRows(
                        entries: moreEntriesFor(
                          routeMap.keys,
                          tabs: tabs.map((t) => t.route),
                        ),
                      );
                if (!presetHasMoreTab && !hasAccountTab) {
                  tabs.add(
                    const PreviewTab(
                      'المزيد',
                      Icons.grid_view_rounded,
                      moreRoute,
                    ),
                  );
                }
                final templatePreview = widget.embed?.ownerAppId == null;
                return ValueListenableBuilder<bool>(
                  valueListenable: previewSampleShown,
                  builder: (context, sampleShown, _) => PreviewShell(
                    tabs: tabs,
                    builders: routeMap,
                    // A preview of the owner's own app shows that app's real
                    // data, so the sample-data line would be a lie; it comes
                    // back the moment any sample card is on screen.
                    notice: templatePreview || sampleShown
                        ? previewDataNotice
                        : null,
                  ),
                );
              },
            ),
          );
        }
        final builder = name == null ? null : routeMap[name];
        if (builder == null) return null;
        return MaterialPageRoute<void>(settings: settings, builder: builder);
      },
    );
  }

  /// Builder only: app links (`/app/<id>`, `/app/<id>/admin`) and the real
  /// not-found page for any other address that is in no table.
  /// The route a generated app answers an address it does not contain with:
  /// its home, never an error page.
  Route<void> _homeInsteadOf(
    RouteSettings settings,
    Map<String, WidgetBuilder> routes,
  ) {
    final home = routes.containsKey('/home')
        ? '/home'
        : routes.keys.firstOrNull;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => _GoHome(target: home),
    );
  }

  /// The app id in `#/apps/<appId>`, the app's own page. Null for anything
  /// else, including the dashboard's longer `#/apps/<appId>/<page>`.
  static String? _appPageId(String? name) {
    if (name == null) return null;
    final parts = name
        .split('?')
        .first
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.length != 2 || parts[0] != 'apps') return null;
    return parts[1];
  }

  Route<void> _platformRoute(RouteSettings settings) {
    final link = AppLink.parse(settings.name);
    if (link != null) {
      // A cold boot has not read the saved session yet, and answering «not
      // signed in» before it does put the sign-in page in front of a visitor
      // whose session is valid. The address is kept and a loading screen
      // answers until the read returns (see _openSessionGate).
      // This route only ever serves an app address: AppLink.parse answers
      // null for anything else, and a preview embed has its own route.
      if (_sessionRestoring && _sessionUserId == null) {
        _pendingLink = link.routeName;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SessionRestoringPage(),
        );
      }
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (ctx) {
          final auth = widget.features.whereType<AuthFeature>().firstOrNull;
          if (auth == null ||
              (_sessionUserId == null && PreviewSession.userId == null)) {
            _pendingLink = link.routeName;
            if (auth != null) return PlatformLoginPage(auth: auth);
          } else {
            AppsStore.instance.bindUser(_sessionUserId);
          }
          return AppLinkPage(
            link: link,
            store: AppsStore.instance,
            details: (_) => AppDetailsPage(
              features: widget.features,
              store: AppsStore.instance,
              appId: link.appId,
            ),
            onHome: () =>
                Navigator.of(ctx)
                    .pushNamedAndRemoveUntil('/apps', (_) => false),
          );
        },
      );
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (ctx) => NotFoundPage(
        onBack: () =>
            Navigator.of(ctx)
                .pushNamedAndRemoveUntil(AuthFeature.loginRoute, (_) => false),
      ),
    );
  }

  /// Builder only: screens inside the platform need a session. A signed-out
  /// visitor who opens one sees the sign-in page instead (a saved session is
  /// restored right after start and sends the user home). Public: the landing
  /// page, the auth screens and the preview deep links.
  Map<String, WidgetBuilder> _guarded(Map<String, WidgetBuilder> routes) {
    if (BuildConfig.isGenerated) return routes;
    final authKeys = <String>{
      for (final f in widget.features.whereType<AuthFeature>())
        ...f.routes.keys,
      AuthFeature.loginRoute,
      AuthFeature.registerRoute,
    };
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    return {
      for (final e in routes.entries)
        e.key:
            (authKeys.contains(e.key) ||
                e.key.startsWith('/preview') ||
                auth == null)
            ? e.value
            : (ctx) {
                if (_sessionUserId != null || PreviewSession.userId != null) {
                  return e.value(ctx);
                }
                // The address he asked for is kept, so signing in lands on it
                // instead of dropping him on his apps. The landing page is not
                // an address to come back to: it is the marketing page, and
                // finishing a sign-in there is what looked like no sign-in at
                // all (20 Dec 2026).
                //
                // `??=`, not `=`: booting a deep link makes Flutter generate
                // every prefix of it (`/`, `/apps`, `/apps/<id>`, ...), so the
                // last route built can be a shallower one than the address the
                // browser opened. Overwriting dropped the visitor on `/apps`
                // after signing in (measured 23 Dec 2026), and the address that
                // `initState` already kept is the one he asked for.
                if (e.key != '/home') _pendingLink ??= e.key;
                return PlatformLoginPage(
                  auth: auth,
                  notice: PlatformLoginNotice.signInToOpen,
                );
              },
    };
  }

  /// The sign-in page, in place of a page that needs a session. `_pendingLink`
  /// already holds the address, so finishing the sign-in lands on it.
  Route<void> _signInRoute(RouteSettings settings, PlatformLoginNotice notice) {
    final auth = widget.features.whereType<AuthFeature>().first;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => PlatformLoginPage(auth: auth, notice: notice),
    );
  }

  /// Opens the prescription screen for one order. The orders card only says
  /// which order asked (no feature imports another), so the host owns the
  /// route and the customer id the list was loaded with.
  void _openPrescription(StoreOrder order) {
    final orders = widget.features.whereType<StoreOrdersFeature>().firstOrNull;
    _navigatorKey.currentState?.pushNamed(
      PrescriptionUploadScreen.route,
      arguments: PrescriptionUploadArgs(
        userId: orders?.userId ?? 'preview-customer',
        number: order.number,
        alreadySent: order.hasPrescription,
      ),
    );
  }

  @override
  void dispose() {
    _sessionGateTimer?.cancel();
    for (final sub in _storeFlow) {
      sub.cancel();
    }
    super.dispose();
  }

  /// Temporary, 30 Dec 2026: the routes this app put on screen and every push
  /// through one, shown only when the URL carries `?debug=1`. It exists to
  /// answer one question the dead cart raised and no screenshot could settle:
  /// which routes are on the table, and what happens when one is pushed.
  /// Remove it as soon as that is answered.
  final List<String> _routeLog = <String>[];
  bool get _routeDebug =>
      Uri.base.queryParameters.containsKey('debug') ||
      Uri.base.fragment.contains('debug=1');

  bool _debugErrorsHooked = false;

  /// A tap whose handler throws, or a route builder that throws, leaves the
  /// screen unchanged and says nothing in a release build. Behind `?debug=1`
  /// only, record the error so a dead control names its own reason instead of
  /// leaving us guessing whether the tap even arrived (31 Dec 2026).
  void _hookDebugErrors() {
    if (_debugErrorsHooked) return;
    _debugErrorsHooked = true;
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      _note('ERR ${details.exceptionAsString()}');
      previous?.call(details);
    };
    WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
      _note('UNCAUGHT $error');
      return false;
    };
  }

  /// The bar is a few lines at the bottom of the screen: keep each entry short
  /// so the routes list above it stays readable.
  void _note(String line) {
    _routeLog.add(line.length > 160 ? '${line.substring(0, 160)}...' : line);
  }

  Widget _debugOverlay(Widget child, Map<String, WidgetBuilder> routeMap) {
    if (!_routeDebug) return child;
    _hookDebugErrors();
    return Stack(
      children: [
        child,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            color: const Color(0xE6000000),
            padding: const EdgeInsets.fromLTRB(6, 4, 6, 6),
            child: Text(
              'routes(${routeMap.length}): ${routeMap.keys.join(', ')}\n'
              'log: ${_routeLog.isEmpty ? '-' : _routeLog.join(' | ')}',
              style: const TextStyle(
                fontSize: 10,
                height: 1.3,
                color: Color(0xFFFFFFFF),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseRoutes = <String, WidgetBuilder>{
      for (final feature in widget.features)
        for (final e in feature.routes.entries)
          e.key: (context) {
            // The log line comes first: a route whose data step throws failed
            // before it was recorded, so a dead tap and a tap that never
            // arrived looked exactly alike (31 Dec 2026).
            if (_routeDebug) _note('push ${e.key}');
            try {
              _ensureRouteData(feature);
              return e.value(context);
            } on Object catch (err) {
              if (_routeDebug) _note('THREW ${e.key}: $err');
              rethrow;
            }
          },
      ..._ensureLoadedRoutes(),
    };
    // The "المزيد" tab (settings, theme, notifications...) exists in the
    // preview exactly as in the generated app: same entries, same rule.
    // A preview of an app with a selection hides the screens of the template's
    // features that were not selected (tabs and المزيد entries follow the routes).
    // The composition of a preview selection: the closure compose and the
    // export use; a selection that cannot be built still previews as its
    // picks plus the always-on features (never the whole platform).
    List<String> embedComposition(List<String> selected) {
      try {
        return compositionClosure(selected);
      } on Object {
        return <String>{...kAlwaysComposed, ...selected}.toList();
      }
    }

    // A bare `/preview-embed/tpl-x` (no `?f=`) means the whole TEMPLATE —
    // its own components plus the platform basics — never the whole
    // platform: without this the preview's المزيد tab lists the screens of
    // features the template does not contain (and duplicates the ones that
    // exist in two groups, like coupons and support).
    final embed = widget.embed;
    final embedSel = embed?.features;
    final wholeTemplate = embedSel == null && embed?.templateId != null
        ? <String>[
            ...?Presets.byId(embed!.templateId!)?.components,
            ...EmbedRoute.coreFeatures,
          ]
        : null;
    final effectiveSel = embedSel ?? wholeTemplate;
    final hidden = effectiveSel == null
        ? const <String>{}
        : EmbedRoute.hiddenRoutes(
            composition: embedComposition(effectiveSel),
            routesByFeature: {
              for (final f in widget.features) f.id: f.routes.keys,
            },
          );
    final shownRoutes = hidden.isEmpty
        ? baseRoutes
        : {
            for (final e in baseRoutes.entries)
              if (!hidden.contains(e.key)) e.key: e.value,
          };
    // The tabs this preview draws, computed before «المزيد» so a screen the
    // nav already shows is not listed as a row too. Same function the embed
    // itself uses, on the same routes.
    final embedTabs = embed?.templateId == null
        ? const <PreviewTab>[]
        : tabsWithRoutes(
            previewTabs[embed!.templateId] ?? const <PreviewTab>[],
            shownRoutes.keys,
          );
    // A feature that links to the profile learns whether THIS page has one.
    // Measured live: the platform build composes every feature, so the embed
    // of an app without the profile still held one and its avatar promised
    // «حسابي» while the route it asked for was hidden.
    final previewHasProfile = effectiveSel == null
        ? true
        : embedComposition(effectiveSel).contains('profile');
    for (final f in widget.features.whereType<ProfileAwareFeature>()) {
      f.profileEnabled = previewHasProfile;
    }
    // A store home draws a bag in its header. When this page hides the cart
    // route, the bag has nothing to open: measured live, three taps on it did
    // nothing at all. The shortcut is cleared instead, so no control on
    // screen is dead.
    if (!shownRoutes.containsKey(StoreCartFeature.homeRoute)) {
      for (final f in widget.features.whereType<StoreCatalogFeature>()) {
        f.cubit.clearCartRoute();
      }
    }
    final routeMap = {
      ...shownRoutes,
      ...moreRoutes(shownRoutes, tabs: embedTabs.map((t) => t.route)),
    };
    // The wide details page shows the preview beside it, built exactly like
    // the framed full-page one.
    if (embed != null) return _embedApp(embed.templateId!, routeMap);
    // Back on the builder: a preview's dark pick must not tint the builder's
    // own screens (darkModeEnabled = false keeps the platform light).
    MidnightThemeConfig.light = true;
    return MaterialApp(
      title: BuildConfig.title,
      navigatorKey: _navigatorKey,
      navigatorObservers: [_routeTracker],
      scaffoldMessengerKey: PushService.instance.messengerKey,
      // Both branches go through withArabicText: every style the theme can
      // hand a widget names an Arabic family, so a SnackBar or a dialog cannot
      // come out as boxes.
      theme: BuildConfig.isGenerated
          ? withArabicText(Midnight.theme(MidnightTint.platform))
          : Pui.theme(),
      darkTheme: BuildConfig.isGenerated
          ? withArabicText(Midnight.theme(MidnightTint.platform))
          : Pui.theme(),
      themeMode: _themeMode == ThemeMode.light ? ThemeMode.dark : _themeMode,
      // Arabic is the app's language: without delegates and a supported
      // locale, Material's own words (the back button's label, pickers) stay
      // English inside an Arabic screen.
      locale: _locale ?? const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // The default text style of the whole app, above every route: a Text
      // that is not inside a Material still gets an Arabic family instead of
      // the engine default.
      // The same answer for the app the customer opens: a feature's route is
      // only reachable if this build put it on screen, so a control that has
      // to know asks here rather than trusting the string it was handed.
      builder: (context, child) => AvailableRoutes(
        routes: routeMap.keys.toSet(),
        child: _debugOverlay(DefaultTextStyle.merge(
          style: const TextStyle(
            fontFamily: Pui.font,
            fontFamilyFallback: kArabicFallback,
          ),
          child: AppVisibility(
            child: VersionGuard(child: child ?? const SizedBox.shrink()),
          ),
        ), routeMap),
      ),
      // The front door is the sign-in page for everyone: a signed-out visitor
      // signs in, and a saved session still jumps to the home
      // (restoreSavedSession). The onboarding screen is gone: an old /welcome
      // link goes to the home screen and nothing opens it by itself.
      initialRoute: AuthFeature.loginRoute,
      // Builder only: an unknown address gets a real not-found page.
      // MaterialApp tries the routes table first; only an address that is in
      // no table lands here (also when it is the first address, e.g. a typed
      // URL), so it gets a real not-found page instead of a blank screen.
      // A generated app has no not-found page: an address it does not
      // contain (a feature the server closed, an old link) lands home, so an
      // end user never meets an error screen for a screen that is off.
      onGenerateRoute: BuildConfig.isGenerated
          ? (settings) => _homeInsteadOf(settings, routeMap)
          : (settings) {
              // The app's admin pages are linkable: #/apps/<appId>/<page>.
              final legacy = AppLink.parse(settings.name);
              final dashboardName = legacy?.admin == true
                  ? appDashboardRoute(legacy!.appId)
                  : settings.name;
              final storeRoute = StoreRoute.parse(dashboardName);
              if (storeRoute != null) {
                // A dashboard link opened cold is remembered like an app
                // link: the session start sends the owner to it, and without
                // this the page he asked for was replaced by home. `??=` keeps
                // the deepest address: booting `/apps/<id>/overview` builds
                // `/apps` and `/apps/<id>` too (see _guarded).
                if (_sessionUserId == null) _pendingLink ??= dashboardName;
                // The page reads the app list; a cold link has to bind the
                // account first, or the store never loads and the page spins.
                final uid = _sessionUserId;
                if (uid != null) AppsStore.instance.bindUser(uid);
                // A cold deep link with no session drew this page and nothing
                // in it: the address stayed, there was no sign-in and no
                // message (23 Dec 2026). Ask for a session instead, and the
                // pending link above sends him back here afterwards.
                if (uid == null &&
                    PreviewSession.userId == null &&
                    widget.features.whereType<AuthFeature>().isNotEmpty) {
                  return _signInRoute(
                    settings,
                    PlatformLoginNotice.signInToOpen,
                  );
                }
                return MaterialPageRoute<void>(
                  settings: dashboardName == settings.name
                      ? settings
                      : RouteSettings(
                          name: dashboardName,
                          arguments: settings.arguments,
                        ),
                  builder: (_) => DashStorePage(
                    route: storeRoute,
                    store: AppsStore.instance,
                  ),
                );
              }
              // The app's own page, `#/apps/<appId>`: the dashboard's «التطبيق»
              // row opens it, and before this it landed on a not-found page.
              final appPageId = _appPageId(settings.name);
              if (appPageId != null) {
                final uid = _sessionUserId;
                if (uid == null &&
                    PreviewSession.userId == null &&
                    widget.features.whereType<AuthFeature>().isNotEmpty) {
                  // Same as a dashboard link: keep the address, ask for a
                  // session, and come back to it after signing in.
                  _pendingLink ??= settings.name;
                  return _signInRoute(
                    settings,
                    PlatformLoginNotice.signInToOpen,
                  );
                }
                if (uid != null) AppsStore.instance.bindUser(uid);
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => DashAppDetailsPage(
                    features: widget.features,
                    store: AppsStore.instance,
                    appId: appPageId,
                  ),
                );
              }
              return _platformRoute(settings);
            },
      routes: {
        ..._guarded(routeMap),
        // Deep link to a preview: the same iframe panel, on its own page.
        for (final e in previewTabs.entries)
          '/preview/${e.key}': (ctx) => EmbeddedPreviewPage(templateId: e.key),
        // The platform's own sign-in (Aeline). Generated apps keep the auth
        // feature's screen: this page is builder-only.
        if (!BuildConfig.isGenerated &&
            widget.features.whereType<AuthFeature>().isNotEmpty)
          AuthFeature.loginRoute: (_) => PlatformLoginPage(
            auth: widget.features.whereType<AuthFeature>().first,
            notice: _loginNotice,
          ),
        if (!BuildConfig.isGenerated &&
            widget.features.whereType<AuthFeature>().isNotEmpty)
          AuthFeature.registerRoute: (_) => PlatformRegisterPage(
            auth: widget.features.whereType<AuthFeature>().first,
          ),
        ..._guarded({
          '/home': (_) => BuildConfig.isGenerated
              ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
              : PlatformHomePage(features: widget.features),
          // The client's apps (the former home page, unchanged).
          // The onboarding screen is gone (his decision, 20 Dec). An old link
          // to it opens the home screen, and a signed-out visitor meets the
          // sign-in page there like on any other platform screen.
          '/welcome': (_) => BuildConfig.isGenerated
              ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
              : PlatformHomePage(features: widget.features),
          '/apps': (_) => BuildConfig.isGenerated
              ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
              : DashAppsPage(
                  features: widget.features,
                  store: AppsStore.instance,
                ),
          '/components': (_) => BuildConfig.isGenerated
              ? ComponentsScreen(features: _enabled, appName: BuildConfig.title)
              : ComponentsScreen(features: widget.features),
        }),
      },
    );
  }
}

/// Where a finished sign-in lands: the app the person was opening, or his own
/// apps. Never '/home': that is the public landing page, and landing there
/// after signing in is what made a completed sign-in look like no sign-in.
String afterSignInRoute(String? pending) => pending ?? '/apps';

/// Remembers the last address the platform showed, so a session that ends
/// under a visitor can send him back to it after he signs in again.
class _RouteTracker extends NavigatorObserver {
  _RouteTracker(this._note);

  final void Function(String name) _note;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _record(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _record(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _record(previousRoute);

  void _record(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name == null || name.isEmpty) return;
    // The front doors are not somewhere to come back to.
    if (name == AuthFeature.loginRoute || name == AuthFeature.registerRoute) {
      return;
    }
    _note(name);
  }
}

/// Sends the app to [target] without drawing anything in between. Used for an
/// address the generated app does not contain: no text, no error, just home.
class _GoHome extends StatefulWidget {
  const _GoHome({required this.target});

  final String? target;

  @override
  State<_GoHome> createState() => _GoHomeState();
}

class _GoHomeState extends State<_GoHome> {
  @override
  void initState() {
    super.initState();
    final target = widget.target;
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(target, (_) => false);
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The previewed app's own auth screens (`?screen=login`): the login, the
/// register and «نسيت كلمة المرور», over the app's own customer pool.
class PreviewAuthScreens extends StatelessWidget {
  const PreviewAuthScreens({super.key, required this.auth});

  final AuthFeature auth;

  @override
  Widget build(BuildContext context) => MaterialApp(
    key: const Key('preview.auth'),
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: AppTheme.light(),
    initialRoute: AuthFeature.loginRoute,
    routes: {
      ...auth.routes,
      // The connector sends a signed-in customer to '/home'; the preview has
      // no app shell behind the sign-in screens, so it says who is signed in
      // and offers the sign-out the loop needs.
      '/home': (_) => PreviewSignedIn(auth: auth),
    },
  );
}

/// What the sign-in preview shows once a customer is signed in: who it is, and
/// «تسجيل الخروج» to go back to the login. The app itself goes to its own home.
class PreviewSignedIn extends StatelessWidget {
  const PreviewSignedIn({super.key, required this.auth});

  final AuthFeature auth;

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthState>(
    bloc: auth.cubit,
    builder: (context, state) {
      final email = state is AuthSignedIn ? state.session.email : null;
      return MidnightScaffold(
        tint: MidnightTint.app,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تم تسجيل الدخول',
                key: const Key('preview.signedIn'),
                style: TextStyle(color: Midnight.ink, fontSize: 16),
              ),
              if (email != null) ...[
                const SizedBox(height: 6),
                Text(
                  email,
                  style: TextStyle(color: Midnight.muted, fontSize: 12.5),
                ),
              ],
              const SizedBox(height: 14),
              TextButton(
                key: const Key('preview.signOut'),
                onPressed: () => auth.cubit.signOut(),
                child: Text(
                  'تسجيل الخروج',
                  style: TextStyle(color: Midnight.action, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// The screen a cold boot shows while the saved session is being read.
/// It is the app's own background with the same spinner the platform uses,
/// so a visitor sees the app starting, not a flash of the sign-in page.
class SessionRestoringPage extends StatelessWidget {
  const SessionRestoringPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF7F8FA),
      body: Center(
        child: SizedBox(
          width: 26,
          height: 26,
          child: CircularProgressIndicator(strokeWidth: 2.6),
        ),
      ),
    );
  }
}
