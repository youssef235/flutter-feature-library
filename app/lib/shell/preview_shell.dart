import 'package:app_core/app_core.dart';
import '../ui/pui.dart';
import 'package:material_ui/material_ui.dart';

import '../presets/presets.dart';

/// One tab of a template preview: a label, an icon and the route whose
/// screen it shows.
class PreviewTab {
  const PreviewTab(this.label, this.icon, this.route,
      {this.iconKey, this.labelEn});

  /// The platform's words for this tab in English; the Arabic label is the
  /// one the app draws when the app speaks Arabic.
  final String? labelEn;

  /// The tab's word in the app's language.
  String labelFor(bool arabic) =>
      arabic ? label : (labelEn ?? label);

  final String label;
  final IconData icon;
  final String route;

  /// The designer's linear icon for this tab, when the set has one. [icon] is
  /// the fallback the generated apps keep using.
  final String? iconKey;
}

/// The line the platform preview shows: its data is the template's.
const String previewDataNotice =
    'معاينة ببيانات تجريبية للقالب، وليست محتوى تطبيقك';

/// The tabs each preset's preview shows, read from the presets (data in
/// `docs/presets/*.json`). Only tabs whose route exists in the app are drawn,
/// so a preview never shows a tab that goes nowhere.
Map<String, List<PreviewTab>> get previewTabs => Presets.tabs;

/// The tabs of [all] whose route exists in [routes]: a shell never draws a
/// tab that goes nowhere. Used by the platform preview and by the generated
/// app's home alike.
List<PreviewTab> tabsWithRoutes(List<PreviewTab> all, Iterable<String> routes) {
  final have = routes.toSet();
  final tabs = <PreviewTab>[
    for (final t in all)
      if (have.contains(t.route)) t,
  ];
  // An app composed from more than one family: the template's own tabs only
  // reach its own family, so a store catalog on a bookings app (or a menu on
  // a store app) had no tab at all. Measured live: the preview of a blank app
  // with three families picked showed tabs only for the families the blank
  // template names. A family whose home screen the app really has gets a tab
  // of its own, at the end, and never twice.
  final onTab = {for (final t in tabs) t.route};
  for (final family in familyTabs) {
    if (!have.contains(family.route) || onTab.contains(family.route)) continue;
    tabs.add(family);
    onTab.add(family.route);
  }
  return tabs;
}

/// The front door of each family, for an app that carries a family its
/// template has no tab for.
const List<PreviewTab> familyTabs = [
  PreviewTab('المتجر', Icons.storefront_rounded, '/store', labelEn: 'Store'),
  PreviewTab('المنيو', Icons.restaurant_menu_rounded, '/catalog/menu',
      labelEn: 'Menu'),
  PreviewTab('احجز', Icons.event_available_rounded, '/booking-home',
      labelEn: 'Book'),
  PreviewTab('حجوزاتي', Icons.event_note_rounded, '/my-bookings',
      labelEn: 'My bookings'),
];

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
                color: Pui.surface2,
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
                        color: Pui.muted,
                      ),
                    ),
                  ),
                ),
              ),
            if (widget.tabs.isEmpty)
              Expanded(
                child: Center(
                  key: const Key('preview_no_screens'),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'المكوّنات المختارة مالهاش شاشات تتعرض في المعاينة. '
                      'اختار مكوّنات زي الكتالوج أو الطلبات وهتظهر هنا.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Midnight.muted, fontSize: 13.5),
                    ),
                  ),
                ),
              )
            else
              Expanded(
                child: IndexedStack(
                  index: _index,
                  children: [
                    for (var i = 0; i < widget.tabs.length; i++)
                      _opened.contains(i)
                          // Every opened tab stays alive, so a screen has to
                          // hear that its tab came back to the front: that is
                          // when it asks the server for the newest data.
                          ? ScreenActivity(
                              active: i == _index,
                              child: EmbeddedInShell(
                                child: widget.builders[widget.tabs[i].route]!(
                                  context,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                  ],
                ),
              ),
          ],
        ),
        // The approved store-home nav: a 95% canvas fill with a 1px top rule,
        // 74 tall plus the safe area, and the current tab marked in ink with a
        // short rule sitting on that top edge. No shadow, no pill, no accent.
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: Midnight.navSurface,
            border: Border(top: BorderSide(color: Midnight.line)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: MidnightSize.navBar,
              child: Row(
                children: [
                  for (var i = 0; i < widget.tabs.length; i++)
                    Expanded(
                      child: InkWell(
                        onTap: () => setState(() => _index = i),
                        child: Stack(
                          children: [
                            if (i == _index)
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    key: const Key('nav_active_rule'),
                                    width: 26,
                                    height: 1,
                                    color: Midnight.ink,
                                  ),
                                ),
                              ),
                            Align(
                              alignment: Alignment.topCenter,
                              child: Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AppIcon(
                                      widget.tabs[i].iconKey,
                                      size: 22,
                                      fallbackIcon: widget.tabs[i].icon,
                                      color: i == _index
                                          ? Midnight.ink
                                          : Midnight.muted,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.tabs[i]
                                          .labelFor(AppMoney.language.isArabic),
                                      style: MidnightType.label.copyWith(
                                        color: i == _index
                                            ? Midnight.ink
                                            : Midnight.muted,
                                        fontWeight: i == _index
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
