import 'package:app_core/app_core.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_api.dart';
import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'admin_pages.dart';
import 'booking_admin_pages.dart';
import 'booking_deposits_page.dart';
import 'settings_page.dart';
import 'owner_pages.dart';
import 'menu_admin_pages.dart';
import 'password_resets_page.dart';
import 'store_banners_page.dart';
import 'store_categories_page.dart';
import 'store_notifications_page.dart';
import 'store_payments_page.dart';
import 'feature_settings_page.dart';
import 'store_shipping_cities_page.dart';
import 'store_support_page.dart';
import 'store_products_page.dart';

/// The screens the dashboard gained over the app's own admin endpoints: the
/// store's content, the bookings it took, its coupons and its loyalty members,
/// and the two settings pages.
enum StorePageKind {
  products('products', 'المنتجات'),
  categories('categories', 'الأقسام'),
  banners('banners', 'البنرات'),
  bookings('bookings', 'الحجوزات'),
  bookingDeposits('booking-deposits', 'دفعات العربون'),
  bookingSettings('booking-settings', 'إعدادات الحجز'),
  bookingChats('booking-chats', 'استفسارات الحجز'),
  bookingReminders('booking-reminders', 'تذكيرات الحجز'),
  specialties('specialties', 'التخصصات'),
  venues('venues', 'الفروع'),
  services('services', 'الخدمات'),
  specialists('specialists', 'الأخصائيين'),
  coupons('coupons', 'الكوبونات'),
  loyalty('loyalty', 'الولاء'),
  notifications('notifications', 'الإشعارات'),
  support('support', 'الدعم'),
  passwordResets('password-resets', 'استعادة كلمة المرور'),
  shippingCities('shipping-cities', 'مدن التوصيل'),
  payments('payments', 'إعدادات الدفع'),
  overview('overview', 'المتابعة'),
  ordersAdmin('orders-admin', 'الطلبات'),
  prescriptions('prescriptions', 'الروشتات'),
  customersAdmin('customers', 'العملاء'),
  reportsAdmin('reports', 'التقارير'),
  reviewsAdmin('reviews', 'المراجعات'),
  features('features', 'إعدادات الميزات'),
  settings('settings', 'إعدادات اللوحة');

  const StorePageKind(this.segment, this.label);

  final String segment;
  final String label;

  /// The word this app uses for the page.
  ///
  /// A restaurant keeps a menu, not products, and the same surface carries
  /// both. The template decides the word, never the data: an app built on the
  /// restaurant catalog says المنيو, a store app keeps المنتجات.
  String labelFor(AppProject app) {
    final restaurant =
        app.components.contains('catalog') &&
        !app.components.contains('store_catalog');
    if (!restaurant) return label;
    return switch (this) {
      StorePageKind.products => 'المنيو',
      StorePageKind.categories => 'أقسام المنيو',
      _ => label,
    };
  }

  static StorePageKind? bySegment(String s) {
    for (final k in values) {
      if (k.segment == s) return k;
    }
    return null;
  }

  /// The features that bring this page: the page exists when the app carries
  /// one of them. The app's feature list is the only thing the dashboard knows
  /// about it, so nothing else may decide what the owner sees.
  ///
  /// Empty means the page is not a feature surface at all («المتابعة» and the
  /// dashboard's own settings), not that every app gets it.
  Set<String> get featureIds => switch (this) {
    StorePageKind.products || StorePageKind.categories => _catalogIds,
    StorePageKind.banners => const {'banners'},
    // The bookings the app took: whichever booking features it composed.
    StorePageKind.bookings ||
    StorePageKind.bookingSettings => _bookingIds,
    // The deposits a booking took up front: the bookings endpoint itself,
    // filtered to the rows that carry one.
    StorePageKind.bookingDeposits => const {'booking_payment'},
    StorePageKind.bookingChats => const {'booking_chat'},
    StorePageKind.bookingReminders => const {'booking_reminders'},
    // What the booking app offers: the catalog behind the bookable services,
    // and the branches behind its venues.
    StorePageKind.specialties ||
    StorePageKind.services ||
    StorePageKind.specialists => const {'booking_catalog'},
    StorePageKind.venues => const {'booking_branches', 'booking_catalog'},
    StorePageKind.coupons => _couponIds,
    StorePageKind.loyalty => const {'loyalty'},
    StorePageKind.notifications => const {'notifications'},
    StorePageKind.support => _supportIds,
    // The customers who asked for a new password: an app whose customers sign
    // in is the one that has any.
    StorePageKind.passwordResets => const {'auth'},
    // Delivery cities configure a cart that delivers.
    StorePageKind.shippingCities => _cartIds,
    StorePageKind.payments => _paymentIds,
    StorePageKind.ordersAdmin => _orderIds,
    // The prescriptions customers send with an order: the same orders, kept
    // to the ones that carry one.
    StorePageKind.prescriptions => const {'prescription'},
    // Every account that signed up belongs to an app that has accounts.
    StorePageKind.customersAdmin => const {'auth'},
    // The counts the owner reports on: whatever the app actually took.
    StorePageKind.reportsAdmin => _commerceIds,
    StorePageKind.reviewsAdmin => _reviewIds,
    // Not feature surfaces: the numbers, the app's own settings and the
    // settings of the features it carries (which shows every installed
    // feature, so it has no feature of its own to depend on).
    StorePageKind.overview ||
    StorePageKind.settings ||
    StorePageKind.features => const {},
  };

  /// Whether the app has the surface behind this page. A hidden page is not
  /// reachable by a direct link either: the address answers «مش مفعّلة».
  bool showsFor(AppProject app) {
    if (_alwaysShown.contains(this)) return true;
    final ids = featureIds;
    return ids.isNotEmpty && app.components.any(ids.contains);
  }

  /// The two pages every dashboard has because they are not features.
  static const _alwaysShown = {
    StorePageKind.overview,
    StorePageKind.features,
    StorePageKind.settings,
  };
}

/// Whether the app has the surface a page needs, asked by the pages that read
/// numbers instead of owning a route of their own.
bool appHasOrders(AppProject app) => _hasAny(app, _orderIds);
bool appHasBookings(AppProject app) => _hasAny(app, _bookingIds);
bool appHasReviews(AppProject app) => _hasAny(app, _reviewIds);
bool appHasCustomers(AppProject app) => _hasAny(app, const {'auth'});

bool _hasAny(AppProject app, Set<String> ids) =>
    ids.isNotEmpty && app.components.any(ids.contains);

/// The feature ids that bring the same page, one set per surface.
const Set<String> _catalogIds = {'catalog', 'store_catalog'};
const Set<String> _couponIds = {'coupons', 'store_coupons'};
const Set<String> _supportIds = {'support', 'store_support'};
const Set<String> _orderIds = {'orders', 'store_orders'};
// A store carries its own reviews (store_catalog): measured on the QA store,
// a customer wrote one and the dashboard had no page to show it on.
const Set<String> _reviewIds = {'rating', 'booking_rating', 'store_catalog'};
const Set<String> _cartIds = {'cart', 'store_cart'};
const Set<String> _paymentIds = {'payment', 'store_payment'};
const Set<String> _bookingIds = {
  'my_bookings',
  'booking_catalog',
  'booking_flow',
  'booking_chat',
  'booking_rating',
  'booking_reminders',
  'booking_search',
  'booking_branches',
};
const Set<String> _commerceIds = {..._orderIds, ..._bookingIds};

/// The dashboard ids (`assets/dashboard/sections.json`) that feed each page.
///
/// The owner's customization is saved under those ids — `settings.dashboard`
/// carries `{order, hidden, labels}` keyed by them — so a page that wants the
/// customization has to know which ids it answers to. A list, not one id,
/// because the same page comes from more than one feature: a menu's products
/// are `catalog.items` and a store's are `store_catalog.products`, and both
/// draw «المنتجات».
///
/// An empty list is a decision, not a gap: coupons, notifications, support,
/// the dashboard's own settings and the rest have no section in that file, so
/// the customizer never saves anything for them and there is nothing to read.
const Map<StorePageKind, List<String>> storePageIds = {
  StorePageKind.products: ['store_catalog.products', 'catalog.items'],
  StorePageKind.categories: [
    'store_catalog.categories',
    'catalog.categories',
  ],
  StorePageKind.banners: ['banners.banners'],
  StorePageKind.bookings: [],
  StorePageKind.bookingDeposits: ['booking_payment.booking_deposits'],
  StorePageKind.bookingSettings: [],
  StorePageKind.bookingChats: [],
  StorePageKind.bookingReminders: [],
  StorePageKind.specialties: ['booking_branches.specialties'],
  StorePageKind.venues: ['booking_branches.venues'],
  StorePageKind.services: ['booking_catalog.services'],
  StorePageKind.specialists: ['booking_catalog.specialists'],
  StorePageKind.coupons: [],
  StorePageKind.loyalty: [],
  StorePageKind.notifications: [],
  StorePageKind.support: [],
  StorePageKind.passwordResets: [],
  StorePageKind.shippingCities: [],
  StorePageKind.payments: [],
  StorePageKind.overview: [],
  StorePageKind.ordersAdmin: ['orders.orders', 'store_orders.orders'],
  StorePageKind.prescriptions: ['prescription.prescriptions'],
  StorePageKind.customersAdmin: [],
  StorePageKind.reportsAdmin: [],
  StorePageKind.reviewsAdmin: [],
  StorePageKind.features: [],
  StorePageKind.settings: [],
};

/// One line of the app dashboard's menu: the page and the word the owner gave
/// it, or the feature's own word when he gave none.
class StoreNavItem {
  const StoreNavItem(this.kind, this.label);

  final StorePageKind kind;
  final String label;
}

/// The dashboard's menu for [app], read from the app's features and from the
/// customization the owner saved in `settings.dashboard`.
///
/// The pages the app has are the pages its features bring; then the owner's
/// `hidden` removes some, his `labels` renames some, and his `order` puts the
/// ones it names first in his sequence while the rest keep their place after
/// it — the same three rules `resolveDashboard` applies to the shell, so the
/// sidebar and the dashboard can no longer disagree.
List<StoreNavItem> storeNavItems(AppProject app) {
  // The order the pages have always had: «المتابعة» opens the menu and the
  // dashboard's own settings close it, everything else in the enum's order.
  final base = <StorePageKind>[
    if (StorePageKind.overview.showsFor(app)) StorePageKind.overview,
    for (final k in StorePageKind.values)
      if (k != StorePageKind.overview &&
          k != StorePageKind.settings &&
          k.showsFor(app))
        k,
    if (StorePageKind.settings.showsFor(app)) StorePageKind.settings,
  ];

  final dashboard = app.settings['dashboard'];
  final custom = dashboard is Map ? dashboard : const {};
  List<String> strings(Object? v) =>
      v is List ? v.whereType<String>().toList() : const [];
  final order = strings(custom['order']);
  final hidden = strings(custom['hidden']).toSet();
  final labels = custom['labels'];

  // The pages the saved order names, in the saved sequence. An id that feeds
  // no page the app has is skipped, so a leftover id from a removed feature
  // cannot push anything around.
  final ordered = <StorePageKind>[];
  for (final id in order) {
    for (final k in base) {
      if (ordered.contains(k)) continue;
      if ((storePageIds[k] ?? const []).contains(id)) ordered.add(k);
    }
  }
  final kinds = [
    ...ordered,
    ...base.where((k) => !ordered.contains(k)),
  ];

  final out = <StoreNavItem>[];
  for (final k in kinds) {
    final ids = storePageIds[k] ?? const <String>[];
    if (ids.any(hidden.contains)) continue;
    String? saved;
    if (labels is Map) {
      for (final id in ids) {
        final text = labels[id];
        if (text is String && text.trim().isNotEmpty) {
          saved = text.trim();
          break;
        }
      }
    }
    out.add(StoreNavItem(k, saved ?? k.labelFor(app)));
  }
  return out;
}

/// `#/apps/<appId>/<page>`. Anything else is not a store page.
class StoreRoute {
  const StoreRoute(this.appId, this.kind, {this.category});

  final String appId;
  final StorePageKind kind;

  /// A category the products page opens narrowed to, from «افتح المنتجات».
  final String? category;

  String get routeName => '/apps/$appId/${kind.segment}';

  static StoreRoute? parse(String? name) {
    if (name == null) return null;
    final pieces = name.split('?');
    final parts = pieces.first.split('/').where((s) => s.isNotEmpty).toList();
    if (parts.length != 3 || parts[0] != 'apps') return null;
    final kind = StorePageKind.bySegment(parts[2]);
    if (kind == null) return null;
    String? category;
    if (pieces.length > 1) {
      for (final pair in pieces[1].split('&')) {
        final i = pair.indexOf('=');
        if (i > 0 && pair.substring(0, i) == 'category') {
          category = Uri.decodeComponent(pair.substring(i + 1));
        }
      }
    }
    return StoreRoute(parts[1], kind, category: category);
  }
}

/// The app sells something: it carries a cart or a checkout, so the delivery
/// cities and the payment switch have something to configure.
bool sells(AppProject app) => app.components.any(
  (c) => const {
    'store_cart',
    'cart',
    'store_payment',
    'payment',
    'store_orders',
    'orders',
  }.contains(c),
);

/// The app takes bookings, so it manages the venues, services and specialists
/// its customers book.
bool takesBookings(AppProject app) =>
    app.components.contains('my_bookings') ||
    app.components.any((c) => c.startsWith('booking'));

/// The app keeps a restaurant menu: it carries `catalog` and not the store's
/// `store_catalog`. The menu lives on the `restaurant-admin` endpoints, which
/// are not the tables a store app writes, so the pages pick by this, never by
/// the template's name.
bool keepsMenu(AppProject app) =>
    app.components.contains('catalog') &&
    !app.components.contains('store_catalog');

/// The shell every store page opens in: the app's name on top, the five pages
/// down the side, the page itself in the middle.
class DashStorePage extends StatefulWidget {
  const DashStorePage({super.key, required this.route, required this.store});

  final StoreRoute route;
  final AppsStore store;

  @override
  State<DashStorePage> createState() => _DashStorePageState();
}

class _DashStorePageState extends State<DashStorePage> {
  @override
  void initState() {
    super.initState();
    final store = widget.store;
    if (!store.loaded && !store.loading) {
      Future.microtask(store.load);
    }
  }

  void _go(StorePageKind kind) {
    Navigator.of(context)
        .pushReplacementNamed(StoreRoute(widget.route.appId, kind).routeName);
  }

  void _back(AppProject? app) {
    if (app == null) {
      Navigator.of(context).pushNamedAndRemoveUntil('/apps', (_) => false);
      return;
    }
    Navigator.of(context).pushReplacementNamed('/apps/${app.id}');
  }

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final store = widget.store;
        final app = store.byId(widget.route.appId);
        if (app == null) {
          return PuiScaffold(
            child: Center(
              child: store.loading ||
                      (!store.loaded && store.loadError == null)
                  ? const CircularProgressIndicator()
                  : StoreMessage(
                      t: t,
                      text: store.loadError ?? 'هذا التطبيق غير موجود في حسابك.',
                      action: 'رجوع',
                      onAction: () => _back(null),
                    ),
            ),
          );
        }
        if (!widget.route.kind.showsFor(app)) {
          return PuiScaffold(
            child: Center(
              child: StoreMessage(
                t: t,
                text: 'هذه الميزة غير مفعّلة على هذا التطبيق، فهذه الصفحة غير موجودة فيه. فعّلها من إعدادات التطبيق.',
                action: 'رجوع للتطبيق',
                onAction: () => _back(app),
              ),
            ),
          );
        }
        final width = MediaQuery.sizeOf(context).width;
        final wide = width >= 900;
        final body = _bodyFor(app);
        return PuiScaffold(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  t: t,
                  app: app,
                  kind: widget.route.kind,
                  onBack: () => _back(app),
                ),
                const SizedBox(height: 20),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 220,
                        child: _Nav(
                          t: t,
                          app: app,
                          current: widget.route.kind,
                          onGo: _go,
                          onApp: () => _back(app),
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(child: body),
                    ],
                  )
                else ...[
                  _Nav(
                    t: t,
                    app: app,
                    current: widget.route.kind,
                    onGo: _go,
                    onApp: () => _back(app),
                  ),
                  const SizedBox(height: 20),
                  body,
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bodyFor(AppProject app) => switch (widget.route.kind) {
    StorePageKind.products => keepsMenu(app)
        ? DashMenuItemsPage(
            t: Dash.of(context),
            app: app,
            store: widget.store,
            categoryFilter: widget.route.category,
          )
        : DashStoreProductsPage(
            t: Dash.of(context),
            app: app,
            store: widget.store,
            categoryFilter: widget.route.category,
          ),
    StorePageKind.categories => keepsMenu(app)
        ? DashMenuCategoriesPage(
            t: Dash.of(context),
            app: app,
            store: widget.store,
          )
        : DashStoreCategoriesPage(
            t: Dash.of(context),
            app: app,
            store: widget.store,
          ),
    StorePageKind.banners => DashStoreBannersPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.passwordResets => DashPasswordResetsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.services => DashServicesAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.specialists => DashSpecialistsAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.venues => DashVenuesAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.specialties => DashSpecialtiesAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.bookingChats => DashBookingChatsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.bookingReminders => DashBookingRemindersPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.bookingSettings => DashBookingSettingsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.bookingDeposits => DashBookingDepositsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.prescriptions => DashOrdersAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
      onlyWithPrescription: true,
    ),
    StorePageKind.bookings => DashOwnerBookingsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.coupons => DashOwnerCouponsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.loyalty => DashOwnerLoyaltyPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.support => DashSupportInboxPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.notifications => DashStoreNotificationsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.shippingCities => DashStoreShippingCitiesPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.payments => DashStorePaymentsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.reviewsAdmin => DashReviewsAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.reportsAdmin => DashReportsAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.customersAdmin => DashCustomersAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.ordersAdmin => DashOrdersAdminPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.overview => DashOverviewPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.features => DashFeatureSettingsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
    StorePageKind.settings => DashSettingsPage(
      t: Dash.of(context),
      app: app,
      store: widget.store,
    ),
  };
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.t,
    required this.app,
    required this.kind,
    required this.onBack,
  });

  final Dash t;
  final AppProject app;
  final StorePageKind kind;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // Named: measured on the live owner dashboard, this arrow reached the
      // accessibility tree as a button with no name at all.
      Semantics(
        button: true,
        label: 'رجوع',
        child: InkWell(
          onTap: onBack,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(Icons.arrow_forward, size: 20, color: t.muted),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.name, style: t.a(22)),
            const SizedBox(height: 4),
            Text(kind.labelFor(app), style: t.p(12, FontWeight.w400, t.muted)),
          ],
        ),
      ),
    ],
  );
}

class _Nav extends StatelessWidget {
  const _Nav({
    required this.t,
    required this.app,
    required this.current,
    required this.onGo,
    required this.onApp,
  });

  final Dash t;
  final AppProject app;
  final StorePageKind current;
  final void Function(StorePageKind) onGo;
  final VoidCallback onApp;

  @override
  Widget build(BuildContext context) {
    // المتابعة opens the dashboard and its settings close it, and the owner's
    // own order, names and hidden pages come from settings.dashboard: this
    // menu used to draw the enum's order and the features' own words while the
    // customizer saved his choices where nothing read them.
    final items = storeNavItems(app);
    return Container(
      decoration: BoxDecoration(
        color: t.panel,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _row('التطبيق', current: false, onTap: onApp),
          for (final item in items)
            _row(
              item.label,
              current: item.kind == current,
              onTap: () => onGo(item.kind),
            ),
        ],
      ),
    );
  }

  Widget _row(
    String label, {
    required bool current,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: current ? null : onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
          color: current ? t.field : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.p(
                  12.5,
                  current ? FontWeight.w600 : FontWeight.w400,
                  current ? t.ink : t.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A centered sentence with one way out. Used for the pages that cannot show
/// their content (a missing app, a page the app does not have).
class StoreMessage extends StatelessWidget {
  const StoreMessage({
    super.key,
    required this.t,
    required this.text,
    this.action,
    this.onAction,
  });

  final Dash t;
  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        text,
        textAlign: TextAlign.center,
        style: t.p(12.5, FontWeight.w400, t.muted),
      ),
      if (action != null && onAction != null) ...[
        const SizedBox(height: 14),
        PuiButton(label: action!, onPressed: onAction, ghost: true),
      ],
    ],
  );
}

/// A red bar with the server's own message. Every page uses it for a failure,
/// and the caller decides what to reload.
void storeSnack(BuildContext context, String message, {bool ok = false}) {
  final t = Dash.of(context);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        backgroundColor: ok ? const Color(0xFF1F6F4A) : const Color(0xFF8C1D18),
        duration: const Duration(seconds: 4),
        content: Text(
          message,
          style: t.p(12.5, FontWeight.w400, const Color(0xFFFFFFFF)),
        ),
      ),
    );
}

/// The server's message for a failed call, verbatim, and the code for the
/// caller that needs to branch on it.
/// The line the page shows for a failure. A server answer carries a `code`, so
/// its `message` goes through as written; anything without one (a parse or a
/// transport failure) is ours, and an internal English string never reaches the
/// screen.
String storeErrorMessage(Object e) {
  if (e is! ApiException) return 'تعذّر الوصول إلى السيرفر. جرّب مجددًا.';
  final code = e.code ?? '';
  // The server answers in English: say the same thing in the owner's words.
  const known = <String, String>{
    'STORE_NOT_EMPTY':
        'الكتالوج التجريبي يُنزَّل على متجر فارغ فقط. هذا المتجر فيه أقسام بالفعل.',
    'CITY_EXISTS': 'هذه المدينة مضافة بالفعل.',
    'INVALID_CITY_NAME': 'اكتب اسم المدينة الأول.',
    'INVALID_CITY_PRICE': 'سعر التوصيل لازم يكون رقم صفر أو أكبر.',
    'CITY_NOT_FOUND': 'هذه المدينة غير موجودة. حدّث الصفحة وجرّب مجددًا.',
    'CITY_REQUIRED': 'اختار مدينة التوصيل الأول.',
  };
  final said = known[code];
  if (said != null) return said;
  if (code.isEmpty || e.message.isEmpty) return 'حدث خطأ غير متوقع. جرّب مجددًا.';
  return e.message;
}

String? storeErrorCode(Object e) => e is ApiException ? e.code : null;

/// `حذف ...؟` behind a confirm. True only when the person pressed the
/// destructive word.
Future<bool> storeConfirm(
  BuildContext context, {
  required String title,
  required String confirm,
  String cancel = 'إلغاء',
}) async {
  final t = Dash.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (ctx) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: t.panel,
        title: Text(title, style: t.a(16)),
        content: const SizedBox.shrink(),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(cancel, style: t.p(12.5, FontWeight.w400, t.muted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirm,
              style: t.p(12.5, FontWeight.w600, const Color(0xFF8C1D18)),
            ),
          ),
        ],
      ),
    ),
  );
  return answer ?? false;
}

/// The pager under every list: `‹ 1 2 3 ›` and «عرض X من Y».
class StorePager extends StatelessWidget {
  const StorePager({
    super.key,
    required this.t,
    required this.page,
    required this.size,
    required this.total,
    required this.onPage,
  });

  final Dash t;
  final int page;
  final int size;
  final int total;
  final void Function(int) onPage;

  @override
  Widget build(BuildContext context) {
    final pages = total <= 0 ? 1 : ((total + size - 1) ~/ size);
    final first = total == 0 ? 0 : page * size + 1;
    final last = (page * size + size).clamp(0, total);
    return Row(
      children: [
        Text(
          'عرض ${dashDigits('$first')} من ${dashDigits('$total')}',
          style: t.p(11.5, FontWeight.w400, t.muted),
        ),
        const Spacer(),
        if (pages > 1) ...[
          _pageButton(t, '‹', page > 0 ? () => onPage(page - 1) : null),
          for (var i = 0; i < pages; i++)
            if (i == page || (i - page).abs() <= 1 || i == pages - 1)
              _pageButton(
                t,
                dashDigits('${i + 1}'),
                i == page ? null : () => onPage(i),
                current: i == page,
              ),
          _pageButton(t, '›', last < total ? () => onPage(page + 1) : null),
        ],
      ],
    );
  }

  Widget _pageButton(
    Dash t,
    String label,
    VoidCallback? onTap, {
    bool current = false,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      width: 30,
      height: 30,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: current ? t.field : null,
        border: Border.all(color: t.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        label,
        style: t.p(
          11.5,
          current ? FontWeight.w600 : FontWeight.w400,
          current ? t.ink : t.muted,
        ),
      ),
    ),
  );
}

/// A labelled field for the page forms. The error line under it is the
/// server's own message, so the person sees the same words the API used.
class StoreField extends StatelessWidget {
  const StoreField({
    super.key,
    required this.t,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.multiline = false,
    this.keyboard,
    this.required = false,
  });

  final Dash t;
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final bool multiline;
  final TextInputType? keyboard;
  final bool required;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Text(label, style: t.p(11.5, FontWeight.w600, t.ink)),
          if (required) Text(' *', style: t.p(11.5, FontWeight.w600, t.accent)),
        ],
      ),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
          color: t.field,
          border: Border.all(
            color: error == null ? t.line : const Color(0xFF8C1D18),
          ),
          borderRadius: BorderRadius.circular(2),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        // The label above is drawn text, not the field's own: without this a
        // screen reader met a bare «textbox» and could not tell the coupon's
        // code from its title, or the notification's title from its body
        // (measured on the live owner dashboard).
        child: Semantics(
          label: label,
          child: TextField(
            controller: controller,
            maxLines: multiline ? 4 : 1,
            keyboardType: keyboard,
            style: t.p(12.5, FontWeight.w400, t.ink),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: hint,
              hintStyle: t.p(12, FontWeight.w400, t.muted),
            ),
          ),
        ),
      ),
      if (error != null) ...[
        const SizedBox(height: 4),
        Text(error!, style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18))),
      ],
    ],
  );
}

/// The image field: pick a file, upload it first, keep the returned URL. The
/// picture the server would serve is what the preview shows.
class StoreImageField extends StatefulWidget {
  const StoreImageField({
    super.key,
    required this.t,
    required this.label,
    required this.url,
    required this.onChanged,
    required this.upload,
    this.ratio,
  });

  final Dash t;
  final String label;
  final String? url;
  final ValueChanged<String?> onChanged;

  /// Uploads the bytes and answers the URL the record stores.
  final Future<String> Function(
    List<int> bytes,
    String filename,
    String contentType,
  )
  upload;
  final double? ratio;

  @override
  State<StoreImageField> createState() => _StoreImageFieldState();
}

class _StoreImageFieldState extends State<StoreImageField> {
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    if (_busy) return;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      setState(() => _error = 'الصورة أكبر من ٥ ميجا. اختار صورة أصغر.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final name = picked.name.isEmpty ? 'image.png' : picked.name;
      final type = picked.mimeType ?? _typeOf(name);
      final url = await widget.upload(bytes, name, type);
      if (!mounted) return;
      widget.onChanged(url);
      setState(() => _busy = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = storeErrorMessage(e);
      });
    }
  }

  static String _typeOf(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/png';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final url = widget.url ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: t.p(11.5, FontWeight.w600, t.ink)),
        const SizedBox(height: 6),
        Row(
          children: [
            Container(
              width: widget.ratio == null ? 48 : 96,
              height: widget.ratio == null ? 48 : 96 / (widget.ratio ?? 1),
              decoration: BoxDecoration(
                color: t.field,
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(2),
              ),
              clipBehavior: Clip.antiAlias,
              child: url.isEmpty
                  ? Icon(Icons.image_outlined, size: 20, color: t.muted)
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(
                        Icons.broken_image_outlined,
                        size: 18,
                        color: t.muted,
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            PuiButton(
              label: url.isEmpty ? 'اختار صورة' : 'تغيير',
              onPressed: _busy ? null : _pick,
              loading: _busy,
              ghost: true,
            ),
            if (url.isNotEmpty) ...[
              const SizedBox(width: 8),
              PuiButton(
                label: 'إزالة',
                onPressed: _busy ? null : () => widget.onChanged(null),
                ghost: true,
              ),
            ],
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 4),
          Text(
            _error!,
            style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
          ),
        ],
      ],
    );
  }
}

/// A list of short strings typed one at a time and added with Enter.
class StoreChipsField extends StatefulWidget {
  const StoreChipsField({
    super.key,
    required this.t,
    required this.label,
    required this.values,
    required this.onChanged,
    this.hint,
  });

  final Dash t;
  final String label;
  final List<String> values;
  final ValueChanged<List<String>> onChanged;
  final String? hint;

  @override
  State<StoreChipsField> createState() => _StoreChipsFieldState();
}

class _StoreChipsFieldState extends State<StoreChipsField> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add() {
    final v = _c.text.trim();
    if (v.isEmpty) return;
    if (widget.values.contains(v)) {
      _c.clear();
      return;
    }
    widget.onChanged([...widget.values, v]);
    _c.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: t.p(11.5, FontWeight.w600, t.ink)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: t.field,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          child: TextField(
            controller: _c,
            style: t.p(12.5, FontWeight.w400, t.ink),
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              border: InputBorder.none,
              isDense: true,
              hintText: widget.hint ?? 'اكتب واضغط Enter',
              hintStyle: t.p(12, FontWeight.w400, t.muted),
            ),
          ),
        ),
        if (widget.values.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final v in widget.values)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: t.shade,
                    border: Border.all(color: t.line),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(v, style: t.p(11.5, FontWeight.w400, t.ink)),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () =>
                            widget.onChanged([...widget.values]..remove(v)),
                        child: Icon(Icons.close, size: 14, color: t.muted),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// The admin endpoints, over the same client and session token the rest of the
/// dashboard uses. Null when the store has no HTTP api (a memory-only test
/// store), so a page can say so instead of throwing.
StoreAdminApi? adminApiOf(AppsStore store) {
  final api = store.api;
  return api is HttpAppsApi ? StoreAdminApi(api.client) : null;
}
