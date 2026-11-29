import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'more_screen.dart';

/// One tab of a template preview: a label, an icon and the route whose
/// screen it shows.
class PreviewTab {
  const PreviewTab(this.label, this.icon, this.route);
  final String label;
  final IconData icon;
  final String route;
}

/// The line the platform preview shows: its data is the template's.
const String previewDataNotice =
    'معاينة ببيانات تجريبية للقالب، مش محتوى تطبيقك';

/// The tabs each template's preview shows. Only tabs whose route exists in
/// the app are drawn, so a template never shows a tab that goes nowhere.
const Map<String, List<PreviewTab>> previewTabs = {
  'bookings': [
    PreviewTab('الرئيسية', Icons.home_rounded, '/booking-home'),
    PreviewTab('حجوزاتي', Icons.event_note_rounded, '/my-bookings'),
    PreviewTab('حسابي', Icons.person_rounded, '/profile'),
    PreviewTab('المزيد', Icons.grid_view_rounded, moreRoute),
  ],
  'store': [
    PreviewTab('الرئيسية', Icons.storefront_rounded, '/store'),
    PreviewTab('السلة', Icons.shopping_cart_rounded, '/store-cart'),
    PreviewTab('طلباتي', Icons.receipt_long_rounded, '/store-orders'),
    PreviewTab('حسابي', Icons.person_rounded, '/profile'),
    PreviewTab('المزيد', Icons.grid_view_rounded, moreRoute),
  ],
  'restaurant': [
    PreviewTab('المنيو', Icons.restaurant_menu_rounded, '/catalog/menu'),
    PreviewTab('طلباتي', Icons.receipt_long_rounded, '/orders'),
    PreviewTab('المفضلة', Icons.favorite_rounded, '/favorites'),
    PreviewTab('حسابي', Icons.person_rounded, '/profile'),
    PreviewTab('المزيد', Icons.grid_view_rounded, moreRoute),
  ],
};

/// The tabs of [all] whose route exists in [routes]: a shell never draws a
/// tab that goes nowhere. Used by the platform preview and by the generated
/// app's home alike.
List<PreviewTab> tabsWithRoutes(List<PreviewTab> all, Iterable<String> routes) {
  final have = routes.toSet();
  return [
    for (final t in all)
      if (have.contains(t.route)) t,
  ];
}

/// A bottom-tab frame around a template's real screens, so the preview
/// feels like the app and every tab reaches a real screen.
class PreviewShell extends StatefulWidget {
  const PreviewShell({
    super.key,
    required this.tabs,
    required this.builders,
    this.initialIndex = 0,
    this.notice,
  });

  final List<PreviewTab> tabs;
  final Map<String, WidgetBuilder> builders;
  final int initialIndex;

  /// A line shown above the screens (the platform preview says the data is
  /// the template's, not the app's). Null in a generated app.
  final String? notice;

  @override
  State<PreviewShell> createState() => _PreviewShellState();
}

class _PreviewShellState extends State<PreviewShell> {
  late int _index = widget.initialIndex;
  final _opened = <int>{};

  @override
  void initState() {
    super.initState();
    ShellHome.requests.addListener(_onBackHome);
  }

  @override
  void dispose() {
    ShellHome.requests.removeListener(_onBackHome);
    super.dispose();
  }

  /// A screen on top of the shell asked to go back home: show the first tab.
  void _onBackHome() {
    if (mounted) setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    _opened.add(_index);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Midnight.bg,
        body: Column(
          children: [
            if (widget.notice != null)
              Material(
                color: const Color(0xFF3B2F0B),
                child: SafeArea(
                  bottom: false,
                  child: Container(
                    key: const Key('preview_notice'),
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      widget.notice!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFFBBF24),
                      ),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: IndexedStack(
                index: _index,
                children: [
                  for (var i = 0; i < widget.tabs.length; i++)
                    _opened.contains(i)
                        ? EmbeddedInShell(
                            child: widget.builders[widget.tabs[i].route]!(
                              context,
                            ),
                          )
                        : const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Midnight.bg,
            border: Border(
              top: BorderSide(color: Midnight.muted.withAlpha(60)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                for (var i = 0; i < widget.tabs.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _index = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              widget.tabs[i].icon,
                              size: 24,
                              color: i == _index
                                  ? (MidnightThemeConfig.primary ??
                                        MidnightTint.platform.acc)
                                  : Midnight.muted,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              widget.tabs[i].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: i == _index
                                    ? FontWeight.w800
                                    : FontWeight.w500,
                                color: i == _index
                                    ? Midnight.ink
                                    : Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
