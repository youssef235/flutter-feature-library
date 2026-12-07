import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_pages.dart';
import '../../apps_api.dart';
import '../../apps_store.dart';
import '../../pages/account_page.dart';
import '../../pages/templates_page.dart';

/// The dashboard's design tokens, exactly as `spec-dashboard.md` §2 states
/// them. Nothing else in this folder may use a colour that is not here.
class Dash {
  const Dash._(this.light);

  factory Dash.of(BuildContext context) =>
      Dash._(MidnightThemeConfig.light);

  final bool light;

  Color get bg => light ? const Color(0xFFF6F2EA) : const Color(0xFF121110);
  Color get ink => light ? const Color(0xFF17150F) : const Color(0xFFF4EFE4);
  Color get muted => light ? const Color(0xFF7C7365) : const Color(0xFF9C9385);
  Color get accent =>
      light ? const Color(0xFF8C3B23) : const Color(0xFFD3775A);
  Color get panel => light ? const Color(0xFFFBF8F2) : const Color(0xFF181614);
  Color get line => light
      ? const Color(0xFF17150F).withValues(alpha: .13)
      : const Color(0xFFF4EFE4).withValues(alpha: .15);
  Color get field => light
      ? const Color(0xFF17150F).withValues(alpha: .045)
      : const Color(0xFFF4EFE4).withValues(alpha: .055);
  Color get shade => light
      ? const Color(0xFF17150F).withValues(alpha: .06)
      : const Color(0xFFF4EFE4).withValues(alpha: .07);

  /// Alexandria for headings and numbers, IBM Plex Sans Arabic for text.
  TextStyle a(double size, [FontWeight w = FontWeight.w600]) => TextStyle(
    fontFamily: 'Alexandria',
    fontSize: size,
    fontWeight: w,
    color: ink,
    height: 1.15,
    letterSpacing: -0.01,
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

/// Arabic-Indic digits, tabular in the design.
String dashDigits(String s) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return s.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}


/// Where one app stands, from its own data only: the last build the server
/// reported. There is no publish state in the platform, so there is none here.
enum AppStage { draft, building, failed, ready }

AppStage stageOf(AppProject app) {
  final b = app.build;
  if (b == null) return AppStage.draft;
  return switch (b.status) {
    BuildStatus.success => AppStage.ready,
    BuildStatus.failure || BuildStatus.timedOut || BuildStatus.canceled =>
      AppStage.failed,
    _ => AppStage.building,
  };
}

String stageLabel(AppStage s) => switch (s) {
  AppStage.draft => 'مسودة',
  AppStage.building => 'قيد البناء',
  AppStage.failed => 'فشل البناء',
  AppStage.ready => 'جاهز',
};

/// تطبيقاتي, rebuilt to the dashboard spec: a fixed sidebar, a top bar, the
/// apps table and the builds block under it, in the four states the spec
/// draws (loaded, empty, loading, error).
class DashAppsPage extends StatefulWidget {
  const DashAppsPage({super.key, required this.features, required this.store});

  final List<FeatureModule> features;
  final AppsStore store;

  @override
  State<DashAppsPage> createState() => _DashAppsPageState();
}

class _DashAppsPageState extends State<DashAppsPage> {
  int _tab = 0; // الكل, جاهز, مسودة, قيد البناء, فشل البناء
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget page) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );

  void _newApp() =>
      _open(NewAppWizard(features: widget.features, store: widget.store));

  void _templates() => _open(
    TemplatesPage(
      features: widget.features,
      store: widget.store,
      onPick: (ctx, t) => Navigator.of(ctx).push(
        MaterialPageRoute<void>(
          builder: (_) => NewAppWizard(
            features: widget.features,
            store: widget.store,
            initial: t,
          ),
        ),
      ),
    ),
  );

  void _details(AppProject a) => _open(
    AppDetailsPage(
      features: widget.features,
      store: widget.store,
      appId: a.id,
      dashboard: true,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final features = widget.features;
    final auth = features.whereType<AuthFeature>().firstOrNull;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: t.bg,
        child: BlocBuilder<AuthCubit, AuthState>(
          bloc: auth?.cubit,
          builder: (context, state) {
            final session = state is AuthSignedIn ? state.session : null;
            final name = (session?.displayName.isNotEmpty ?? false)
                ? session!.displayName
                : (session?.email ?? '');
            widget.store.bindUser(session?.userId);
            return ListenableBuilder(
              listenable: widget.store,
              builder: (context, _) => Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Sidebar(
                    name: name,
                    count: widget.store.apps.length,
                    onApps: () {},
                    onHome: () => Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil('/home', (_) => false),
                    onAccount: () =>
                        _open(AccountPage(store: widget.store)),
                    onNew: _newApp,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        _TopBar(t, name: name),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(40, 34, 40, 40),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _Head(
                                  t,
                                  store: widget.store,
                                  onNew: _newApp,
                                  onImport: _templates,
                                ),
                                const SizedBox(height: 26),
                                _TabsBar(
                                  t,
                                  tab: _tab,
                                  onTab: (i) => setState(() => _tab = i),
                                  search: _search,
                                  onSearch: () => setState(() {}),
                                ),
                                const SizedBox(height: 4),
                                _body(t),
                                const SizedBox(height: 26),
                                _BuildsBlock(t, store: widget.store),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _body(Dash t) {
    final store = widget.store;
    if (store.loadError != null) {
      return _ErrorState(
        t,
        title: 'مش قادرين نجيب تطبيقاتك',
        lines: const [
          'الطلب للخادم مارجعش. التطبيقات اللي بنيتها محفوظة ومش ضايعة.',
          'جرّب تاني، ولو المشكلة كملت كلّمنا.',
        ],
        onRetry: store.reload,
      );
    }
    if (store.loading && store.apps.isEmpty) {
      return _SkeletonRows(t);
    }
    final q = _search.text.trim();
    const stageForTab = {
      1: AppStage.ready,
      2: AppStage.draft,
      3: AppStage.building,
      4: AppStage.failed,
    };
    final want = stageForTab[_tab];
    var apps = store.apps.where((a) {
      if (want != null && stageOf(a) != want) return false;
      return q.isEmpty || a.name.contains(q);
    }).toList();
    apps = apps.toList()
      ..sort((a, b) => (b.build == null ? b.createdAt : b.createdAt).compareTo(
        a.createdAt,
      ));
    if (apps.isEmpty) {
      final searching = q.isNotEmpty || _tab != 0;
      return _EmptyState(
        t,
        title: searching ? 'مفيش تطبيق بالاسم ده' : 'لسه مفيش تطبيق',
        desc: searching
            ? 'جرّب اسم تاني، أو شيل الفلتر وشوف كل التطبيقات.'
            : 'ابدأ من قالب جاهز، وبَنّاء يطلعلك تطبيق كامل بمكوّناته وشاشاته.',
        onNew: _newApp,
        onTemplates: _templates,
        secondary: searching ? 'شوف كل التطبيقات' : 'استيراد مشروع',
        onSecondary: searching
            ? () {
                _search.clear();
                setState(() => _tab = 0);
              }
            : _templates,
      );
    }
    return _Table(t, apps: apps, onOpen: _details);
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.name,
    required this.count,
    required this.onApps,
    required this.onHome,
    required this.onAccount,
    required this.onNew,
  });

  final String name;
  final int count;
  final VoidCallback onApps;
  final VoidCallback onHome;
  final VoidCallback onAccount;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final initial = name.isEmpty ? 'ب' : name.characters.first;
    return Container(
      width: 244,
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
                _PrimaryButton(t, label: '+ تطبيق جديد', onTap: onNew),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _SideItem(
            t,
            label: 'الرئيسية',
            iconKey: 'home',
            onTap: onHome,
          ),
          _SideItem(
            t,
            label: 'تطبيقاتي',
            iconKey: 'catalog',
            active: true,
            counter: count,
            onTap: onApps,
          ),
          _SideItem(
            t,
            label: 'حسابي',
            iconKey: 'profile',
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
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(border: Border.all(color: t.line)),
                  child: Text(
                    initial,
                    style: t
                        .p(12.5, FontWeight.w600)
                        .copyWith(height: 1),
                  ),
                ),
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
                        style: t.p(10, FontWeight.w400, t.muted),
                      ),
                    ],
                  ),
                ),
              ],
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
            BannaIcon(
              iconKey,
              size: 17,
              color: active ? t.ink : t.muted,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: t.p(
                  active ? 12.5 : 12.5,
                  active ? FontWeight.w600 : FontWeight.w400,
                  active ? t.ink : t.muted,
                ),
              ),
            ),
            if (counter != null)
              Text(
                dashDigits('$counter'),
                style: t.p(10, FontWeight.w400, t.muted),
              ),
          ],
        ),
      ),
    ),
  );
}

class _TopBar extends StatelessWidget {
  const _TopBar(this.t, {required this.name});

  final Dash t;
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    height: 64,
    padding: const EdgeInsets.symmetric(horizontal: 40),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Text('لوحة التحكم', style: t.p(11.5, FontWeight.w400, t.muted)),
        const SizedBox(width: 8),
        Text('‹', style: t.p(11.5, FontWeight.w400, t.muted)),
        const SizedBox(width: 8),
        Text('تطبيقاتي', style: t.p(11.5, FontWeight.w600)),
        const Spacer(),
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(border: Border.all(color: t.line)),
          child: Text(
            name.isEmpty ? 'ب' : name.characters.first,
            style: t.p(12.5, FontWeight.w600).copyWith(height: 1),
          ),
        ),
      ],
    ),
  );
}

class _Head extends StatelessWidget {
  const _Head(
    this.t, {
    required this.store,
    required this.onNew,
    required this.onImport,
  });

  final Dash t;
  final AppsStore store;
  final VoidCallback onNew;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final apps = store.apps;
    final building = apps.where((a) => stageOf(a) == AppStage.building).length;
    final failed = apps.where((a) => stageOf(a) == AppStage.failed).length;
    final bits = <String>[
      apps.isEmpty ? 'مفيش تطبيقات' : '${dashDigits('${apps.length}')} تطبيقات',
      if (building > 0) 'واحد قيد البناء',
      if (failed > 0) 'واحد فشل بناؤه',
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('تطبيقاتي', style: t.a(30)),
              const SizedBox(height: 10),
              Text(bits.join(' · '), style: t.p(12, FontWeight.w400, t.muted)),
            ],
          ),
        ),
        Row(
          children: [
            _PrimaryButton(t, label: '+ تطبيق جديد', onTap: onNew),
            const SizedBox(width: 10),
            _GhostButton(t, label: 'استيراد مشروع', onTap: onImport),
          ],
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton(this.t, {required this.label, required this.onTap});

  final Dash t;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: t.ink,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        child: Text(
          label,
          style: t.p(12, FontWeight.w600, t.bg).copyWith(height: 1.2),
        ),
      ),
    ),
  );
}

class _GhostButton extends StatelessWidget {
  const _GhostButton(this.t, {required this.label, required this.onTap});

  final Dash t;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: t.line)),
        child: Text(
          label,
          style: t.p(12, FontWeight.w600).copyWith(height: 1.2),
        ),
      ),
    ),
  );
}

class _TabsBar extends StatelessWidget {
  const _TabsBar(
    this.t, {
    required this.tab,
    required this.onTab,
    required this.search,
    required this.onSearch,
  });

  final Dash t;
  final int tab;
  final ValueChanged<int> onTab;
  final TextEditingController search;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    const labels = ['الكل', 'جاهز', 'مسودة', 'قيد البناء', 'فشل البناء'];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < labels.length; i++)
          GestureDetector(
            onTap: () => onTab(i),
            child: Container(
              padding: const EdgeInsets.only(left: 18, bottom: 13),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: i == tab ? t.ink : Colors.transparent,
                    width: 1.5,
                  ),
                ),
              ),
              child: Text(
                labels[i],
                style: t.p(
                  12,
                  i == tab ? FontWeight.w600 : FontWeight.w400,
                  i == tab ? t.ink : t.muted,
                ),
              ),
            ),
          ),
        const Spacer(),
        Material(
          color: Colors.transparent,
          child: Container(
            width: 260,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(border: Border.all(color: t.line)),
            child: Row(
              children: [
                BannaIcon('catalog', size: 17, color: t.muted),
                const SizedBox(width: 9),
                Expanded(
                  child: TextField(
                    controller: search,
                    onChanged: (_) => onSearch(),
                    textDirection: TextDirection.rtl,
                    style: t.p(11.5).copyWith(height: 1.2),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: 'دوّر على تطبيق',
                      hintStyle: t.p(11.5, FontWeight.w400, t.muted),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Table extends StatelessWidget {
  const _Table(this.t, {required this.apps, required this.onOpen});

  final Dash t;
  final List<AppProject> apps;
  final ValueChanged<AppProject> onOpen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 38,
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(child: _colHead('التطبيق')),
            _fixed(140, _colHead('الحالة')),
            _fixed(168, _colHead('آخر نشاط')),
            _fixed(96, const SizedBox()),
          ],
        ),
      ),
      for (final a in apps)
        _AppRow(t, app: a, onTap: () => onOpen(a)),
    ],
  );

  Widget _colHead(String s) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      s,
      style: t
          .p(11, FontWeight.w400, t.muted)
          .copyWith(letterSpacing: 0.08 * 11, height: 1.2),
    ),
  );

  Widget _fixed(double w, Widget child) =>
      SizedBox(width: w, child: child);
}

class _AppRow extends StatelessWidget {
  const _AppRow(this.t, {required this.app, required this.onTap});

  final Dash t;
  final AppProject app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final stage = stageOf(app);
    final platform = app.buildTarget == BuildTarget.ios ? 'iOS' : 'أندرويد';
    final action = switch (stage) {
      AppStage.ready => 'فتح',
      AppStage.building => 'تابع',
      AppStage.failed => 'أصلح',
      AppStage.draft => 'كمل',
    };
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.name, style: t.p(13.5, FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      stage == AppStage.draft
                          ? 'مسودة · مفيش build'
                          : platform,
                      style: t.p(11, FontWeight.w400, t.muted),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 140,
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: switch (stage) {
                          AppStage.ready => t.ink,
                          AppStage.building => t.ink,
                          AppStage.failed => t.accent,
                          AppStage.draft => t.muted,
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      stageLabel(stage),
                      style: t.p(
                        11.5,
                        stage == AppStage.draft
                            ? FontWeight.w400
                            : FontWeight.w600,
                        stage == AppStage.failed
                            ? t.accent
                            : (stage == AppStage.draft ? t.muted : t.ink),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 168,
                child: Text(
                  timeLabel(app.createdAt),
                  style: t.p(11.5, FontWeight.w400, t.muted),
                ),
              ),
              SizedBox(
                width: 96,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    action,
                    style: t.p(11.5, FontWeight.w600).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: t.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BuildsBlock extends StatelessWidget {
  const _BuildsBlock(this.t, {required this.store});

  final Dash t;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    // The newest build of every app, from the app's own build record: the API
    // reports no build timestamp, so the time cell stays empty instead of
    // showing an invented one.
    final rows = store.apps.where((a) => a.build != null).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Text('آخر البيلدات', style: t.p(12, FontWeight.w600)),
              const Spacer(),
              Text('كل البيلدات ‹', style: t.p(10.5, FontWeight.w400, t.muted)),
            ],
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'لسه مفيش بيلد. أول بيلد هيبان هنا.',
              style: t.p(11.5, FontWeight.w400, t.muted),
            ),
          )
        else
          for (final a in rows)
            Container(
              height: 46,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.line)),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 150,
                    child: Text(
                      a.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.p(12, FontWeight.w600),
                    ),
                  ),
                  SizedBox(
                    width: 88,
                    child: Text(
                      switch (stageOf(a)) {
                        AppStage.ready => 'نجح',
                        AppStage.failed => 'فشل',
                        AppStage.building => 'جاري',
                        AppStage.draft => '—',
                      },
                      style: t.p(
                        10.5,
                        FontWeight.w400,
                        stageOf(a) == AppStage.failed ? t.accent : t.ink,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 168,
                    child: Text(
                      '—',
                      style: t.p(10.5, FontWeight.w400, t.muted),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'سجل',
                    style: t.p(10.5, FontWeight.w600).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: t.ink,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

class _SkeletonRows extends StatelessWidget {
  const _SkeletonRows(this.t);

  final Dash t;

  Widget _bar(double w) => Container(width: w, height: 10, color: t.field);

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < 6; i++)
        Container(
          height: 66,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    _bar(17),
                    const SizedBox(width: 10),
                    _bar(170),
                  ],
                ),
              ),
              SizedBox(width: 156, child: _bar(110)),
              SizedBox(width: 140, child: _bar(56)),
              SizedBox(width: 168, child: _bar(120)),
              const SizedBox(width: 96),
            ],
          ),
        ),
    ],
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState(
    this.t, {
    required this.title,
    required this.desc,
    required this.onNew,
    required this.onTemplates,
    required this.secondary,
    required this.onSecondary,
  });

  final Dash t;
  final String title;
  final String desc;
  final VoidCallback onNew;
  final VoidCallback onTemplates;
  final String secondary;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 96),
    child: Center(
      child: Column(
        children: [
          Text(title, style: t.a(17, FontWeight.w600)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              desc,
              textAlign: TextAlign.center,
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PrimaryButton(t, label: '+ تطبيق جديد', onTap: onNew),
              const SizedBox(width: 10),
              _GhostButton(t, label: secondary, onTap: onSecondary),
            ],
          ),
        ],
      ),
    ),
  );
}

class _ErrorState extends StatelessWidget {
  const _ErrorState(
    this.t, {
    required this.title,
    required this.lines,
    required this.onRetry,
  });

  final Dash t;
  final String title;
  final List<String> lines;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 96),
    child: Center(
      child: Column(
        children: [
          Text(title, style: t.a(17, FontWeight.w600)),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              lines.join('\n'),
              textAlign: TextAlign.center,
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: onRetry,
            child: Text(
              'إعادة المحاولة',
              style: t.p(11.5, FontWeight.w600).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: t.ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
