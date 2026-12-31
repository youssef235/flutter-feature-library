import 'package:app_core/app_core.dart' hide AppIcon;
// The dashboard has its own AppIcon widget; the library's icon-set renderer
// is the one this page uses for a catalog glyph, so it comes in prefixed.
import 'package:app_core/app_core.dart' as core show AppIcon;
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_pages.dart';
import '../../apps_api.dart';
import '../../apps_store.dart';
import '../../templates.g.dart';
import '../app_icon.dart';
import '../../pages/account_page.dart';
import '../../pages/labels.dart';
import 'count.dart';
import 'app_details_page.dart';
import 'shell.dart';
import 'template_page.dart';
import '../../ui/dash/dash_nav.dart';

/// Where one app stands, from its own data only: the last build the server
/// reported. There is no publish state in the platform, so there is none here.
enum AppStage { draft, building, failed, canceled, ready, unknown }

AppStage stageOf(AppProject app) {
  final b = app.build;
  // No build known is only a draft when the server said so; a failed read
  // means the state is unknown, and a draft would be an invented answer.
  if (b == null) return app.buildUnknown ? AppStage.unknown : AppStage.draft;
  return switch (b.status) {
    BuildStatus.success => AppStage.ready,
    BuildStatus.failure || BuildStatus.timedOut => AppStage.failed,
    BuildStatus.canceled => AppStage.canceled,
    _ => AppStage.building,
  };
}

String stageLabel(AppStage s) => switch (s) {
  AppStage.draft => 'مسودة',
  AppStage.building => 'قيد البناء',
  AppStage.failed => 'فشل البناء',
  AppStage.canceled => 'أُلغي البناء',
  AppStage.ready => 'جاهز',
  AppStage.unknown => 'حالة غير معروفة',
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
  AppStage? _tab; // null = الكل; a build that was cancelled has its own
  String _sort = 'activity'; // آخر نشاط, الاسم
  final TextEditingController _search = TextEditingController();

  /// The store is bound to whoever is signed in, from the lifecycle, not from
  /// build(). Calling it inside build() made the bind a side effect of
  /// painting: a rebuild could clear the error and restart a load, so the same
  /// failure looked intermittent depending on when Flutter happened to rebuild.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bindStore();
  }

  void _bindStore() {
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    final state = auth?.cubit.state;
    widget.store.bindUser(
      state is AuthSignedIn ? state.session.userId : null,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// [name] is the address the page is pushed under. Without it the route has
  /// no name and the browser drops the fragment (`?d1=1#/apps` became
  /// `?d1=1`), so a reload of the address the owner was just looking at landed
  /// on the platform's 404 page.
  void _open(Widget page, {String? name}) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      settings: name == null ? null : RouteSettings(name: name),
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );

  void _newApp() =>
      _open(DashTemplatePage(features: widget.features, store: widget.store));

  void _details(AppProject a) => _open(
    DashAppDetailsPage(
      features: widget.features,
      store: widget.store,
      appId: a.id,
    ),
    // `#/apps/<id>`: the address onGenerateRoute already opens as the app's
    // page, so «فتح» keeps a hash the owner can reload or share.
    name: '/apps/${a.id}',
  );

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final features = widget.features;
    final auth = features.whereType<AuthFeature>().firstOrNull;
    return BlocConsumer<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      // The user changing is the only thing that re-binds the store, and it is
      // listened for rather than done while building.
      listener: (context, state) => _bindStore(),
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        return ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => DashShell(
            name: name,
            crumbs: const ['لوحة التحكم', 'تطبيقاتي'],
            active: 'apps',
            store: widget.store,
            onNewApp: _newApp,
            onSignOut: auth?.cubit.signOut,
            onHome: () => dashGoHome(context),
            onApps: () {},
            onAccount: () => _open(
              AccountPage(store: widget.store, features: widget.features),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(t, store: widget.store, onNew: _newApp),
                const SizedBox(height: 26),
                _TabsBar(
                  t,
                  tab: _tab,
                  onTab: (s) => setState(() => _tab = s),
                  search: _search,
                  onSearch: () => setState(() {}),
                  apps: widget.store.apps,
                  sort: _sort,
                  onSort: (v) => setState(() => _sort = v),
                ),
                const SizedBox(height: 4),
                _body(t, auth),
                const SizedBox(height: 26),
                _BuildsBlock(t, store: widget.store),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _body(Dash t, AuthFeature? auth) {
    final store = widget.store;
    if (store.loadError != null) {
      // Two different failures, two different answers. An expired session
      // cannot be fixed by retrying: the only way forward is signing in again,
      // so the screen says that and the button goes there.
      if (store.loadNeedsSignIn) {
        return _ErrorState(
          t,
          title: 'انتهت جلستك',
          lines: const [
            'سجّل الدخول من جديد عشان نعرض تطبيقاتك.',
            'التطبيقات اللي بنيتها محفوظة ولم تُفقد.',
          ],
          onRetry: () => auth?.cubit.signOut(),
          action: 'تسجيل الدخول',
        );
      }
      return _ErrorState(
        t,
        title: 'تعذّر جلب تطبيقاتك',
        lines: const [
          'لم يستجب الخادم. التطبيقات التي بنيتها محفوظة ولم تُفقد.',
          'جرّب تاني، ولو المشكلة كملت كلّمنا.',
        ],
        onRetry: store.reload,
      );
    }
    if (store.loading && store.apps.isEmpty) {
      return _SkeletonRows(t);
    }
    final q = _search.text.trim();
    final want = _tab;
    var apps = store.apps.where((a) {
      if (want != null && stageOf(a) != want) return false;
      return q.isEmpty || a.name.contains(q);
    }).toList();
    apps = apps.toList()
      ..sort(
        _sort == 'name'
            ? (a, b) => a.name.compareTo(b.name)
            : (a, b) => b.createdAt.compareTo(a.createdAt),
      );
    if (apps.isEmpty) {
      final searching = q.isNotEmpty || _tab != null;
      return _EmptyState(
        t,
        title: searching ? 'لا يوجد تطبيق بهذا الاسم' : 'لا يوجد تطبيق بعد',
        desc: searching
            ? 'جرّب اسم تاني، أو شيل الفلتر وعرض كل التطبيقات.'
            : 'ابدأ من قالب جاهز، وبَنّاء يطلعلك تطبيق كامل بمكوّناته وشاشاته.',
        onNew: _newApp,
        secondary: searching ? 'عرض كل التطبيقات' : null,
        onSecondary: searching
            ? () {
                _search.clear();
                setState(() => _tab = null);
              }
            : null,
      );
    }
    return _Table(
      t,
      apps: apps,
      onOpen: _details,
      onRename: (a) async {
        await renameAppFlow(context, widget.store, t, a);
        if (mounted) setState(() {});
      },
      onDelete: (a) async {
        final gone = await deleteAppFlow(context, widget.store, t, a);
        if (gone && mounted) setState(() {});
      },
    );
  }
}

/// One state of the apps header: «واحد …» for one, the counted plural above
/// it. The digit is drawn by the dashboard, never typed into the sentence.
String _stateCount(int n, {required String one, required String few}) =>
    n == 1 ? one : '${dashDigits('$n')} $few';

class _Head extends StatelessWidget {
  const _Head(this.t, {required this.store, required this.onNew});

  final Dash t;
  final AppsStore store;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final apps = store.apps;
    final building = apps.where((a) => stageOf(a) == AppStage.building).length;
    final failed = apps.where((a) => stageOf(a) == AppStage.failed).length;
    final canceled = apps.where((a) => stageOf(a) == AppStage.canceled).length;
    // The count picks the word. «واحد» used to be hardcoded, so two failed
    // builds still read «واحد فشل بناؤه» next to a chip that said ٢.
    final bits = <String>[
      dashCount(apps.length, dashApps),
      if (building > 0)
        _stateCount(building, one: 'واحد قيد البناء', few: 'قيد البناء'),
      if (failed > 0)
        _stateCount(failed, one: 'واحد فشل بناؤه', few: 'فشل بناؤهم'),
      if (canceled > 0)
        _stateCount(canceled, one: 'واحد أُلغي بناؤه', few: 'أُلغي بناؤهم'),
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
        // The sidebar already carries this button; the header repeats it
        // only on the widths where the sidebar is dropped.
        if (MediaQuery.sizeOf(context).width < 900)
          DashPrimaryButton(t, label: '+ تطبيق جديد', onTap: onNew),
      ],
    );
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar(
    this.t, {
    required this.tab,
    required this.onTab,
    required this.search,
    required this.onSearch,
    required this.apps,
    required this.sort,
    required this.onSort,
  });

  final Dash t;
  final AppStage? tab;
  final ValueChanged<AppStage?> onTab;
  final TextEditingController search;
  final VoidCallback onSearch;
  final List<AppProject> apps;
  final String sort;
  final ValueChanged<String> onSort;

  @override
  Widget build(BuildContext context) {
    // A cancelled build is not a failure, so it gets its own filter. It only
    // appears when one exists, so the dashboard keeps its five states else.
    final canceled = apps.where((a) => stageOf(a) == AppStage.canceled).length;
    final filters = <(String, AppStage?)>[
      ('الكل', null),
      ('جاهز', AppStage.ready),
      ('مسودة', AppStage.draft),
      ('قيد البناء', AppStage.building),
      ('فشل البناء', AppStage.failed),
      if (canceled > 0) ('أُلغي البناء', AppStage.canceled),
    ];
    final narrow = MediaQuery.sizeOf(context).width < 900;
    final searchBox = Container(
      width: narrow ? null : 300,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(border: Border.all(color: t.line)),
      child: Row(
        children: [
          core.AppIcon('catalog', size: 17, color: t.muted),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: search,
              onChanged: (_) => onSearch(),
              textDirection: TextDirection.rtl,
              cursorColor: t.ink,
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
    );

    final chips = <Widget>[
      for (var i = 0; i < filters.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        DashChip(
          t,
          label: filters[i].$1,
          count: filters[i].$2 == null
              ? apps.length
              : apps.where((a) => stageOf(a) == filters[i].$2).length,
          active: filters[i].$2 == tab,
          onTap: () => onTab(filters[i].$2),
        ),
      ],
    ];

    // A phone has no room for one line: the search keeps its own, and the
    // filters wrap under it.
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchBox,
          const SizedBox(height: 12),
          // A half-cut chip reads as a broken control, so on a phone the
          // filters wrap onto a second line instead of scrolling.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: chips,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('ترتيب:', style: t.p(11, FontWeight.w400, t.muted)),
                const SizedBox(width: 8),
                _SortControl(t, value: sort, onChanged: onSort),
              ],
            ),
          ),
        ],
      );
    }
    return Row(
      children: [
        searchBox,
        const SizedBox(width: 16),
        ...chips,
        const Spacer(),
        _SortControl(t, value: sort, onChanged: onSort),
      ],
    );
  }
}

/// The order control. Two orders only, both real: the newest activity first,
/// or the name.
class _SortControl extends StatelessWidget {
  const _SortControl(this.t, {required this.value, required this.onChanged});

  final Dash t;
  final String value;
  final ValueChanged<String> onChanged;

  static const _labels = {'activity': 'آخر نشاط', 'name': 'الاسم'};

  @override
  Widget build(BuildContext context) => PopupMenuButton<String>(
    key: const Key('apps.sort'),
    tooltip: '',
    padding: EdgeInsets.zero,
    color: t.bg,
    position: PopupMenuPosition.under,
    onSelected: onChanged,
    itemBuilder: (_) => [
      for (final e in _labels.entries)
        PopupMenuItem<String>(
          value: e.key,
          height: 40,
          child: Text(
            e.value,
            style: t.p(
              11.5,
              e.key == value ? FontWeight.w600 : FontWeight.w400,
              e.key == value ? t.ink : t.muted,
            ),
          ),
        ),
    ],
    child: SizedBox(
      height: 32,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_labels[value]!, style: t.p(11, FontWeight.w400, t.muted)),
          const SizedBox(width: 6),
          CustomPaint(size: const Size(9, 5), painter: _Chevron(t.muted)),
        ],
      ),
    ),
  );
}

class _Chevron extends CustomPainter {
  const _Chevron(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.square;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_Chevron old) => old.color != color;
}

class _Table extends StatelessWidget {
  const _Table(
    this.t, {
    required this.apps,
    required this.onOpen,
    required this.onRename,
    required this.onDelete,
  });

  final Dash t;
  final List<AppProject> apps;
  final ValueChanged<AppProject> onOpen;
  final ValueChanged<AppProject> onRename;
  final ValueChanged<AppProject> onDelete;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 900;
    return Column(
      children: [
        Container(
          height: 38,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Expanded(child: _colHead('التطبيق')),
              if (!narrow) _fixed(156, _colHead('النوع')),
              _fixed(narrow ? 92 : 140, _colHead('الحالة')),
              if (!narrow) _fixed(168, _colHead('آخر تحديث')),
              _fixed(132, const SizedBox()),
            ],
          ),
        ),
        for (final a in apps)
          DashAppRow(
            t,
            app: a,
            onTap: () => onOpen(a),
            onRename: () => onRename(a),
            onDelete: () => onDelete(a),
          ),
      ],
    );
  }

  Widget _colHead(String s) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      s,
      style: t
          .p(11, FontWeight.w400, t.muted)
          .copyWith(letterSpacing: 0.08 * 11, height: 1.2),
    ),
  );

  Widget _fixed(double w, Widget child) => SizedBox(width: w, child: child);
}

class DashAppRow extends StatelessWidget {
  const DashAppRow(
    this.t, {
    super.key,
    required this.app,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Dash t;
  final AppProject app;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 900;
    final stage = stageOf(app);
    // Both come from the server, never from a table in the app: the template's
    // Arabic name and the build's version. Missing means the cell stays empty.
    final rawType = app.settings['templateTitle'];
    // A saved app can carry no template name; the catalog still knows which
    // template it was built from, so the cell shows a real name, not a dash.
    var catalogType = '';
    for (final tpl in builtInTemplates) {
      if (tpl.id == app.templateId) catalogType = tpl.title;
    }
    final typeName = rawType is String && rawType.isNotEmpty
        ? rawType
        : catalogType;
    final rawVersion = app.settings['version'];
    // A row with no build shows no version line at all: the same sentence in
    // every row is noise, and the stage column already says where it stands.
    final version = rawVersion is String && rawVersion.isNotEmpty
        ? 'v$rawVersion'
        : '';
    final action = switch (stage) {
      AppStage.ready => 'فتح',
      AppStage.building => 'تابع',
      AppStage.failed => 'أصلح',
      AppStage.canceled => 'عرض',
      AppStage.unknown => 'عرض',
      AppStage.draft => 'كمل',
    };
    // One button per row: the row opens the app, and the menu inside it is a
    // second target. Without this the row reads as a plain group once the menu
    // button joins it, and a screen reader loses the app's own action.
    return Semantics(
      button: true,
      onTap: onTap,
      label: '${app.name} · ${stageLabel(stage)} · $action',
      child: Material(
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
                _AppAvatar(t, name: app.name, templateId: app.templateId),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _Dot(t, stage: stage),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              app.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.p(13.5, FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      if (version.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 18),
                          child: Text(
                            version,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.p(11, FontWeight.w400, t.muted),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!narrow)
                  SizedBox(
                    width: 156,
                    child: Text(
                      typeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.p(11.5, FontWeight.w400, t.ink),
                    ),
                  ),
                SizedBox(
                  width: narrow ? 92 : 140,
                  child: Text(
                    stageLabel(stage),
                    style: t.p(
                      11.5,
                      stage == AppStage.draft
                          ? FontWeight.w400
                          : FontWeight.w600,
                      stage == AppStage.failed
                          ? t.accent
                          : (stage == AppStage.draft ||
                                    stage == AppStage.canceled ||
                                    stage == AppStage.unknown
                                ? t.muted
                                : t.ink),
                    ),
                  ),
                ),
                if (!narrow)
                  SizedBox(
                    width: 168,
                    child: Text(
                      // «آخر تحديث» is the newest thing that happened to the
                      // app: the current build's start when there is one. The
                      // creation date made a build that started minutes ago
                      // read «منذ ساعتين».
                      timeLabel(
                        app.build?.createdAt?.millisecondsSinceEpoch ??
                            app.createdAt,
                      ),
                      style: t.p(11.5, FontWeight.w400, t.muted),
                    ),
                  ),
                SizedBox(
                  width: 132,
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          action,
                          style: t
                              .p(11.5, FontWeight.w600)
                              .copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: t.ink,
                              ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      // Every app has a way out from the list itself: a draft
                      // never reaches its own page, so without this menu a draft
                      // could not be deleted or renamed at all.
                      PopupMenuButton<String>(
                        key: Key('row_menu.${app.id}'),
                        tooltip: 'خيارات التطبيق',
                        padding: EdgeInsets.zero,
                        iconSize: 18,
                        icon: Icon(Icons.more_vert, color: t.muted),
                        onSelected: (v) {
                          if (v == 'rename') {
                            onRename();
                          } else if (v == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem<String>(
                            key: Key('row_menu.rename'),
                            value: 'rename',
                            child: Text('إعادة التسمية'),
                          ),
                          PopupMenuItem<String>(
                            key: Key('row_menu.delete'),
                            value: 'delete',
                            child: Text('حذف التطبيق'),
                          ),
                        ],
                      ),
                    ],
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
              Text('كل البيلدات ‹', style: t.p(11, FontWeight.w400, t.muted)),
            ],
          ),
        ),
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'لا يوجد بناء بعد. أول بناء سيظهر هنا.',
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
                        AppStage.canceled => 'أُلغي',
                        AppStage.unknown => 'غير معروف',
                        AppStage.building => 'جاري',
                        AppStage.draft => '—',
                      },
                      style: t.p(
                        10.5,
                        FontWeight.w400,
                        stageOf(a) == AppStage.failed
                            ? t.accent
                            : (stageOf(a) == AppStage.canceled ||
                                      stageOf(a) == AppStage.unknown
                                  ? t.muted
                                  : t.ink),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'سجل',
                    style: t
                        .p(10.5, FontWeight.w600)
                        .copyWith(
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
                  children: [_bar(17), const SizedBox(width: 10), _bar(170)],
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
    this.secondary,
    this.onSecondary,
  });

  final Dash t;
  final String title;
  final String desc;
  final VoidCallback onNew;

  /// The second action, when the state has one that really does something.
  final String? secondary;
  final VoidCallback? onSecondary;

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
              DashPrimaryButton(t, label: '+ تطبيق جديد', onTap: onNew),
              if (secondary != null) ...[
                const SizedBox(width: 10),
                DashGhostButton(
                  t,
                  label: secondary!,
                  onTap: onSecondary ?? () {},
                ),
              ],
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
    this.action = 'إعادة المحاولة',
  });

  final Dash t;
  final String title;
  final List<String> lines;
  final VoidCallback onRetry;

  /// What the one button under the message says. An expired session offers
  /// signing in; everything else offers a retry.
  final String action;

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
              action,
              style: t
                  .p(11.5, FontWeight.w600)
                  .copyWith(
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

/// The state dot that opens the app's own cell. Filled is reserved for a
/// finished build; every other state is a 1px ring.
class _Dot extends StatelessWidget {
  const _Dot(this.t, {required this.stage});

  final Dash t;
  final AppStage stage;

  @override
  Widget build(BuildContext context) {
    final color = switch (stage) {
      AppStage.ready => t.ink,
      AppStage.building => t.ink,
      AppStage.failed => t.accent,
      AppStage.canceled => t.muted,
      AppStage.unknown => t.muted,
      AppStage.draft => t.muted,
    };
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: stage == AppStage.ready ? color : Colors.transparent,
        border: stage == AppStage.ready ? null : Border.all(color: color),
      ),
    );
  }
}

/// The app's first letter in a square: the tile the shell header uses for the
/// owner, so a row never shows a bare dash where an icon belongs.
class _AppAvatar extends StatelessWidget {
  const _AppAvatar(this.t, {required this.name, this.templateId});

  final Dash t;
  final String name;
  final String? templateId;

  @override
  Widget build(BuildContext context) {
    // The app's own mark, from the template it was built on: an icon that says
    // store, restaurant or bookings. A bare letter in every row told nobody
    // anything, and a template with no icon still falls back to that letter.
    final icon = templateId == null ? null : templateIcon(templateId!);
    return Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: t.line),
      ),
      child: icon == null
          ? Text(AppIcon.letterOf(name), style: t.p(14, FontWeight.w700, t.ink))
          : Icon(icon, size: 18, color: t.ink),
    );
  }
}

/// Asks for a new name and saves it on the app. Used by the row menu, so a
/// draft (which has no page of its own) can be renamed from the list.
Future<void> renameAppFlow(
  BuildContext context,
  AppsStore store,
  Dash t,
  AppProject app,
) async {
  final ctrl = TextEditingController(text: app.name);
  final name = await showDialog<String>(
    context: context,
    builder: (d) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text('إعادة التسمية', style: t.a(17)),
        content: TextField(
          key: const Key('row_rename.field'),
          controller: ctrl,
          autofocus: true,
          style: t.p(14, FontWeight.w500, t.ink),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            key: const Key('row_rename.save'),
            onPressed: () => Navigator.of(d).pop(ctrl.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    ),
  );
  if (name == null || name.isEmpty || name == app.name) return;
  await store.rename(app.id, name);
}

/// Confirms, then deletes the app from the list. Returns true when it went.
Future<bool> deleteAppFlow(
  BuildContext context,
  AppsStore store,
  Dash t,
  AppProject app,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (d) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text('حذف «${app.name}»؟', style: t.a(17)),
        content: Text(
          'سيُحذف من حسابك نهائيًا.',
          style: t.p(13, FontWeight.w400, t.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(d).pop(false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            key: const Key('row_delete.confirm'),
            onPressed: () => Navigator.of(d).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return false;
  await store.remove(app.id);
  return true;
}
