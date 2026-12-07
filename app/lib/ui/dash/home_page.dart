import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../component_info.dart';
import '../../pages/account_page.dart';
import '../../templates.g.dart';
import 'app_details_page.dart';
import 'apps_page.dart';
import 'count.dart';
import 'shell.dart';
import 'template_page.dart';

/// الرئيسية, per the dashboard spec: the page a signed-in owner lands on. It
/// answers "where am I and what is the next step", never "buy from us": no app
/// names, no rows of apps (those live on their own tab), no marketing copy.
class DashHomePage extends StatefulWidget {
  const DashHomePage({super.key, required this.features, required this.store});

  final List<FeatureModule> features;
  final AppsStore store;

  @override
  State<DashHomePage> createState() => _DashHomePageState();
}

class _DashHomePageState extends State<DashHomePage> {
  void _open(Widget page) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      pageBuilder: (_, _, _) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
  );

  void _newApp() =>
      _open(DashTemplatePage(features: widget.features, store: widget.store));

  void _apps() =>
      _open(DashAppsPage(features: widget.features, store: widget.store));

  void _account() =>
      _open(AccountPage(store: widget.store, features: widget.features));

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    final narrow = MediaQuery.sizeOf(context).width < 700;
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        widget.store.bindUser(session?.userId);
        return ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => DashShell(
            name: name,
            crumbs: const ['لوحة التحكم', 'الرئيسية'],
            active: 'home',
            store: widget.store,
            onNewApp: _newApp,
            onHome: () {},
            onApps: _apps,
            onAccount: _account,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Hero(
                  t,
                  narrow: narrow,
                  onNew: _newApp,
                  onApps: _apps,
                ),
                SizedBox(height: narrow ? 24 : 34),
                _StatusLine(
                  t,
                  store: widget.store,
                  onApps: _apps,
                ),
                SizedBox(height: narrow ? 20 : 26),
                _Numbers(t, store: widget.store, narrow: narrow),
                SizedBox(height: narrow ? 28 : 34),
                _Steps(t, narrow: narrow),
                if (widget.store.apps.isNotEmpty) ...[
                  SizedBox(height: narrow ? 28 : 34),
                  _RecentApps(
                    t,
                    store: widget.store,
                    onAll: _apps,
                    onOpen: (a) => _open(
                      DashAppDetailsPage(
                        features: widget.features,
                        store: widget.store,
                        appId: a.id,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The hero: one line, one sentence under it, and the two actions. It is not
/// data, so it shows immediately in every state.
class _Hero extends StatelessWidget {
  const _Hero(
    this.t, {
    required this.narrow,
    required this.onNew,
    required this.onApps,
  });

  final Dash t;
  final bool narrow;
  final VoidCallback onNew;
  final VoidCallback onApps;

  @override
  Widget build(BuildContext context) {
    final actions = narrow
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HomeButton(
                t,
                label: 'تطبيق جديد',
                onTap: onNew,
                height: 44,
                primary: true,
              ),
              const SizedBox(height: 10),
              _HomeButton(
                t,
                label: 'تطبيقاتي',
                onTap: onApps,
                height: 44,
                primary: false,
              ),
            ],
          )
        : Row(
            children: [
              _HomeButton(
                t,
                label: 'تطبيق جديد',
                onTap: onNew,
                primary: true,
              ),
              const SizedBox(width: 10),
              _HomeButton(
                t,
                label: 'تطبيقاتي',
                onTap: onApps,
                primary: false,
              ),
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            'ابنِ تطبيقك',
            maxLines: narrow ? 3 : 1,
            style: t.a(30).copyWith(height: 1.35),
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'اختار القالب والفيتشرز، شوف المعاينة، ونزّل التطبيق.',
            style: t.p(12, FontWeight.w400, t.muted).copyWith(height: 1.6),
          ),
        ),
        const SizedBox(height: 24),
        actions,
      ],
    );
  }
}

/// The status line: one sentence about the owner's own apps, and the way to
/// them. It never lists them.
class _StatusLine extends StatelessWidget {
  const _StatusLine(this.t, {required this.store, required this.onApps});

  final Dash t;
  final AppsStore store;
  final VoidCallback onApps;

  @override
  Widget build(BuildContext context) {
    final apps = store.apps;
    final building = apps.where((a) => stageOf(a) == AppStage.building).length;
    final failed = apps.where((a) => stageOf(a) == AppStage.failed).length;
    final loading = store.loading && apps.isEmpty;
    final error = store.loadError != null;

    final String text;
    if (error) {
      text = 'الأرقام مش متاحة دلوقتي';
    } else if (loading) {
      text = '';
    } else if (apps.isEmpty) {
      text = 'لسه مفيش تطبيق — ابدأ من قالب';
    } else {
      final bits = <String>[
        'عندك ${dashCount(apps.length, dashApps)}',
        if (building == 1) 'واحد قيد البناء',
        if (building > 1) '${dashDigits('$building')} قيد البناء',
        if (failed == 1) 'واحد فشل بناؤه',
        if (failed > 1) '${dashDigits('$failed')} فشل بناؤهم',
      ];
      text = bits.join(' · ');
    }

    return Row(
      children: [
        if (loading)
          Container(width: 220, height: 12, color: t.field)
        else
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ),
        if (error)
          _Link(t, label: 'حاول تاني', onTap: store.reload)
        else
          _Link(t, label: 'روح لتطبيقاتي', onTap: onApps),
      ],
    );
  }
}

/// The platform's own numbers: how many templates, features and kinds it
/// carries. They come from the catalog in the code, not from the owner's
/// account, so they stay true while the server is away.
class _Numbers extends StatelessWidget {
  const _Numbers(this.t, {required this.store, required this.narrow});

  final Dash t;
  final AppsStore store;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final templates = builtInTemplates.length;
    // The ready-made kinds, not the blank one: the platform ships three app
    // types, and «فاضي» is a starting point, not a type.
    final kinds = builtInTemplates
        .where((x) => x.id != 'blank')
        .map((x) => x.kind)
        .toSet()
        .length;
    final features = componentInfo.length;
    final loading = store.loading && store.apps.isEmpty;
    final cells = <(String, String)>[
      ('$templates', 'قوالب'),
      ('$features', 'فيتشر'),
      ('$kinds', 'أنواع تطبيقات'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: t.line),
          bottom: BorderSide(color: t.line),
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, cell) in cells.indexed) ...[
              if (i > 0) Container(width: 1, color: t.line),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (loading)
                        Container(width: 34, height: 21, color: t.field)
                      else
                        Text(
                          dashDigits(cell.$1),
                          style: t.a(21).copyWith(height: 1.2),
                        ),
                      const SizedBox(height: 6),
                      Text(
                        cell.$2,
                        style: t.p(11, FontWeight.w400, t.muted),
                      ),
                    ],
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

/// How a platform app gets built: three steps, in a row on a wide page and one
/// under the other on a phone.
class _Steps extends StatelessWidget {
  const _Steps(this.t, {required this.narrow});

  final Dash t;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final steps = <(String, String, String)>[
      ('١', 'اختار القالب', 'من ${dashDigits('${builtInTemplates.length}')} قوالب جاهزة'),
      ('٢', 'اختار الفيتشرز', 'من ${dashDigits('${componentInfo.length}')} فيتشر'),
      ('٣', 'ابني ونزّل', 'APK وملف المصدر'),
    ];
    Widget step((String, String, String) s) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 21,
          height: 21,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Text(
            s.$1,
            style: t.p(11, FontWeight.w600, t.ink).copyWith(height: 1.1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.$2, style: t.p(13, FontWeight.w600, t.ink)),
              const SizedBox(height: 4),
              Text(s.$3, style: t.p(11, FontWeight.w400, t.muted)),
            ],
          ),
        ),
      ],
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in steps.indexed) ...[
            if (i > 0) ...[
              const SizedBox(height: 16),
              Container(height: 1, color: t.line),
              const SizedBox(height: 16),
            ],
            step(s),
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, s) in steps.indexed) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(width: 1, height: 38, color: t.line),
            ),
          Expanded(child: step(s)),
        ],
      ],
    );
  }
}

class _Link extends StatelessWidget {
  const _Link(this.t, {required this.label, required this.onTap});

  final Dash t;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      // A drawn rule, not TextDecoration.underline: with the Arabic face the
      // engine puts the underline inside the descenders, so it reads as a
      // strike-through.
      child: Container(
        padding: const EdgeInsets.only(bottom: 2),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.ink, width: 1)),
        ),
        child: Text(label, style: t.p(12, FontWeight.w600, t.ink).copyWith(height: 1.2)),
      ),
    ),
  );
}

/// The hero's two actions. The shared buttons are 40 high; a phone wants 44
/// and the full width, so this one takes the height it is given.
class _HomeButton extends StatelessWidget {
  const _HomeButton(
    this.t, {
    required this.label,
    required this.onTap,
    required this.primary,
    this.height = 40,
  });

  final Dash t;
  final String label;
  final VoidCallback onTap;
  final bool primary;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    color: primary ? t.ink : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: primary ? null : BoxDecoration(border: Border.all(color: t.line)),
        child: Text(
          label,
          style: t.p(12, FontWeight.w600, primary ? t.bg : t.ink).copyWith(height: 1.2),
        ),
      ),
    ),
  );
}

/// The owner's newest apps, drawn with the same row «تطبيقاتي» uses, so the
/// two screens can never drift. Hidden when there is no app at all.
class _RecentApps extends StatelessWidget {
  const _RecentApps(
    this.t, {
    required this.store,
    required this.onAll,
    required this.onOpen,
  });

  final Dash t;
  final AppsStore store;
  final VoidCallback onAll;
  final void Function(AppProject) onOpen;

  @override
  Widget build(BuildContext context) {
    final apps = [...store.apps]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text('آخر التطبيقات', style: t.p(12, FontWeight.w600, t.ink)),
            const Spacer(),
            _Link(t, label: 'كل التطبيقات', onTap: onAll),
          ],
        ),
        const SizedBox(height: 4),
        for (final a in apps.take(3))
          DashAppRow(t, app: a, onTap: () => onOpen(a)),
      ],
    );
  }
}
