import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';

/// The dashboard's design tokens, exactly as `spec-dashboard.md` §2 states
/// them. Nothing else in this folder may use a colour that is not here.
class Dash {
  const Dash._(this.light);

  factory Dash.of(BuildContext context) => Dash._(MidnightThemeConfig.light);

  final bool light;

  Color get bg => light ? const Color(0xFFF3F7FF) : const Color(0xFF121110);
  Color get ink => light ? const Color(0xFF0E1220) : const Color(0xFFF4EFE4);

  /// Secondary text. Every value here has to clear 4.5:1 on the surface it
  /// sits on, in both modes: the greys are read at 10–12px.
  Color get muted => light ? const Color(0xFF5A647C) : const Color(0xFFB3AA9B);
  Color get accent => light ? const Color(0xFF2F6BFF) : const Color(0xFFD3775A);
  Color get panel => light ? const Color(0xFFFFFFFF) : const Color(0xFF181614);
  Color get line => light
      ? const Color(0xFF0E1220).withValues(alpha: .13)
      : const Color(0xFFF4EFE4).withValues(alpha: .15);
  Color get field => light
      ? const Color(0xFF0E1220).withValues(alpha: .045)
      : const Color(0xFFF4EFE4).withValues(alpha: .055);
  Color get shade => light
      ? const Color(0xFF0E1220).withValues(alpha: .06)
      : const Color(0xFFF4EFE4).withValues(alpha: .07);

  /// Alexandria for headings, IBM Plex Sans Arabic for text.
  ///
  /// The fallback matters: Alexandria is the display face, and a glyph it does
  /// not carry has to come from the text face instead of drawing a box.
  TextStyle a(double size, [FontWeight w = FontWeight.w600]) => TextStyle(
    fontFamily: 'Alexandria',
    fontFamilyFallback: const ['IBMPlexSansArabic'],
    fontSize: size,
    fontWeight: w,
    color: ink,
    height: 1.15,
    letterSpacing: -0.01,
  );

  /// A numeral: the text face, never the display one.
  ///
  /// The dashboard cards asked Alexandria for their big numbers and the live
  /// site drew empty boxes instead of ٠١٢٣ (8 Dec), while the Arabic labels
  /// beside them came out fine. Every counter goes through this style, so the
  /// number and its label share one family.
  TextStyle n(double size, [FontWeight w = FontWeight.w600]) => TextStyle(
    fontFamily: 'IBMPlexSansArabic',
    fontSize: size,
    fontWeight: w,
    color: ink,
    height: 1.2,
  );

  TextStyle p(double size, [FontWeight w = FontWeight.w400, Color? c]) =>
      TextStyle(
        fontFamily: 'IBMPlexSansArabic',
        fontSize: size,
        fontWeight: w,
        color: c ?? ink,
        height: 1.6,
      );
}

/// Arabic-Indic digits, tabular in the design. Latin digits stay for version
/// strings, which are technical ids, not counters.
String dashDigits(String s) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// A cell that is never blank: the value the server sent, or an em dash when it
/// sent nothing. The two admin page families each carried a copy of this; this
/// is the one.
String orDash(String v) => v.isEmpty ? '—' : v;

/// A server instant as the dashboard's own stamp: `2026/12/01 20:15`, in
/// Cairo wall time, and an em dash when there is no instant at all. Three admin
/// pages each carried a byte-identical copy of this; this is the one.
String dashStamp(DateTime? at) {
  if (at == null) return '—';
  final l = at.toLocal();
  String two(int v) => v < 10 ? '0$v' : '$v';
  return dashDigits(
    '${l.year}/${two(l.month)}/${two(l.day)} ${two(l.hour)}:${two(l.minute)}',
  );
}

/// The same stamp for a server ISO instant: anything that is not a parsable
/// instant reads as the dash, never as a guessed time.
String dashStampIso(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  return dashStamp(DateTime.tryParse(iso));
}

/// The day part of an ISO instant, as the server wrote it:
/// `2026-12-01T20:15:00Z` → `2026-12-01`. Anything that is not an ISO instant
/// comes back as it arrived (trimmed), or as the dash when it is empty.
///
/// Deliberately not [dashDayLabel]: the owner pages (bookings, coupon uses)
/// print the server's own day, while orders, reviews and the overview print the
/// Arabic day label. Both are kept as they were; merging them would change what
/// an owner reads on one of those screens.
String dashIsoDay(String raw) {
  final s = raw.trim();
  if (s.length >= 10 && RegExp(r'^\d{4}-\d{2}-\d{2}').hasMatch(s)) {
    return s.substring(0, 10);
  }
  return orDash(s);
}

/// An ISO instant as the dashboard's own day label: `2026-12-01T20:15:00Z` →
/// `١ ديسمبر`. The server's instant is shown as a day, never invented into a
/// time the dashboard did not read. Deliberately not [dashIsoDay]: see there.
String dashDayLabel(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return orDash(iso);
  const months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  return '${dashDigits('${d.day}')} ${months[d.month - 1]}';
}

/// The five steps the wizard takes, the template one lit.
class DashStepBar extends StatelessWidget {
  const DashStepBar(this.t, {super.key, required this.current});

  final Dash t;

  /// Zero-based index of the step the person is on.
  final int current;

  static const _steps = ['القالب', 'المميزات', 'الهوية والاسم', 'المراجعة'];

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.start,
    children: [
      for (var i = 0; i < _steps.length; i++) ...[
        if (i > 0)
          Container(
            width: 38,
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: 13),
            color: t.line,
          ),
        _Step(
          t,
          number: i + 1,
          label: _steps[i],
          done: i == current,
          past: i < current,
        ),
      ],
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step(
    this.t, {
    required this.number,
    required this.label,
    required this.done,
    this.past = false,
  });

  final Dash t;
  final int number;
  final String label;

  /// The step the person is on: filled.
  final bool done;

  /// A step behind them: outlined in ink, so the bar shows progress.
  final bool past;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 21,
        height: 21,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done ? t.ink : Colors.transparent,
          border: Border.all(color: done || past ? t.ink : t.line),
        ),
        child: Text(
          dashDigits('$number'),
          style: t
              .p(11, FontWeight.w600, done ? t.bg : (past ? t.ink : t.muted))
              .copyWith(height: 1),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        label,
        style: t.p(
          11,
          done || past ? FontWeight.w600 : FontWeight.w400,
          done || past ? t.ink : t.muted,
        ),
      ),
    ],
  );
}

/// The shell every dashboard screen sits in: the 244 sidebar and the 64 top
/// bar once, and the screen's own content under them. Nothing here knows about
/// apps, templates or features.
class DashShell extends StatelessWidget {
  const DashShell({
    super.key,
    required this.name,
    required this.crumbs,
    required this.active,
    required this.child,
    this.store,
    this.header,
    this.onNewApp,
    this.onSignOut,
    required this.onHome,
    required this.onApps,
    required this.onAccount,
    this.pad = const EdgeInsets.fromLTRB(40, 34, 40, 40),
    this.scroll = true,
    this.centerContent = false,
  });

  /// The sidebar's width. Screens and tests that need the content area
  /// subtract this instead of writing the number twice.
  static const double sidebarWidth = 244;

  /// The signed-in owner's display name, for the avatar and the footer.
  final String name;

  /// Breadcrumb labels, the last one being the current screen.
  final List<String> crumbs;

  /// Which sidebar item is lit: `home`, `apps` or `account`.
  final String active;

  final Widget child;

  /// The store the sidebar counter reads, so no screen has to pass the count
  /// and none can forget to.
  final AppsStore? store;

  /// A bar pinned under the top bar that does not scroll with the screen.
  final Widget? header;
  final VoidCallback? onNewApp;

  /// Signs the owner out of the dashboard. Signing in now lands on تطبيقاتي,
  /// so the way out has to live here: the landing page that used to carry it
  /// is no longer where a finished sign-in stops.
  final VoidCallback? onSignOut;

  /// The rail's own destinations. Required on purpose: a screen that forgot
  /// one used to get an empty callback, and the item looked broken instead of
  /// missing. Every dashboard screen has to say where its rail goes.
  final VoidCallback onHome;
  final VoidCallback onApps;
  final VoidCallback onAccount;
  final EdgeInsets pad;

  /// False when the screen scrolls its own body (a list that must keep its
  /// header fixed, for example).
  final bool scroll;

  /// True when the body should sit in the middle of the space under the
  /// header instead of hugging the top. A step whose content is shorter than
  /// the window then has the same breathing room above and below, rather than
  /// a block of dead space at the bottom. Content taller than the window still
  /// scrolls from the top.
  final bool centerContent;

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final store = this.store;
    Widget shell(int? count) => Directionality(
      textDirection: TextDirection.rtl,
      // Material, not a bare ColoredBox: it installs the inherited text style.
      // Without it every Text inherits the framework's fallback style, whose
      // yellow double underline showed under all the copy.
      child: Material(
        color: t.bg,
        child: LayoutBuilder(
          builder: (context, c) {
            // Below this width the sidebar would take most of the screen, so
            // the phone gets the same content without it.
            final wide = c.maxWidth >= 900;
            final contentPad = wide
                ? pad
                : const EdgeInsets.fromLTRB(16, 20, 16, 24);
            final body = Column(
              children: [
                _TopBar(
                  t,
                  crumbs: crumbs,
                  name: name,
                  onAccount: onAccount,
                  narrow: !wide,
                ),
                ?header,
                Expanded(
                  child: scroll
                      ? (centerContent
                            ? LayoutBuilder(
                                builder: (context, box) =>
                                    SingleChildScrollView(
                                      padding: contentPad,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight:
                                              (box.maxHeight -
                                                      contentPad.vertical)
                                                  .clamp(0.0, double.infinity),
                                        ),
                                        child: Center(child: child),
                                      ),
                                    ),
                              )
                            : SingleChildScrollView(
                                padding: contentPad,
                                child: child,
                              ))
                      : Padding(padding: contentPad, child: child),
                ),
                // The phone's only way between the three screens.
                if (!wide)
                  _BottomBar(
                    t,
                    active: active,
                    onHome: onHome,
                    onApps: onApps,
                    onAccount: onAccount,
                    onSignOut: onSignOut,
                  ),
              ],
            );
            if (!wide) return body;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Sidebar(
                  t,
                  name: name,
                  count: count,
                  active: active,
                  onNew: onNewApp,
                  onSignOut: onSignOut,
                  onHome: onHome,
                  onApps: onApps,
                  onAccount: onAccount,
                ),
                Expanded(child: body),
              ],
            );
          },
        ),
      ),
    );
    if (store == null) return shell(null);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) =>
          shell(store.apps.isEmpty ? null : store.apps.length),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar(
    this.t, {
    required this.name,
    required this.active,
    this.count,
    this.onNew,
    this.onSignOut,
    required this.onHome,
    required this.onApps,
    required this.onAccount,
  });

  final Dash t;
  final String name;
  final String active;
  final int? count;
  final VoidCallback? onNew;
  final VoidCallback? onSignOut;
  final VoidCallback onHome;
  final VoidCallback onApps;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? 'ب' : name.characters.first;
    return Container(
      width: DashShell.sidebarWidth,
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 22),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('بَنّاء', style: t.a(21)),
                const SizedBox(height: 2),
                Text(
                  'منصة التطبيقات',
                  style: t
                      .p(10, FontWeight.w400, t.muted)
                      .copyWith(letterSpacing: 1.6),
                ),
                const SizedBox(height: 22),
                DashPrimaryButton(
                  t,
                  label: '+ تطبيق جديد',
                  onTap: onNew ?? () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _SideItem(
            t,
            label: 'الرئيسية',
            iconKey: 'home',
            active: active == 'home',
            onTap: onHome,
          ),
          _SideItem(
            t,
            label: 'تطبيقاتي',
            iconKey: 'catalog',
            active: active == 'apps',
            counter: count,
            onTap: onApps,
          ),
          _SideItem(
            t,
            label: 'حسابي',
            iconKey: 'profile',
            active: active == 'account',
            onTap: onAccount,
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(height: 1, color: t.line),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _Avatar(t, initial: initial, onTap: onAccount),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isEmpty ? 'حسابي' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.p(12, FontWeight.w600),
                      ),
                      Text(
                        'حساب شخصي',
                        style: t.p(11, FontWeight.w400, t.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (onSignOut != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('dash.signOut'),
                  onTap: onSignOut,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.logout, size: 15, color: t.muted),
                        const SizedBox(width: 8),
                        Text(
                          'تسجيل الخروج',
                          style: t.p(11.5, FontWeight.w500, t.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideItem extends StatelessWidget {
  const _SideItem(
    this.t, {
    required this.label,
    required this.iconKey,
    this.active = false,
    this.counter,
    required this.onTap,
  });

  final Dash t;
  final String label;
  final String iconKey;
  final bool active;
  final int? counter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: active ? t.shade : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          children: [
            AppIcon(iconKey, size: 17, color: active ? t.ink : t.muted),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                // One line, always: a label that wraps pushes the rail past
                // its height.
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: t.p(
                  12.5,
                  active ? FontWeight.w600 : FontWeight.w400,
                  active ? t.ink : t.muted,
                ),
              ),
            ),
            if (counter != null)
              Text(
                dashDigits('$counter'),
                style: t.p(11, FontWeight.w400, t.muted),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar(
    this.t, {
    required this.crumbs,
    required this.name,
    this.onAccount,
    this.narrow = false,
  });

  final Dash t;
  final List<String> crumbs;
  final String name;
  final VoidCallback? onAccount;

  /// The phone: 56 tall, gutter 16, the wordmark instead of the breadcrumb.
  final bool narrow;

  @override
  Widget build(BuildContext context) => Container(
    height: narrow ? 56 : 64,
    padding: EdgeInsets.symmetric(horizontal: narrow ? 16 : 40),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        if (narrow) ...[
          Text('بَنّاء', style: t.p(13, FontWeight.w600, t.ink)),
          const Spacer(),
          _Avatar(
            t,
            initial: name.isEmpty ? 'ب' : name.characters.first,
            onTap: onAccount,
          ),
        ] else ...[
          for (var i = 0; i < crumbs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Text(
              crumbs[i],
              style: t.p(
                11.5,
                i == crumbs.length - 1 ? FontWeight.w600 : FontWeight.w400,
                i == crumbs.length - 1 ? t.ink : t.muted,
              ),
            ),
            if (i > 0 || i < crumbs.length - 1) const SizedBox(width: 0),
            // One separator, and one that cannot be misread: a lone chevron at
            // 11.5px looks like a middot on some screens.
            if (i < crumbs.length - 1)
              Text('/', style: t.p(11.5, FontWeight.w400, t.muted)),
          ],
          const Spacer(),
          _Avatar(
            t,
            initial: name.isEmpty ? 'ب' : name.characters.first,
            onTap: onAccount,
          ),
        ],
      ],
    ),
  );
}

/// The account square: the first letter of the owner's name, opening حسابي.
class _Avatar extends StatelessWidget {
  const _Avatar(this.t, {required this.initial, this.onTap});

  final Dash t;
  final String initial;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: t.line)),
        child: Text(
          initial,
          style: t.p(12.5, FontWeight.w600).copyWith(height: 1),
        ),
      ),
    ),
  );
}

/// The one filled action of a screen: the accent, white label.
class DashPrimaryButton extends StatelessWidget {
  const DashPrimaryButton(
    this.t, {
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final Dash t;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Material(
    color: enabled ? t.accent : t.field,
    child: InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        child: Text(
          label,
          style: t
              .p(12, FontWeight.w600, enabled ? Colors.white : t.muted)
              .copyWith(height: 1.2),
        ),
      ),
    ),
  );
}

/// The second action: a hairline box on the screen's own background.
class DashGhostButton extends StatelessWidget {
  const DashGhostButton(
    this.t, {
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  final Dash t;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: enabled ? onTap : null,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: t.line)),
        child: Text(
          label,
          style: t
              .p(12, FontWeight.w600, enabled ? t.ink : t.muted)
              .copyWith(height: 1.2),
        ),
      ),
    ),
  );
}

/// The tick inside a chosen box: two strokes at the icon set's 1.4 weight,
/// drawn here so no dashboard screen needs a Material glyph.
class DashTick extends StatelessWidget {
  const DashTick({super.key, required this.color, this.size = 12});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _TickPainter(color)),
  );
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * .14, h * .52)
      ..lineTo(w * .42, h * .80)
      ..lineTo(w * .88, h * .20);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.color != color;
}

/// A filter chip, drawn once and used by every dashboard bar: 32 high, a 1px
/// rule, and a filled ink background when it is the active one.
class DashChip extends StatelessWidget {
  const DashChip(
    this.t, {
    super.key,
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final Dash t;
  final String label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: active ? t.accent : t.panel,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          border: Border.all(color: active ? t.accent : t.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: t.p(11, FontWeight.w400, active ? Colors.white : t.ink),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Text(
                dashDigits('$count'),
                // Full strength, never a faded copy: a counter is text too.
                style: t.p(
                  11,
                  FontWeight.w400,
                  active ? Colors.white : t.muted,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// The phone's navigation: three equal cells, no chips, no background on the
/// active one, and no «تطبيق جديد» because that button already sits in the
/// apps header and the home hero on the same width.
class _BottomBar extends StatelessWidget {
  const _BottomBar(
    this.t, {
    required this.active,
    this.onHome,
    this.onApps,
    this.onAccount,
    this.onSignOut,
  });

  final Dash t;
  final String active;
  final VoidCallback? onHome;
  final VoidCallback? onApps;
  final VoidCallback? onAccount;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    decoration: BoxDecoration(
      color: t.bg,
      border: Border(top: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        _NavCell(
          t,
          label: 'الرئيسية',
          icon: Icons.home_outlined,
          active: active == 'home',
          onTap: onHome,
        ),
        _NavCell(
          t,
          label: 'تطبيقاتي',
          icon: Icons.grid_view_outlined,
          active: active == 'apps',
          onTap: onApps,
        ),
        _NavCell(
          t,
          label: 'حسابي',
          icon: Icons.person_outline,
          active: active == 'account',
          onTap: onAccount,
        ),
        if (onSignOut != null)
          _NavCell(
            t,
            key: const Key('dash.signOut'),
            label: 'خروج',
            icon: Icons.logout,
            active: false,
            onTap: onSignOut,
          ),
      ],
    ),
  );
}

class _NavCell extends StatelessWidget {
  const _NavCell(
    this.t, {
    super.key,
    required this.label,
    required this.icon,
    required this.active,
    this.onTap,
  });

  final Dash t;
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: active ? t.ink : t.muted),
          const SizedBox(height: 4),
          Text(
            label,
            // The phone's cells are 1/4 of a 390px row: a label that wraps is
            // a 5px overflow of the whole bar.
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: t.p(
              11,
              active ? FontWeight.w600 : FontWeight.w400,
              active ? t.ink : t.muted,
            ),
          ),
        ],
      ),
    ),
  );
}
