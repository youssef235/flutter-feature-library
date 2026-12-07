import 'package:app_core/app_core.dart';

import 'ui/platform_features.dart';
import 'ui/pui.dart';

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/account_page.dart';
import 'pages/templates_page.dart';

import 'app_pages.dart';
import 'apps_api.dart';
import 'apps_store.dart';

MidnightTint get _tint => MidnightTint.platform;

/// "تطبيقاتي" dashboard of بَنّاء, built from design/platform/09-myapps.
///
/// Host code: it reads the signed-in session from the auth feature's public
/// cubit and lists every composed feature module as a component.
class HomeScreen extends StatefulWidget {
  HomeScreen({super.key, required this.features, AppsStore? store})
    : store = store ?? AppsStore.instance;

  final List<FeatureModule> features;
  final AppsStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

void _push(BuildContext context, Widget page) => Navigator.of(context).push(
  PageRouteBuilder<void>(
    pageBuilder: (_, _, _) => page,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
  ),
);

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
  }

  void _newApp() => _push(
    context,
    NewAppWizard(features: widget.features, store: widget.store),
  );
  void _templates() => _push(
    context,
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
  void _help() => _push(context, const HelpPage());
  void _components() => Navigator.of(context).pushNamed('/components');
  void _account() => _push(context, AccountPage(store: widget.store, features: widget.features));
  void _details(AppProject a, {bool dashboard = false}) => _push(
    context,
    AppDetailsPage(
      features: widget.features,
      store: widget.store,
      appId: a.id,
      dashboard: dashboard,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final features = widget.features;
    final auth = features.whereType<AuthFeature>().firstOrNull;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PuiScaffold(
        tint: _tint,
        child: BlocBuilder<AuthCubit, AuthState>(
          bloc: auth?.cubit,
          builder: (context, state) {
            final session = state is AuthSignedIn ? state.session : null;
            final name = (session?.displayName.isNotEmpty ?? false)
                ? session!.displayName
                : (session?.email ?? '');
            final first = name.split(' ').first;
            widget.store.bindUser(session?.userId);
            return ListenableBuilder(
              listenable: widget.store,
              builder: (context, _) => ListView(
                padding: puiGutter(context),
                children: [
                  _NavBar(
                    name: name,
                    wide: wide,
                    onSignOut: auth?.cubit.signOut,
                    onTemplates: _templates,
                    onComponents: _components,
                    onHelp: _help,
                    onAccount: _account,
                  ),
                  const SizedBox(height: 28),
                  _PageHead(first: first, wide: wide, onNew: _newApp),
                  if (!wide) ...[
                    const SizedBox(height: 14),
                    _QuickLinks(
                      onHome: () => Navigator.of(context)
                          .pushNamedAndRemoveUntil('/home', (_) => false),
                      onTemplates: _templates,
                      onComponents: _components,
                      onHelp: _help,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _Stats(wide: wide, store: widget.store),
                  const SizedBox(height: 22),
                  if (widget.store.loadError != null) ...[
                    _LoadError(
                      message: widget.store.loadError!,
                      onRetry: widget.store.reload,
                    ),
                    const SizedBox(height: 14),
                  ] else if (widget.store.loading &&
                      widget.store.apps.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ],
                  _AppsList(
                    wide: wide,
                    store: widget.store,
                    onDetails: _details,
                  ),
                  const SizedBox(height: 26),
                  PlatformFeaturesSection(
                    wide: wide,
                    onOpen: (f) =>
                        _push(context, PlatformFeaturePage(feature: f)),
                  ),
                  const SizedBox(height: 20),
                  _Activity(store: widget.store),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({
    required this.name,
    required this.wide,
    this.onSignOut,
    required this.onTemplates,
    required this.onComponents,
    required this.onHelp,
    required this.onAccount,
  });

  final String name;
  final bool wide;
  final VoidCallback? onSignOut;
  final VoidCallback onTemplates;
  final VoidCallback onComponents;
  final VoidCallback onHelp;
  final VoidCallback onAccount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          key: const Key('home.brand'),
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/home', (_) => false),
          child: const PuiBrand(),
        ),
        if (wide) ...[
          const Spacer(),
          _NavLink(
            'الرئيسية',
            onTap: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/home', (_) => false),
          ),
          const _NavLink('تطبيقاتي', active: true),
          _NavLink('القوالب', onTap: onTemplates),
          _NavLink('المكوّنات', onTap: onComponents),
          _NavLink('المساعدة', onTap: onHelp),
        ],
        const Spacer(),
        IconButton(
          key: const Key('home.account'),
          tooltip: 'الحساب',
          onPressed: onAccount,
          icon: const Icon(Icons.person_outline_rounded, size: 20),
          color: Pui.ink,
        ),
        const SizedBox(width: 6),
        GestureDetector(
          key: const Key('home.signOut'),
          onTap: onSignOut,
          child: Tooltip(
            message: 'تسجيل الخروج',
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Pui.surface2,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Icon(
                Icons.logout_rounded,
                size: 18,
                color: Pui.ink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink(this.label, {this.active = false, this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Pui.ink : Pui.muted,
          fontSize: 13.5,
          fontWeight: active ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    ),
  );
}

class _QuickLinks extends StatelessWidget {
  const _QuickLinks({
    required this.onHome,
    required this.onTemplates,
    required this.onComponents,
    required this.onHelp,
  });

  final VoidCallback onHome;
  final VoidCallback onTemplates;
  final VoidCallback onComponents;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    // The same five destinations the wide navigation shows, in two even rows
    // on a phone so none of them hides off the edge or hangs alone.
    Widget chip(String label, {VoidCallback? onTap, bool active = false}) =>
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? Pui.accentSoft : Pui.surface2,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: active ? Pui.accent : Pui.line),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: active ? Pui.accent : Pui.ink,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
    Widget row(List<Widget> items) => Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: items[i]),
        ],
      ],
    );
    return Column(
      children: [
        row([
          chip('الرئيسية', onTap: onHome),
          chip('تطبيقاتي', active: true),
          chip('القوالب', onTap: onTemplates),
        ]),
        const SizedBox(height: 8),
        row([
          chip('المكوّنات', onTap: onComponents),
          chip('المساعدة', onTap: onHelp),
        ]),
      ],
    );
  }
}

class _PageHead extends StatelessWidget {
  const _PageHead({
    required this.first,
    required this.wide,
    required this.onNew,
  });

  final String first;
  final bool wide;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context) {
    final titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          first.isEmpty ? 'أهلًا بيك' : 'أهلًا $first',
          style: TextStyle(
            color: Pui.ink,
            fontSize: wide ? 36 : 28,
            fontWeight: FontWeight.w900,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'ابنِ تطبيقك من مميزات جاهزة، وشوف كل تطبيقاتك وحالتها من هنا.',
          style: TextStyle(color: Pui.ink, fontSize: 14.5, height: 1.7),
        ),
      ],
    );
    final button = SizedBox(
      width: 190,
      child: PuiButton(
        tint: _tint,
        label: 'تطبيق جديد',
        icon: Icons.add,
        roomy: true,
        onPressed: onNew,
      ),
    );
    // A plain page head, like a deployments page: the greeting and what the
    // page holds, then the one action. No tinted banner over the list.
    return Padding(
      padding: EdgeInsets.symmetric(vertical: wide ? 6 : 2),
      child: wide
          ? Row(
              children: [
                Expanded(child: titles),
                button,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titles, const SizedBox(height: 14), button],
            ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.wide, required this.store});

  final bool wide;
  final AppsStore store;

  /// Counts read in Latin digits (29), never Arabic-Indic (٢٩), like every
  /// other number in the app.
  static String _d(int n) => latinDigits(n);

  @override
  Widget build(BuildContext context) {
    final items = [
      (_d(store.apps.length), appsNoun(store.apps.length), true),
      (_d(store.readyCount), readyAppsNoun(store.readyCount), false),
      (_d(store.buildsCount), startedAppsNoun(store.buildsCount), false),
      (_d(store.componentsUsed), usedComponentsNoun(store.componentsUsed), false),
    ];
    Widget tile((String, String, bool) s) => PuiCard(
      color: Pui.tile(items.indexOf(s)),
      radius: 2,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.$1,
            style: TextStyle(
              color: Pui.ink,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            s.$2,
            style: TextStyle(
              color: Pui.ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    if (wide) {
      return Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 16),
            Expanded(child: tile(items[i])),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var r = 0; r < 2; r++) ...[
          if (r > 0) const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: tile(items[r * 2])),
              const SizedBox(width: 12),
              Expanded(child: tile(items[r * 2 + 1])),
            ],
          ),
        ],
      ],
    );
  }
}

class _AppsList extends StatelessWidget {
  const _AppsList({
    required this.wide,
    required this.store,
    required this.onDetails,
  });

  final bool wide;
  final AppsStore store;
  final void Function(AppProject, {bool dashboard}) onDetails;

  @override
  Widget build(BuildContext context) {
    final apps = store.apps;
    return Container(
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Pui.line),
      ),
      child: Column(
        children: [
          // One row per app, like a deployments list: what the list holds and
          // how many, then the rows themselves.
          Padding(
            padding: EdgeInsets.fromLTRB(18, 12, 18, 12),
            child: Row(
              children: [
                Text(
                  'تطبيقاتك',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                // The welcome banner right above carries the only "new app"
                // button, so the list does not repeat it.
                Text(
                  apps.isEmpty ? 'مفيش تطبيقات' : 'مرتّبة بالأحدث',
                  style: TextStyle(color: Pui.muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(height: 1, color: Pui.line),
          if (apps.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 22),
              child: Row(
                children: [
                  PuiStatusDot(color: Pui.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'لسه مفيش تطبيقات. ابدأ من «تطبيق جديد».',
                      style: TextStyle(color: Pui.muted, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            )
          else
            for (var i = 0; i < apps.length; i++) ...[
              _AppRow(
                app: apps[i],
                wide: wide,
                onDetails: () => onDetails(apps[i]),
                onDashboard: () => onDetails(apps[i], dashboard: true),
              ),
              if (i < apps.length - 1)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  color: Pui.line,
                ),
            ],
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.wide,
    required this.onDetails,
    required this.onDashboard,
  });

  final AppProject app;
  final bool wide;
  final VoidCallback onDetails;
  final VoidCallback onDashboard;

  @override
  Widget build(BuildContext context) {
    final t = app.template;
    final status = app.buildStatus;
    final ready = status == BuildStatus.success;
    final running = app.building;
    final failed =
        status == BuildStatus.failure || status == BuildStatus.timedOut;
    final badge = status == null ? 'مسودة' : status.label;
    final dotColor = ready
        ? Pui.accent
        : failed
        ? Pui.danger
        : running
        ? Pui.warn
        : Pui.muted;
    final meta =
        '${t.kind} · ${componentsLabel(app.components.length)} · '
        '${timeLabel(app.createdAt)}';
    return InkWell(
      key: Key('app.row.${app.id}'),
      onTap: onDetails,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
        child: Column(
          children: [
            Row(
              children: [
                PuiStatusDot(color: dotColor),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              app.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Pui.ink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (wide) ...[
                            const SizedBox(width: 8),
                            Text(
                              badge,
                              style: TextStyle(
                                color: dotColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Pui.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: wide ? 126 : 84,
                  child: _MiniButton(
                    !wide
                        ? 'تفاصيل'
                        : running
                        ? 'متابعة البناء'
                        : ready
                        ? 'تفاصيل وتحميل'
                        : 'تفاصيل وبناء',
                    primary: false,
                    onTap: onDetails,
                  ),
                ),
                if (ready && wide) ...[
                  const SizedBox(width: 9),
                  SizedBox(
                    width: 118,
                    child: _MiniButton(
                      'لوحة التحكم',
                      primary: false,
                      onTap: onDashboard,
                    ),
                  ),
                ],
              ],
            ),
            if (running) ...[
              const SizedBox(height: 11),
              const ClipRRect(
                borderRadius: BorderRadius.all(Radius.circular(2)),
                child: SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(
                    color: Pui.warn,
                    backgroundColor: Pui.soft,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton(this.label, {required this.primary, required this.onTap});

  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: primary ? Pui.primary : Pui.surface2,
        borderRadius: BorderRadius.circular(2),
        border: primary ? null : Border.all(color: Pui.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: primary ? Colors.white : Pui.ink,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _Activity extends StatelessWidget {
  const _Activity({required this.store});

  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    final rows = store.activity.take(6).toList();
    Color dot(String k) => switch (k) {
      'ready' => Pui.accent,
      'building' => Pui.warn,
      _ => const Color(0xFF8B5CF6),
    };
    // The same panel as the apps list: a header, a hairline, then one row per
    // event with its time at the end of the line.
    return Container(
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Pui.line),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
            child: Row(
              children: [
                Text(
                  'آخر النشاطات',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          Container(height: 1, color: Pui.line),
          if (rows.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'لسه مفيش نشاط. ابدأ بتطبيق جديد.',
                  style: TextStyle(color: Pui.muted, fontSize: 12.5),
                ),
              ),
            )
          else
            for (var i = 0; i < rows.length; i++) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                child: Row(
                  children: [
                    PuiStatusDot(color: dot(rows[i].kind)),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        rows[i].text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Pui.ink, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timeLabel(rows[i].at),
                      style: TextStyle(color: Pui.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (i < rows.length - 1)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(horizontal: 18),
                  color: Pui.line,
                ),
            ],
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PuiCard(
      radius: 2,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              key: const Key('apps_load_error'),
              style: const TextStyle(color: Pui.danger, fontSize: 13),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('إعادة المحاولة')),
        ],
      ),
    );
  }
}
