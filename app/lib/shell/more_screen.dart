import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// The route of the "المزيد" tab. Not a feature route: the shell adds it
/// only when at least one entry below is composed into the app.
const String moreRoute = '/__more';

class MoreEntry {
  const MoreEntry(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

/// Everything a store app can reach that has no tab of its own. Payment is
/// deliberately absent: the screen does not charge anything (R2-HON). An entry is
/// shown only when its route exists in the app, so a build never lists a
/// screen it does not contain. Routes are plain strings: the shell knows
/// route names, never feature code (rule 11).
const List<MoreEntry> storeMoreEntries = [
  MoreEntry('الإشعارات', Icons.notifications_rounded, '/notifications'),
  MoreEntry('المفضلة', Icons.favorite_rounded, '/store-favorites'),
  MoreEntry('الكوبونات', Icons.local_offer_rounded, '/store-coupons'),
  MoreEntry('الدعم', Icons.support_agent_rounded, '/store-support'),
  // Restaurant features that have no tab: without these rows a picked
  // coupons/support/addresses/loyalty/rating feature could not be opened.
  MoreEntry('عناويني', Icons.location_on_rounded, '/addresses'),
  MoreEntry('الكوبونات', Icons.local_offer_rounded, '/coupons'),
  MoreEntry('نقاط الولاء', Icons.card_giftcard_rounded, '/loyalty'),
  MoreEntry('الدعم', Icons.support_agent_rounded, '/support'),
  MoreEntry('التقييمات', Icons.star_rounded, '/rating'),
  // Bookings features that have no tab.
  MoreEntry('بحث الحجوزات', Icons.search_rounded, '/booking-search'),
  MoreEntry('الفروع', Icons.store_mall_directory_rounded, '/booking-branches'),
  MoreEntry('التذكيرات', Icons.alarm_rounded, '/booking-reminders'),
  MoreEntry('دردشة الحجز', Icons.chat_bubble_rounded, '/booking-chat'),
  MoreEntry('المظهر', Icons.brightness_6_rounded, '/theme-mode'),
  MoreEntry('الإعدادات', Icons.settings_rounded, '/settings'),
];

List<MoreEntry> moreEntriesFor(Iterable<String> routes) {
  final have = routes.toSet();
  return [
    for (final e in storeMoreEntries)
      if (have.contains(e.route)) e,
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
}) {
  final entries = moreEntriesFor(routes.keys);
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
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
              ),
              // One card, so the rows read as a list on a wide page instead
              // of three lines pinned to the two ends of the window.
              Material(
                color: Theme.of(context).cardColor,
                elevation: 2,
                shadowColor: const Color(0x22000000),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: Theme.of(context).dividerColor
                        .withValues(alpha: .45),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final e in entries)
                      ListTile(
                        key: Key('more_${e.route}'),
                        leading: Icon(e.icon, color: Midnight.muted),
                        title: Text(
                          e.label,
                          style: TextStyle(color: Midnight.ink),
                        ),
                        trailing: Icon(
                          Icons.chevron_left_rounded,
                          color: Midnight.muted,
                        ),
                        onTap: () => Navigator.of(context).pushNamed(e.route),
                      ),
                    if (onSignOut != null)
                      ListTile(
                        key: const Key('more_sign_out'),
                        leading: Icon(
                          Icons.logout_rounded,
                          color: Midnight.muted,
                        ),
                        title: Text(
                          'تسجيل الخروج',
                          style: TextStyle(color: Midnight.ink),
                        ),
                        onTap: onSignOut,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
