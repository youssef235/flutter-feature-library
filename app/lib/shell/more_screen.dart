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
Map<String, WidgetBuilder> moreRoutes(Map<String, WidgetBuilder> routes) {
  final entries = moreEntriesFor(routes.keys);
  if (entries.isEmpty) return const {};
  return {moreRoute: (_) => MoreScreen(entries: entries)};
}

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.entries});

  final List<MoreEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Midnight.bg,
        body: SafeArea(
          child: ListView(
            key: const Key('more_list'),
            padding: const EdgeInsets.all(16),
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
              for (final e in entries)
                ListTile(
                  key: Key('more_${e.route}'),
                  leading: Icon(e.icon, color: Midnight.muted),
                  title: Text(e.label, style: TextStyle(color: Midnight.ink)),
                  trailing: Icon(
                    Icons.chevron_left_rounded,
                    color: Midnight.muted,
                  ),
                  onTap: () => Navigator.of(context).pushNamed(e.route),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
