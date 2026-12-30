import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// The route of the "المزيد" tab. Not a feature route: the shell adds it
/// only when at least one entry below is composed into the app.
const String moreRoute = '/__more';

/// The unread notifications count, as the notifications feature last
/// reported it through `UnreadNotificationsChanged`. The shell only draws it
/// (the badge on the "الإشعارات" row): a build without that feature leaves it
/// at zero and the row shows no badge.
final ValueNotifier<int> unreadNotificationsCount = ValueNotifier<int>(0);

/// `٣` rather than `3`: the whole app counts in Arabic-Indic digits.
String arDigits(Object n) => n.toString().split('').map((c) {
  final i = int.tryParse(c);
  return i == null ? c : '٠١٢٣٤٥٦٧٨٩'[i];
}).join();

class MoreEntry {
  const MoreEntry(this.label, this.labelEn, this.icon, this.route);

  /// The row's words in Arabic, then in English: platform chrome, so it
  /// follows the app's language. A row with no English keeps its own word.
  final String label;
  final String labelEn;
  final IconData icon;
  final String route;

  String labelFor(bool arabic) => arabic ? label : labelEn;
}

/// Everything a store app can reach that has no tab of its own. Payment is
/// deliberately absent: the screen does not charge anything (R2-HON). An entry is
/// shown only when its route exists in the app, so a build never lists a
/// screen it does not contain. Routes are plain strings: the shell knows
/// route names, never feature code (rule 11).
const List<MoreEntry> storeMoreEntries = [
  // The store's own tabs (cart, orders) become rows: the store nav has four
  // tabs and these two have no tab of their own there.
  MoreEntry('طلباتي', 'My orders', Icons.receipt_long_rounded, '/store-orders'),
  MoreEntry('السلة', 'Cart', Icons.shopping_cart_rounded, '/store-cart'),
  MoreEntry('الإشعارات', 'Notifications', Icons.notifications_rounded, '/notifications'),
  MoreEntry('المفضلة', 'Favourites', Icons.favorite_rounded, '/store-favorites'),
  MoreEntry('الكوبونات', 'Coupons', Icons.local_offer_rounded, '/store-coupons'),
  MoreEntry('الدعم', 'Support', Icons.support_agent_rounded, '/store-support'),
  // The restaurant family's own screens. In the restaurant template they own
  // tabs; in an app composed on the blank template nothing else would reach
  // them, and a component the owner picked with no way in is a lie. Measured
  // live: a blank app with قائمة الطعام/الطلبات picked showed neither.
  MoreEntry('المنيو', 'Menu', Icons.restaurant_menu_rounded, '/catalog/menu'),
  MoreEntry('طلبات المطعم', 'Restaurant orders', Icons.receipt_rounded, '/orders'),
  MoreEntry('سلة المطعم', 'Restaurant cart', Icons.shopping_basket_rounded, '/cart'),
  MoreEntry('مفضلة المطعم', 'Restaurant favourites', Icons.favorite_border_rounded, '/favorites'),
  // Restaurant features that have no tab: without these rows a picked
  // coupons/support/addresses/loyalty/rating feature could not be opened.
  MoreEntry('عناويني', 'My addresses', Icons.location_on_rounded, '/addresses'),
  MoreEntry('الكوبونات', 'Coupons', Icons.local_offer_rounded, '/coupons'),
  MoreEntry('نقاط الولاء', 'Loyalty points', Icons.card_giftcard_rounded, '/loyalty'),
  MoreEntry('الدعم', 'Support', Icons.support_agent_rounded, '/support'),
  MoreEntry('التقييمات', 'Reviews', Icons.star_rounded, '/rating'),
  // Bookings features that have no tab.
  MoreEntry('بحث الحجوزات', 'Booking search', Icons.search_rounded, '/booking-search'),
  MoreEntry('الفروع', 'Branches', Icons.store_mall_directory_rounded, '/booking-branches'),
  MoreEntry('التذكيرات', 'Reminders', Icons.alarm_rounded, '/booking-reminders'),
  MoreEntry('دردشة الحجز', 'Booking chat', Icons.chat_bubble_rounded, '/booking-chat'),
  MoreEntry('المظهر', 'Appearance', Icons.brightness_6_rounded, '/theme-mode'),
  MoreEntry('الإعدادات', 'Settings', Icons.settings_rounded, '/settings'),
];

List<MoreEntry> moreEntriesFor(
  Iterable<String> routes, {
  Iterable<String> tabs = const [],
}) {
  final have = routes.toSet();
  // A route the shell already draws as a tab is not a row: the same screen
  // twice in one app is noise. Measured live on a blank app that carries the
  // menu family: «المنيو» came up as a tab and as a «المزيد» row, both going
  // to /catalog/menu.
  final onTab = tabs.toSet();
  // One row per label: the store and the restaurant families both name a
  // «الكوبونات» and a «الدعم», and an app that carried both would list the
  // same words twice with two different destinations.
  final seen = <String>{};
  return [
    for (final e in storeMoreEntries)
      if (have.contains(e.route) && !onTab.contains(e.route) && seen.add(e.label))
        e,
  ];
}

/// `{moreRoute: screen}` when the app has anything to list, else empty, so
/// `tabsWithRoutes` drops the tab by itself.
///
/// [onSignOut] is given only when the app has no profile feature (the profile
/// screen owns the sign-out button otherwise): the list then ends with a
/// sign-out row, so a signed-in customer can always leave. It alone is enough
/// to make the tab appear.
Map<String, WidgetBuilder> moreRoutes(
  Map<String, WidgetBuilder> routes, {
  VoidCallback? onSignOut,
  Iterable<String> tabs = const [],
}) {
  final entries = moreEntriesFor(routes.keys, tabs: tabs);
  if (entries.isEmpty && onSignOut == null) return const {};
  return {moreRoute: (_) => MoreScreen(entries: entries, onSignOut: onSignOut)};
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.entries, this.onSignOut});

  final List<MoreEntry> entries;

  /// Shown as the last row when not null.
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Midnight.bg,
        body: SafeArea(
          child: ListView(
            key: const Key('more_list'),
            padding: AppFrameInsets.list(
              context,
              maxWidth: 720,
              top: 16,
              bottom: 24,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'المزيد',
                  // A type token, not a bare TextStyle: the family comes from
                  // the design language, never from whatever theme is ambient.
                  style: MidnightType.section.copyWith(
                    fontSize: 22,
                    color: Midnight.ink,
                  ),
                ),
              ),
              MoreRows(entries: entries, onSignOut: onSignOut),
            ],
          ),
        ),
      ),
    );
  }
}

/// The rows themselves, in the approved language: hairlines instead of a card,
/// no shadow, one line per destination. Used by the "المزيد" list and by the
/// account tab of a template that has no "المزيد" tab.
class MoreRows extends StatelessWidget {
  const MoreRows({super.key, required this.entries, this.onSignOut});

  final List<MoreEntry> entries;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final e in entries) ...[
          // The inbox is the one destination that carries a count: unread
          // notifications, so the customer sees there is something to open
          // without walking into the screen first.
          if (e.route == '/notifications')
            ValueListenableBuilder<int>(
              valueListenable: unreadNotificationsCount,
              builder: (context, count, _) => _Row(
                key: Key('more_${e.route}'),
                icon: e.icon,
                label: e.labelFor(AppMoney.language.isArabic),
                badge: count,
                onTap: () => Navigator.of(context).pushNamed(e.route),
              ),
            )
          else
            _Row(
              key: Key('more_${e.route}'),
              icon: e.icon,
              label: e.labelFor(AppMoney.language.isArabic),
              onTap: () => Navigator.of(context).pushNamed(e.route),
            ),
          Divider(height: 1, thickness: 1, color: Midnight.line),
        ],
        if (onSignOut != null)
          _Row(
            key: const Key('more_sign_out'),
            icon: Icons.logout_rounded,
            label: AppMoney.language.isArabic ? 'تسجيل الخروج' : 'Sign out',
            onTap: onSignOut!,
          ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.icon,
    required this.label,
    this.badge = 0,
    this.onTap,
  });

  final IconData icon;
  final String label;

  /// A count drawn before the chevron; zero draws nothing.
  final int badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      // core-8 menu row: a 36 tile at 12 radius, the label at 13.5/700.
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Midnight.ink.withValues(alpha: .05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Midnight.line),
              ),
              child: Icon(icon, size: 18, color: Midnight.ink),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: MidnightType.bodyStrong.copyWith(
                  color: Midnight.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (badge > 0) ...[
              Container(
                key: const Key('more_notifications.badge'),
                constraints: const BoxConstraints(minWidth: 22),
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Midnight.brandInk,
                  borderRadius: BorderRadius.circular(MidnightAppRadius.pill),
                ),
                child: Text(
                  arDigits(badge),
                  style: TextStyle(
                    color: Midnight.brand,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    height: 1.2,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            // The package draws chevron_left as ">" here, so flip it: in RTL
            // the row's affordance points toward the progress direction.
            Transform.flip(
              flipX: true,
              child: Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: Midnight.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
