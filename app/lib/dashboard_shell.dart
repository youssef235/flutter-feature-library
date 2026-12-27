import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';
import 'pages/labels.dart';
import 'dashboard_pages.dart';

/// One entry of an app's dashboard menu: a page the app's features declare,
/// with the name the owner chose (or the feature's own name).
class DashboardEntry {
  const DashboardEntry(this.page, this.label);

  final DashboardPage page;
  final String label;
}

/// Turns the pages of an app's features plus its saved `settings.dashboard`
/// ({order, hidden, labels}) into the menu the owner sees. Same rules as the
/// customizer: saved order first, pages it does not mention keep their place
/// after, hidden pages drop out, blank labels fall back to the feature's name.
List<DashboardEntry> resolveDashboard(
  List<DashboardPage> pages,
  Object? dashboard,
) {
  final custom = dashboard is Map ? dashboard : const {};
  List<String> strings(Object? v) =>
      v is List ? v.whereType<String>().toList() : const [];
  final order = strings(custom['order']);
  final hidden = strings(custom['hidden']).toSet();
  final labels = custom['labels'];
  final byId = {for (final p in pages) p.id: p};
  final ids = [
    ...order.where(byId.containsKey).toSet(),
    ...pages.map((p) => p.id).where((id) => !order.contains(id)),
  ];
  final out = <DashboardEntry>[];
  for (final id in ids) {
    if (hidden.contains(id)) continue;
    final page = byId[id]!;
    final text = labels is Map ? labels[id] : null;
    out.add(
      DashboardEntry(
        page,
        text is String && text.trim().isNotEmpty ? text.trim() : page.label,
      ),
    );
  }
  return out;
}

/// The icon a dashboard page gets, read from what the page holds. Every page
/// falls back to a plain dashboard icon, so a new feature never shows a blank
/// tile.
IconData dashboardIcon(DashboardPage page) {
  final key = '${page.collection} ${page.shortId}'.toLowerCase();
  bool has(List<String> words) => words.any(key.contains);
  if (has(['order', 'طلب'])) return Icons.receipt_long_outlined;
  if (has(['product', 'منتج', 'dish', 'menu'])) {
    return Icons.inventory_2_outlined;
  }
  if (has(['categor', 'قسم', 'section'])) return Icons.category_outlined;
  if (has(['review', 'rating', 'تقييم'])) return Icons.star_outline;
  if (has(['coupon', 'كوبون', 'offer'])) return Icons.local_offer_outlined;
  if (has(['customer', 'user', 'عميل'])) return Icons.group_outlined;
  if (has(['notif', 'إشعار'])) return Icons.notifications_none;
  if (has(['book', 'موعد', 'حجز'])) return Icons.calendar_month_outlined;
  if (has(['branch', 'فرع'])) return Icons.storefront_outlined;
  return Icons.dashboard_outlined;
}

/// The dashboard of any app: a menu built from the app's own features and a
/// body per page. [pageBuilder] draws a page; pages it returns null for show
/// the "not connected yet" state, so nothing pretends to have data.
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.app, this.pageBuilder});

  final AppProject app;
  final Widget? Function(BuildContext context, DashboardEntry entry)?
  pageBuilder;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  List<DashboardEntry>? _entries;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<DashboardPage> pages;
    try {
      pages = await DashboardPages.forFeatures(widget.app.components);
    } catch (_) {
      pages = const [];
    }
    if (!mounted) return;
    setState(
      () =>
          _entries = resolveDashboard(pages, widget.app.settings['dashboard']),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Midnight.bg,
        body: SafeArea(
          child: entries == null
              ? const Center(child: CircularProgressIndicator())
              : entries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'هذا التطبيق ليس فيه ميزات لها صفحات إدارة.',
                      key: Key('shell.none'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Midnight.label,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : _body(context, entries),
        ),
      ),
    );
  }

  /// The app name and how many pages its dashboard has. A hairline panel,
  /// like the rest of the dashboard: no gradient, no rounded block.
  Widget _header() => Container(
    key: const Key('shell.header'),
    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
    decoration: BoxDecoration(
      color: Midnight.glass,
      borderRadius: BorderRadius.circular(2),
      border: Border.all(color: Midnight.line),
    ),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2),
            color: Midnight.bg,
            border: Border.all(color: Midnight.line),
          ),
          child: Icon(
            Icons.space_dashboard_outlined,
            size: 18,
            color: Midnight.ink,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'داشبورد ${widget.app.name}',
                key: const Key('shell.title'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Midnight.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${ArabicCount.of(_entries?.length ?? 0, one: "صفحة واحدة", two: "صفحتان", few: "صفحات", many: "صفحة")}'
                ' · بتتحكم فيها من هنا',
                style: TextStyle(
                  color: Midnight.label,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  /// One menu row (wide) or chip (narrow). The open page carries the accent
  /// as a hairline outline, not a filled block.
  Widget _menuItem(
    DashboardEntry entry,
    int k,
    int current, {
    required bool wide,
  }) {
    final on = k == current;
    return GestureDetector(
      key: Key('shell.item.${entry.page.shortId}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _index = k),
      child: Container(
        margin: EdgeInsets.only(bottom: wide ? 6 : 0),
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: wide ? 11 : 9),
        decoration: BoxDecoration(
          color: on ? Midnight.accent.withValues(alpha: 0.08) : Midnight.glass,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: on ? Midnight.accent : Midnight.line),
        ),
        child: Row(
          mainAxisSize: wide ? MainAxisSize.max : MainAxisSize.min,
          children: [
            Icon(
              dashboardIcon(entry.page),
              size: 17,
              color: on ? Midnight.accent : Midnight.muted,
            ),
            const SizedBox(width: 9),
            Text(
              entry.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: on ? FontWeight.w800 : FontWeight.w600,
                color: on ? Midnight.ink : Midnight.label,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context, List<DashboardEntry> entries) {
    final i = _index.clamp(0, entries.length - 1);
    final entry = entries[i];
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final built = widget.pageBuilder?.call(context, entry);
    final connected = built != null;
    final content =
        built ??
        _NotConnected(
          key: Key('shell.empty.${entry.page.shortId}'),
          entry: entry,
        );
    Widget panel(Widget child) => Container(
      decoration: BoxDecoration(
        color: Midnight.glass2,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
    if (wide) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 236,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _header(),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        for (var k = 0; k < entries.length; k++)
                          _menuItem(entries[k], k, i, wide: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: connected
                  ? panel(content)
                  : Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: SizedBox(
                          width: double.infinity,
                          child: panel(content),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (var k = 0; k < entries.length; k++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: _menuItem(entries[k], k, i, wide: false),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: connected
                ? panel(content)
                : Align(
                    alignment: AlignmentDirectional.topStart,
                    child: SizedBox(
                      width: double.infinity,
                      child: panel(content),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotConnected extends StatelessWidget {
  const _NotConnected({super.key, required this.entry});

  final DashboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Midnight.bg,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: Midnight.line),
            ),
            child: Icon(
              dashboardIcon(entry.page),
              size: 19,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            entry.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Midnight.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'هذه الصفحة غير موصولة ببيانات التطبيق بعد.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Midnight.label,
              fontSize: 11.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          // The collection name is Latin, so it gets its own line inside an
          // LTR isolate: a sentence that ends on a Latin token throws its
          // full stop to the wrong side.
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              entry.page.collection,
              textAlign: TextAlign.center,
              style: TextStyle(color: Midnight.muted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}
