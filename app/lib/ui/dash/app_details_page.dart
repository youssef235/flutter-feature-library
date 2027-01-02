import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../apps_api.dart';
import '../build_choices.dart';
import '../build_stages.dart';
import '../../app_deep_link.dart';
import '../../broadcast_dialog.dart';
import '../../component_info.dart';
import '../../dashboard_pages.dart';
import '../../shell/embed_route.dart';
import '../../shell/inline_preview.dart';
import '../../shell/phone_frame.dart';
import '../../pages/account_page.dart';
import '../../pages/design_section.dart';
import '../../pages/details_page.dart';
import '../../pages/wizard/component_picker.dart';
import '../../apps_store.dart';
import '../../pages/wizard/new_app_wizard.dart';
import 'app_preview_page.dart';
import 'dash_nav.dart';
import 'shell.dart';

/// One app, seen from the platform side: where its build stands, what came out
/// of it, and the few facts that belong to the app rather than to the person.
///
/// Two columns on a desktop (700 main + 36 gap + 340 side) and one column on a
/// phone, with the side blocks stacked under the main ones.
class DashAppDetailsPage extends StatefulWidget {
  const DashAppDetailsPage({
    super.key,
    required this.store,
    required this.features,
    required this.appId,
  });

  final AppsStore store;
  final List<FeatureModule> features;
  final String appId;

  @override
  State<DashAppDetailsPage> createState() => _DashAppDetailsPageState();
}

class _DashAppDetailsPageState extends State<DashAppDetailsPage> {
  @override
  void initState() {
    super.initState();
    // A build can have started before this page opened: in another tab, on
    // another device, or in the create flow that just navigated here. Ask the
    // server once on open and let the store's poller carry it from there, so
    // the page never opens on a state it cannot see.
    unawaited(widget.store.loadBuilds(widget.appId));
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final features = widget.features;
    final appId = widget.appId;
    final auth = features.whereType<AuthFeature>().firstOrNull;
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final owner = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        store.bindUser(session?.userId);
        return ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final app = store.byId(appId);
            if (app == null) {
              return DashShell(
                name: owner,
                crumbs: const ['تطبيقاتي', 'تفاصيل التطبيق'],
                active: 'apps',
                store: store,
                onHome: () => dashGoHome(context),
            onApps: () => dashGoApps(context),
                onAccount: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        AccountPage(store: store, features: features),
                  ),
                ),
                child: _MissingApp(t: Dash.of(context), store: store),
              );
            }
            return DashShell(
              name: owner,
              crumbs: ['تطبيقاتي', app.name],
              active: 'apps',
              store: store,
              onHome: () => dashGoHome(context),
              onApps: () => dashGoApps(context),
              onAccount: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AccountPage(store: store, features: features),
                ),
              ),
              child: _Body(
                t: Dash.of(context),
                store: store,
                features: features,
                app: app,
              ),
            );
          },
        );
      },
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.t,
    required this.store,
    required this.features,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final List<FeatureModule> features;
  final AppProject app;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final twoColumns = width >= 1000;
    final main = _Main(t: t, store: store, features: features, app: app);
    if (!twoColumns) {
      // One column on a phone: the side blocks stack under the main ones
      // instead of disappearing.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          main,
          const SizedBox(height: 24),
          _Side(t: t, store: store, app: app, features: features),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: main),
        const SizedBox(width: 36),
        SizedBox(
          width: 340,
          child: _Side(t: t, store: store, app: app, features: features),
        ),
      ],
    );
  }
}

class _Main extends StatelessWidget {
  const _Main({
    required this.t,
    required this.store,
    required this.features,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final List<FeatureModule> features;
  final AppProject app;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Header(t: t, store: store, app: app),
      const SizedBox(height: 24),
      _BuildState(t: t, app: app, stale: store.buildStatusStale(app.id)),
      const SizedBox(height: 12),
      // The same choice set as the first-time flow, behind one press: a
      // rebuild here used to be a single button that always built the
      // default APK, so an emulator build or the iOS file could not
      // be asked for from this page at all.
      _BuildChoicesRow(t: t, store: store, app: app),
      const SizedBox(height: 24),
      _Delivery(t: t, store: store, app: app),
      const SizedBox(height: 24),
      // The app's colours, above the preview they change: a pick saves on the
      // spot and the panel under it reloads with the new look.
      DesignSection(store: store, app: app),
      const SizedBox(height: 24),
      _Preview(t: t, app: app),
      const SizedBox(height: 24),
      _Components(t: t, store: store, features: features, app: app),
      const SizedBox(height: 24),
      _Notifications(t: t, store: store, app: app),
    ],
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.t, required this.store, required this.app});

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final meta = [app.template.title, _stateWord(app)].join(' · ');
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(app.name, style: t.a(30)),
        const SizedBox(height: 10),
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: app.hasSuccessfulBuild ? t.ink : t.muted,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(meta, style: t.p(12, FontWeight.w400, t.muted)),
            ),
          ],
        ),
      ],
    );
    final action = _action(context);
    final dashboard = _dashboard(context);
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 16),
          SizedBox(height: 44, child: action),
          const SizedBox(height: 10),
          SizedBox(height: 44, child: dashboard),
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: title),
        const SizedBox(width: 16),
        SizedBox(height: 40, child: dashboard),
        const SizedBox(width: 12),
        SizedBox(height: 40, child: action),
      ],
    );
  }

  /// The app's own dashboard, for every app: the pages it manages are the same
  /// ones a store or a menu app opens, and the owner never has to know an
  /// address. Before this, the button existed only for an app carrying a
  /// catalog, so every other app type had no way in at all.
  Widget _dashboard(BuildContext context) => DashGhostButton(
    t,
    key: const Key('dash_open_dashboard'),
    label: 'لوحة التحكم',
    onTap: () => Navigator.of(context).pushNamed(appDashboardRoute(app.id)),
  );

  /// One button, and it is the one this state calls for. A disabled button is
  /// drawn in full ink with a border, never faded: the words stay readable.
  Widget _action(BuildContext context) {
    if (app.buildsLoading) {
      return DashGhostButton(
        t,
        label: 'نجلب حالة البناء…',
        enabled: false,
        onTap: () {},
      );
    }
    if (app.building) {
      return DashGhostButton(
        t,
        label: 'يوجد بناء جارٍ',
        enabled: false,
        onTap: () {},
      );
    }
    // Nothing known about the build is not the same as no build: offering
    // «ابدأ البناء» here would queue a second build on top of a running one.
    if (app.build == null && app.buildUnknown) {
      return DashGhostButton(
        t,
        label: 'تعذّر جلب حالة البناء',
        enabled: false,
        onTap: () {},
      );
    }
    final build = app.deliverable;
    if (build != null) {
      final ios = build.target == BuildTarget.ios;
      return DashPrimaryButton(
        t,
        label: ios ? 'تحميل ملف iOS' : 'تحميل APK',
        onTap: () async {
          final messenger = ScaffoldMessenger.maybeOf(context);
          try {
            if (ios) {
              await store.downloadIos(app.id, buildId: build.buildId);
            } else {
              await store.downloadApk(app.id, buildId: build.buildId);
            }
          } on AppsFailure catch (e) {
            messenger?.showSnackBar(SnackBar(content: Text(e.message)));
          }
        },
      );
    }
    return DashPrimaryButton(
      t,
      label: app.build == null ? 'ابدأ البناء' : 'جرّب مجددًا',
      onTap: () => showBuildSheet(context, store: store, app: app),
    );
  }
}

/// Where the build stands, as one row. The words come from the build itself:
/// no state is invented and a finished app never says «قيد البناء».
/// How long a build has been running, the way a wait is read: 3:12.
String _elapsed(DateTime startedAt) {
  final s = DateTime.now().difference(startedAt).inSeconds;
  if (s < 0) return '0:00';
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

/// The raw text behind a failure, on demand: GitHub's own answer, a Gradle
/// line, a JSON body. The sentence above it is the Arabic reason; this exists
/// so the reason is never lost and never printed in English as if it were one.
class _FailureDetails extends StatefulWidget {
  const _FailureDetails({required this.t, required this.detail});

  final Dash t;
  final String detail;

  @override
  State<_FailureDetails> createState() => _FailureDetailsState();
}

class _FailureDetailsState extends State<_FailureDetails> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton(
          key: const Key('build.failure.details'),
          onPressed: () => setState(() => _open = !_open),
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 34),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Text(
            _open ? 'إخفاء التفاصيل' : 'التفاصيل',
            style: t.p(12, FontWeight.w600, t.muted),
          ),
        ),
        if (_open)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: t.shade,
              border: Border.all(color: t.line),
            ),
            child: SelectableText(
              widget.detail,
              key: const Key('build.failure.detail.text'),
              textDirection: TextDirection.ltr,
              style: t.p(11, FontWeight.w400, t.muted).copyWith(height: 1.45),
            ),
          ),
      ],
    );
  }
}

class _BuildState extends StatelessWidget {
  const _BuildState({
    required this.t,
    required this.app,
    this.stale = false,
  });

  final Dash t;
  final AppProject app;

  /// The last few status reads failed: the state on screen is the last one the
  /// server gave, not the build's state now. The clock stops saying a build is
  /// running when the page cannot know that any more.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final build = app.build;
    final canceled = build?.status == BuildStatus.canceled;
    final failed =
        build != null &&
        !canceled &&
        (build.status == BuildStatus.failure ||
            build.status == BuildStatus.timedOut);
    final ready = app.hasSuccessfulBuild;
    final unknown = build == null && app.buildUnknown;
    final word = app.buildsLoading
        ? 'نجلب حالة البناء…'
        : stale
        ? 'تعذّر قراءة حالة البناء'
        : app.building
        ? 'قيد البناء'
        : canceled
        ? 'أُلغي البناء'
        : (ready
              ? 'جاهز'
              : (failed
                    ? 'فشل البناء'
                    : (unknown ? 'حالة البناء غير معروفة' : 'لا يوجد بناء بعد')));
    // No duration is written by hand here: while a build runs the screen
    // counts how long it has actually been running, and the stages view adds
    // what is left only when the server's medians back that number.
    final note = app.buildsLoading
        ? ''
        : app.building
        // With stages on screen the staged view already counts the running
        // time from the same start; two counters with two values read as a
        // contradiction, so the row stays silent and the view speaks.
        ? (build == null || build.stages.isNotEmpty
              ? 'بنبلّغك أول ما يخلص'
              : (build.createdAt == null
                    ? 'بنبلّغك أول ما يخلص'
                    : 'بيتبني من ${_elapsed(build.createdAt!)}'))
        : canceled
        ? 'أُلغي البناء قبل اكتماله، ولم يفشل'
        : (ready
              ? 'آخر بيلد ناجح'
              : (failed
                    ? buildFailureText(build)
                    : (unknown
                          ? 'آخر محاولة للسيرفر ما رجعتش بحالة، جرّب تحديث الصفحة'
                          : 'لم يُجرَ بناء لهذا التطبيق بعد')));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(t, 'حالة البيلد'),
        const SizedBox(height: 12),
        Container(
          height: 56,
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: t.line),
              bottom: BorderSide(color: t.line),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: failed ? t.accent : t.ink,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(word, style: t.p(13, FontWeight.w600, t.ink)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.p(11, FontWeight.w400, t.muted),
                ),
              ),
            ],
          ),
        ),
        // Who is doing the work, when the server says. No row when it does
        // not: a guess about the machine is worse than silence.
        if (build != null && buildExecutorLabel(build) != null)
          Container(
            key: const Key('build.executor'),
            height: 40,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                Text('بيتبني على', style: t.p(11, FontWeight.w400, t.muted)),
                const Spacer(),
                Text(
                  buildExecutorLabel(build)!,
                  style: t.p(12, FontWeight.w600, t.ink),
                ),
              ],
            ),
          ),
        // A failure always says why, on its own line and in full. It used to
        // be squeezed into one ellipsised line above, which read as a silent
        // stop.
        if (build != null && failed)
          Container(
            key: const Key('build.failure'),
            width: double.infinity,
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: t.shade,
              border: Border.all(color: const Color(0xFFD92D20)),
            ),
            child: Text(
              buildFailureText(build),
              style: t.p(12, FontWeight.w600, const Color(0xFFD92D20)),
            ),
          ),
        // The machine's own words, behind a tap. A real reason must never be
        // thrown away, and a platform-side bug is easier to report with it.
        if (build != null && failed && buildFailureDetail(build).isNotEmpty)
          _FailureDetails(t: t, detail: buildFailureDetail(build)),
        // The stages only exist while the server reports them; a finished
        // build read from the history list carries none, and then the state
        // row above is the whole story. When they are there, the same staged
        // view as the create screen draws them: names, the running one, and
        // how much is left from the server's medians.
        if (build != null && build.stages.isNotEmpty && !stale)
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: BuildStagesView(
              key: const Key('build.stages'),
              stages: [
                for (final s in build.stages)
                  StageEntry(
                    s.title,
                    key: s.key,
                    status: s.status.name.toUpperCase(),
                    estimate: s.medianMs,
                  ),
              ],
              // A build that has stopped has no stage running: the server's
              // last stage can still say "running" while the build itself is
              // finished, and a clock that keeps counting reads as a hang.
              activeIndex: build.status.terminal
                  ? -1
                  : StageEntry.activeIndexFrom([
                      for (final s in build.stages)
                        StageEntry(
                          s.title,
                          key: s.key,
                          status: s.status.name.toUpperCase(),
                        ),
                    ]),
              // The server reports each stage's status: the clock must not
              // overrule it.
              followEstimates: false,
              startedAt: build.createdAt,
              accent: t.accent,
              ink: t.ink,
              muted: t.muted,
              line: t.line,
            ),
          ),
      ],
    );
  }
}

/// «اختار نوع البناء»: one press opens the same set of build choices the
/// first-time flow offers (APK للموبايل / للمحاكي / مجمّع، iOS). Drawn
/// while the build can be asked for; a running build has nothing to ask.
class _BuildChoicesRow extends StatelessWidget {
  const _BuildChoicesRow({
    required this.t,
    required this.store,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  Widget build(BuildContext context) {
    final blocked =
        app.buildsLoading || app.building || (app.build == null && app.buildUnknown);
    // The build control, in every state the owner may build in. While one is
    // running (or the state is not known yet) it stays visible and says why it
    // is off, so the owner is never left without a way to build and never
    // presses a button that would queue a second build.
    // Off means the row is gone, not greyed: the primary action above already
    // says why («فيه بناء شغال» / «نجلب حالة البناء…»), and two copies of the
    // same sentence read as two problems.
    // With nothing built yet the primary action above already is «ابدأ
    // البناء»; this row exists for the rebuild a ready app needs.
    if (blocked || app.deliverable == null) return const SizedBox.shrink();
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DashPrimaryButton(
        t,
        key: const Key('dash_build_choices'),
        label: app.deliverable != null ? 'إعادة البناء' : 'ابدأ البناء',
        onTap: () => showBuildSheet(context, store: store, app: app),
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.t,
    required this.store,
    required this.app,
    required this.features,
  });

  final Dash t;
  final AppsStore store;
  final AppProject app;
  final List<FeatureModule> features;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _DashboardPages(t: t, store: store, app: app),
      const SizedBox(height: 24),
      _LastBuilds(t: t, store: store, app: app),
      const SizedBox(height: 24),
      _Label(t, 'معلومات'),
      const SizedBox(height: 12),
      _Info(t, label: 'النوع', value: app.template.title),
      _Info(t, label: 'الحالة', value: _stateWord(app)),
      _Info(t, label: 'تاريخ الإنشاء', value: _date(app.createdAt)),
      _Info(
        t,
        label: 'المكونات',
        value: '${dashDigits('${app.components.length}')} ميزة',
      ),
      const SizedBox(height: 24),
      _AppAdmin(t: t, store: store, app: app, features: features),
    ],
  );
}

/// The owner's own actions on this app, on the page they reach from their
/// list: rename it, change its components, or delete it. Before this, those
/// actions existed only on the page shown right after creating an app, so an
/// older app could not be managed from the list at all.
class _AppAdmin extends StatelessWidget {
  const _AppAdmin({
    required this.t,
    required this.store,
    required this.app,
    required this.features,
  });

  final Dash t;
  final AppsStore store;
  final AppProject app;
  final List<FeatureModule> features;

  Future<void> _rename(BuildContext context) async {
    final ctrl = TextEditingController(text: app.name);
    final name = await showDialog<String>(
      context: context,
      builder: (d) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('إعادة التسمية', style: t.a(17)),
          content: TextField(
            key: const Key('dash_rename.field'),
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
              key: const Key('dash_rename.save'),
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

  Future<void> _delete(BuildContext context) async {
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
              key: const Key('dash_delete.confirm'),
              onPressed: () => Navigator.of(d).pop(true),
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    await store.remove(app.id);
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/apps', (_) => false);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Label(t, 'إدارة التطبيق'),
      const SizedBox(height: 12),
      DashGhostButton(
        t,
        key: const Key('dash_edit_components'),
        label: 'تعديل المكوّنات',
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => EditComponentsPage(
              features: features,
              store: store,
              appId: app.id,
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      DashGhostButton(
        t,
        key: const Key('dash_rename'),
        label: 'إعادة التسمية',
        onTap: () => _rename(context),
      ),
      const SizedBox(height: 8),
      DashGhostButton(
        t,
        key: const Key('dash_delete'),
        label: 'حذف التطبيق',
        onTap: () => _delete(context),
      ),
    ],
  );
}

class _Info extends StatelessWidget {
  const _Info(this.t, {required this.label, required this.value});

  final Dash t;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Text(label, style: t.p(11, FontWeight.w400, t.muted)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: t.p(11.5, FontWeight.w400, t.ink),
          ),
        ),
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.t, this.text);

  final Dash t;
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: t.p(11, FontWeight.w400, t.muted).copyWith(letterSpacing: 1.1),
  );
}

/// The state as the platform reports it. «منشور» و«متوقف» are not states the
/// server has, so they can never appear here.
String _stateWord(AppProject app) {
  if (app.building) return 'قيد البناء';
  if (app.hasSuccessfulBuild) return 'جاهز';
  if (app.build == null && app.buildUnknown) return 'حالة البناء غير معروفة';
  final status = app.build?.status;
  if (status == BuildStatus.canceled) return 'أُلغي البناء';
  if (status == BuildStatus.failure || status == BuildStatus.timedOut) {
    return 'فشل البناء';
  }
  return 'مسودة';
}

String _date(int millis) {
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  return '${dashDigits('${d.day}')}/${dashDigits('${d.month}')}/${dashDigits('${d.year}')}';
}

/// What this app is made of. The count is the app's own features, not the
/// catalog's: the line next to it says how many the template allows.
class _Components extends StatelessWidget {
  const _Components({
    required this.t,
    required this.store,
    required this.features,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final List<FeatureModule> features;
  final AppProject app;

  static const _shown = 3;

  @override
  Widget build(BuildContext context) {
    final allowed = app.template.components.length;
    final shown = app.components.take(_shown).toList();
    final rest = app.components.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(t, 'المكونات'),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              '${dashDigits('${app.components.length}')} ميزة',
              style: t.p(12, FontWeight.w600, t.ink),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'من ${dashDigits('$allowed')} متاحة لهذا القالب',
                style: t.p(11, FontWeight.w400, t.muted),
              ),
            ),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => NewAppWizard(
                    features: features,
                    store: store,
                    initial: app.template,
                    initialComponents: app.components,
                  ),
                ),
              ),
              child: Text(
                'تعديل',
                style: t
                    .p(11.5, FontWeight.w600, t.ink)
                    .copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final id in shown) _ComponentRow(t, id: id),
        if (rest > 0)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: Text(
              'و${dashDigits('$rest')} أيضًا',
              style: t.p(11, FontWeight.w400, t.muted),
            ),
          ),
      ],
    );
  }
}

class _ComponentRow extends StatelessWidget {
  const _ComponentRow(this.t, {required this.id});

  final Dash t;
  final String id;

  @override
  Widget build(BuildContext context) => Container(
    height: 58,
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        AppIcon(
          id,
          size: 36,
          color: t.ink,
          fallbackIcon: componentInfo[id]?.icon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            componentInfo[id]?.adds.firstOrNull ?? id,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.p(13, FontWeight.w600, t.ink),
          ),
        ),
        Text(_groupOf(id), style: t.p(11, FontWeight.w400, t.muted)),
      ],
    ),
  );
}

String _groupOf(String id) {
  for (final (title, _, ids) in componentGroups) {
    if (ids.contains(id)) return title;
  }
  return 'أخرى';
}

/// What a successful build handed over. Before the first success there is
/// nothing to hand over, and the section says so in one line instead of
/// drawing three empty cards.
/// «معاينة في المتصفح» when the app has one, and why not when it does not.
class _BrowserPreview extends StatefulWidget {
  const _BrowserPreview({required this.t, required this.store, required this.app});

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  State<_BrowserPreview> createState() => _BrowserPreviewState();
}

class _BrowserPreviewState extends State<_BrowserPreview> {
  AppPreview? _preview;
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final answer = await widget.store.preview(widget.app.id);
    if (!mounted) return;
    setState(() {
      _preview = answer;
      _asked = true;
    });
  }

  /// The embed address this app's own preview lives at, built here rather
  /// than asked for: the same route the dashboard's iframe uses, with the
  /// app's id and the features it really has. Null when the app's template is
  /// not one the preview knows, so nothing is offered that cannot open.
  String? _ownPreviewUrl() {
    final templateId = widget.app.templateId;
    if (EmbedRoute.templateIdFor('tpl-$templateId') == null) return null;
    final path = EmbedRoute.urlForLook(
      templateId,
      features: widget.app.components,
      look: EmbedRoute.lookOf(widget.app.settings, name: widget.app.name),
      appId: widget.app.id,
    );
    // `Uri.base.origin` throws off the web (a file: base in tests and on a
    // device), and only the browser preview needs an absolute address: the
    // path alone is what the dashboard's own origin resolves.
    final base = Uri.base;
    final web = base.scheme == 'http' || base.scheme == 'https';
    return web ? '${base.origin}$path' : path;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (!_asked) {
      return Text('بنشوف لو فيه معاينة…',
          style: t.p(11, FontWeight.w400, t.muted));
    }
    final preview = _preview;
    final served = preview != null && preview.available ? preview.url : '';
    // The server answers «متاحة» only for the apps it knows how to serve. An
    // app composed from more than one family got «غير متاحة» and no way to see
    // itself: measured live on a blank app with a store catalog, a menu and
    // bookings picked, the dashboard offered nothing while the same embed URL
    // typed by hand opened with its tabs and its data. The embed route takes
    // any app id and any feature list (an open template accepts what the app
    // really has), so the platform builds that address itself instead of
    // telling the owner his app cannot be seen.
    // A served address names the app and its features but carries no look,
    // so the browser button opened the template's own design while the iframe
    // beside it showed the app's colors. The look is added here, and nothing
    // the server wrote is overwritten.
    final url = served.isNotEmpty
        ? EmbedRoute.withLook(
            served,
            EmbedRoute.lookOf(widget.app.settings, name: widget.app.name),
          )
        : _ownPreviewUrl();
    if (url == null || url.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('معاينة المتصفح غير متاحة لهذا التطبيق',
              style: t.p(12, FontWeight.w600, t.ink)),
          const SizedBox(height: 4),
          Text(
            'تُنشأ المعاينة مع كل بناء، وتغيب عندما يستخدم التطبيق شيئًا '
            'المتصفح مابيشغّلهاش. التطبيق نفسه شغال وملف التحميل زي ما هو.',
            style: t.p(11, FontWeight.w400, t.muted),
          ),
        ],
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DashGhostButton(
        t,
        key: const Key('preview.open'),
        label: 'معاينة في المتصفح',
        onTap: () => launchUrl(Uri.parse(url)),
      ),
    );
  }
}

class _Delivery extends StatelessWidget {
  const _Delivery({required this.t, required this.store, required this.app});

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final build = app.deliverable;
    final cards = build == null ? const <Widget>[] : _cards(context, build);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(t, 'تسليم التطبيق'),
        const SizedBox(height: 12),
        if (build == null)
          Text(
            'بيظهر بعد أول بيلد ناجح.',
            style: t.p(11, FontWeight.w400, t.muted),
          )
        else
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              // An odd number leaves the last card alone on its row with an
              // empty cell beside it, so that card takes the whole width
              // instead. Six cards fill both rows and need none of this.
              for (final (i, card) in cards.indexed)
                SizedBox(
                  width: deliveryCardWidth(
                    count: cards.length,
                    index: i,
                    narrow: narrow,
                  ),
                  height: 92,
                  child: card,
                ),
            ],
          ),
        // Looking at the app before installing it. The server says whether a
        // preview exists; when it does not, the page says so instead of
        // offering a button that answers 404.
        if (build != null) ...[
          const SizedBox(height: 16),
          _BrowserPreview(t: t, store: store, app: app),
        ],
        // The same address the button opens, so a copied link lands on the
        // dashboard itself and not on this page.
        const SizedBox(height: 10),
        _LinkRow(
          t: t,
          label: 'لينك إدارة التطبيق:',
          url: dashboardUrlFor(app),
          linkKey: const Key('dash_admin_link'),
        ),
      ],
    );
  }

  Future<void> _download(
    BuildContext context,
    Future<bool> Function() run,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      await run();
    } on AppsFailure catch (e) {
      messenger?.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  List<Widget> _cards(BuildContext context, AppBuild build) => [
    // «افتح» has to open the app. The management page the old button opened
    // is the dashboard card below, and it now says so.
    _Card(
      t,
      key: const Key('delivery.open_app'),
      icon: Icons.open_in_new,
      name: 'التطبيق',
      meta: 'افتح التطبيق زي ما العميل بيشوفه',
      action: 'افتح',
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => AppPreviewPage(app: app))),
    ),
    if (build.target == BuildTarget.android)
      _Card(
        t,
        key: const Key('delivery.apk'),
        icon: Icons.android,
        name: 'APK',
        meta: 'ملف التثبيت لأندرويد',
        action: 'تحميل',
        onTap: () => _download(
          context,
          () => store.downloadApk(app.id, buildId: build.buildId),
        ),
      ),
    // AAB is the file Google Play takes, and it comes out of the same build
    // as the APK: pressing this downloads the bundle of the finished build,
    // it does not ask the server for a second build. It used to, and that
    // press started a whole new run of the app.
    if (build.target == BuildTarget.android)
      _Card(
        t,
        key: const Key('delivery.aab'),
        icon: Icons.archive_outlined,
        name: 'AAB',
        meta: 'حزمة جوجل بلاي من نفس البناء',
        action: 'تحميل',
        onTap: () => _download(
          context,
          () => store.downloadAab(app.id, buildId: build.buildId),
        ),
      ),
    // The app's dashboard is part of what the owner gets, so it sits with the
    // files: a place to manage the app, not only to download it.
    _Card(
      t,
      key: const Key('delivery.dashboard'),
      icon: Icons.space_dashboard_outlined,
      name: 'لوحة التحكم',
      meta: 'تدير منها محتوى التطبيق وطلباته',
      action: 'افتح اللوحة',
      onTap: () async {
        Navigator.of(context).pushNamed(appDashboardRoute(app.id));
      },
    ),
    _Card(
      t,
      key: const Key('delivery.source'),
      icon: Icons.folder_zip_outlined,
      name: 'كود المصدر',
      meta: 'zip المشروع الكامل',
      action: 'تحميل',
      onTap: () => _download(
        context,
        () => store.downloadSource(app.id, buildId: build.buildId),
      ),
    ),
    if (build.target == BuildTarget.ios)
      _Card(
        t,
        key: const Key('delivery.ios'),
        icon: Icons.phone_iphone,
        name: 'iOS',
        meta: 'ملف غير موقّع — لا يُثبَّت على آيفون',
        action: 'تحميل',
        onTap: () => _download(
          context,
          () => store.downloadIos(app.id, buildId: build.buildId),
        ),
      ),
    _Card(
      t,
      key: const Key('delivery.signing'),
      icon: Icons.vpn_key_outlined,
      name: 'مفتاح التوقيع',
      meta: 'بصمة الشهادة وحالتها — المفتاح نفسه لا يُعرض',
      action: 'اعرض',
      onTap: () => _showSigning(context, store, app),
    ),
  ];
}

/// One copyable address, in the platform's own type instead of the old page's.
class _LinkRow extends StatelessWidget {
  const _LinkRow({
    required this.t,
    required this.label,
    required this.url,
    required this.linkKey,
  });

  final Dash t;
  final String label;
  final String url;
  final Key linkKey;

  @override
  Widget build(BuildContext context) => InkWell(
    key: linkKey,
    onTap: () async {
      await Clipboard.setData(ClipboardData(text: url));
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(const SnackBar(content: Text('اتنسخ اللينك')));
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.copy_rounded, size: 14, color: t.muted),
          const SizedBox(width: 6),
          Text(label, style: t.p(11.5, FontWeight.w400, t.muted)),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              url,
              textDirection: TextDirection.ltr,
              overflow: TextOverflow.ellipsis,
              style: t.p(11.5, FontWeight.w400, t.muted),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card(
    this.t, {
    super.key,
    required this.icon,
    required this.name,
    required this.meta,
    required this.action,
    required this.onTap,
  });

  final Dash t;
  final IconData icon;
  final String name;
  final String meta;
  final String action;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(border: Border.all(color: t.line)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 36, color: t.ink),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: t.p(12, FontWeight.w600, t.ink)),
              const SizedBox(height: 4),
              // The card has a fixed height, so the meta takes what is left
              // instead of pushing the column past it.
              Expanded(
                child: Text(
                  meta,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.p(11, FontWeight.w400, t.muted),
                ),
              ),
            ],
          ),
        ),
        // Flexible so a longer action label wraps instead of pushing the row
        // past the card: a new card must not cost a pixel anywhere.
        Flexible(
          child: InkWell(
            onTap: () => onTap(),
            child: Text(
              action,
              maxLines: 2,
              textAlign: TextAlign.end,
              style: t
                  .p(11.5, FontWeight.w600, t.ink)
                  .copyWith(decoration: TextDecoration.underline),
            ),
          ),
        ),
      ],
    ),
  );
}

const double _previewWidth = 293;
const double _phoneAspect =
    (PhoneFrame.screenHeight + 20) / (PhoneFrame.screenWidth + 20);

/// The app itself, in a 293-wide frame: the same live preview the old details
/// page carries, sized for this column instead of sitting beside it.
class _Preview extends StatelessWidget {
  const _Preview({required this.t, required this.app});

  final Dash t;
  final AppProject app;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Label(t, 'المعاينة'),
      // No gap of my own: the panel keeps 12 of padding above and below the
      // phone, which is exactly the gap the section wants.
      Center(
        child: SizedBox(
          // The panel sizes the phone from the height it is given and keeps 40
          // of that for its own vertical padding, so the box is the phone's
          // own height at 293 wide plus those 40. Without the height it
          // letterboxes the frame and the section grows a 150px hole.
          width: _previewWidth,
          height: _previewWidth * _phoneAspect + 40,
          child: EmbeddedPreviewPanel(
            // The panel owns the preview session. A stable key keeps that
            // session across rebuilds of this page: without it, a row that
            // appears above the panel shifts it in the list, Flutter builds a
            // new panel, and the frame (and its server session) starts again
            // under the owner's eyes.
            key: const ValueKey('preview.panel'),
            templateId: app.template.id,
            features: app.components,
            look: EmbedRoute.lookOf(app.settings, name: app.name),
            appId: app.id,
            // Not lazy: this page exists to show the app, so its preview starts
            // with the page instead of waiting for the owner to scroll to it.
            // A lazy start meant the frame (and its session) began whenever the
            // panel happened to come into view, which read as "the preview is
            // slow" on every app.
            lazy: false,
          ),
        ),
      ),
      Text('معاينة حيّة للتطبيق', style: t.p(11, FontWeight.w400, t.muted)),
    ],
  );
}

/// Whether this app can notify its customers, and the last thing it sent. The
/// state is the app's own components, not a flag the platform does not have.
class _Notifications extends StatefulWidget {
  const _Notifications({
    required this.t,
    required this.store,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  State<_Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<_Notifications> {
  SentNotification? _last;
  bool _read = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final page = await widget.store.sentNotifications(widget.app.id, size: 1);
      if (!mounted) return;
      setState(() {
        _last = page.items.firstOrNull;
        _read = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _read = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final on = widget.app.components.contains('notifications');
    // The switch being on is not the same as a push being able to arrive: an
    // app with no Firebase registration looks enabled and delivers nothing.
    final pushReady = pushRegistered(widget.app.settings);
    final blocked = on && !pushReady;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(t, 'الإشعارات'),
        const SizedBox(height: 12),
        Row(
          children: [
            Text(
              !on
                  ? 'الإشعارات مقفولة'
                  : blocked
                      ? 'الإشعارات غير متاحة'
                      : 'الإشعارات مفعّلة',
              key: const Key('notifications.state'),
              style: t.p(12, FontWeight.w600,
                  blocked ? t.accent : t.ink),
            ),
            const Spacer(),
            if (on && pushReady)
              SizedBox(
                height: 40,
                child: DashGhostButton(
                  t,
                  label: 'إرسال إشعار',
                  onTap: () async {
                    await showDialog<void>(
                      context: context,
                      builder: (_) => BroadcastDialog(
                        store: widget.store,
                        appId: widget.app.id,
                      ),
                    );
                    await _load();
                  },
                ),
              ),
          ],
        ),
        // A closed block says that and nothing else: a "no notification yet"
        // line under «مقفولة» would be answering a question nobody asked.
        if (!on) ...[
          const SizedBox(height: 6),
          Text(
            'الإشعارات جزء من مكوّنات التطبيق. ضيفها من «تعديل المكوّنات» '
            'وهتقدر تبعت إشعارات لعملائك.',
            key: const Key('notifications.closed.reason'),
            style: t.p(11, FontWeight.w500, t.muted),
          ),
        ],
        // On, but nothing can be delivered: say it in one line, and say why,
        // so the owner does not wait for a push that will never arrive.
        if (blocked) ...[
          const SizedBox(height: 6),
          Text(
            'التطبيق غير مسجّل على Firebase، فلا يُرسل إشعار لعملائه. '
            'التسجيل بيتم وقت البناء، ولو المشروع رفض التسجيل التطبيق بيفضل '
            'من غير إشعارات لحد ما التسجيل ينجح.',
            key: const Key('notifications.blocked.reason'),
            style: t.p(11, FontWeight.w500, t.muted),
          ),
        ],
        if (on && pushReady) ...[
          const SizedBox(height: 12),
          Container(height: 1, color: t.line),
          const SizedBox(height: 12),
          Text(
            _last?.title ??
                (_read ? 'لم يُرسل إشعار بعد.' : 'بنقرأ آخر إشعار…'),
            style: t.p(12, FontWeight.w600, t.ink),
          ),
          if (_last?.createdAt != null) ...[
            const SizedBox(height: 4),
            Text(
              _when(_last!.createdAt!),
              style: t.p(11, FontWeight.w400, t.muted),
            ),
          ],
        ],
      ],
    );
  }
}

/// Whether this app has a Firebase registration, so a push can reach it. The
/// server stores the registration in the app's settings, at the root or under
/// `settings`; either shape counts.
bool pushRegistered(Map<String, dynamic> settings) {
  dynamic pick(String key) {
    final direct = settings[key];
    if (direct != null) return direct;
    final nested = settings['settings'];
    return nested is Map ? nested[key] : null;
  }

  bool filled(dynamic value) => value is String && value.trim().isNotEmpty;
  return filled(pick('firebaseProject')) || filled(pick('googleServicesJson'));
}

String _when(DateTime at) {
  final local = at.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final half = local.hour < 12 ? 'ص' : 'م';
  return '${dashDigits('${local.day}')}/${dashDigits('${local.month}')} · '
      '${dashDigits('$hour')}:${dashDigits(minute)} $half';
}

/// The signing key's fingerprint, never the key. The server sends the alias
/// and the certificate hash only, so that is all this can show.
Future<void> _showSigning(
  BuildContext context,
  AppsStore store,
  AppProject app,
) async {
  final info = await store.signingInfo(app.id);
  if (!context.mounted) return;
  final t = Dash.of(context);
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: t.bg,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: Container(
        width: 360,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('مفتاح التوقيع', style: t.a(17)),
            const SizedBox(height: 14),
            if (!info.configured)
              Text(
                'لا يوجد مفتاح توقيع لهذا التطبيق بعد.',
                style: t.p(12, FontWeight.w400, t.muted),
              )
            else ...[
              _Info(t, label: 'الاسم المستعار', value: info.keyAlias ?? '—'),
              const SizedBox(height: 10),
              Text('بصمة الشهادة', style: t.p(11, FontWeight.w400, t.muted)),
              const SizedBox(height: 4),
              Text(
                info.certificateSha256 ?? '—',
                style: t.p(11, FontWeight.w400, t.ink),
              ),
            ],
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: DashGhostButton(
                t,
                label: 'قفل',
                onTap: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// How wide one delivery card is. Two 342 cards plus the 16 gap fill the 700
/// column, so an odd count leaves the last card alone on its row with an empty
/// cell beside it; that card takes the whole width instead. Six cards fill both
/// rows and need none of this.
double? deliveryCardWidth({
  required int count,
  required int index,
  required bool narrow,
}) {
  if (narrow) return null;
  final last = index == count - 1;
  return count.isOdd && last ? 700 : 342;
}

/// The app's builds, newest first. The server sends no build time, so the rows
/// are numbered from the newest instead of showing a date that would be made
/// up.
class _LastBuilds extends StatefulWidget {
  const _LastBuilds({required this.t, required this.store, required this.app});

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  State<_LastBuilds> createState() => _LastBuildsState();
}

class _LastBuildsState extends State<_LastBuilds> {
  List<AppBuild> _builds = const [];
  bool _read = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// A build that starts or finishes while this page is open changes the app's
  /// own build record. The panel used to read once and then keep saying «لسه
  /// مفيش بيلد» next to a finished build on the same screen, so it follows the
  /// app from now on.
  @override
  void didUpdateWidget(_LastBuilds oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.app.build?.buildId != widget.app.build?.buildId) {
      _load();
    }
  }

  /// What the panel lists: the history the server returned, plus the app's own
  /// build when that history does not carry it. The apps list reads the app's
  /// build record; the two must never disagree about the same app on the same
  /// screen, which is exactly what a customer saw after their first build.
  List<AppBuild> get _rows {
    final own = widget.app.build;
    final rows = <AppBuild>[..._builds];
    if (own != null && !rows.any((b) => b.buildId == own.buildId)) {
      rows.insert(0, own);
    }
    return rows;
  }

  Future<void> _load() async {
    try {
      final list = await widget.store.buildHistory(widget.app.id);
      if (!mounted) return;
      setState(() {
        _builds = list;
        _read = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _read = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 38,
          alignment: AlignmentDirectional.centerStart,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.line)),
          ),
          child: Text(
            'آخر البيلدات',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.p(12, FontWeight.w600, t.ink),
          ),
        ),
        if (_rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              _read ? 'لا يوجد بناء بعد. أول بناء سيظهر هنا.' : 'بنقرأ البيلدات…',
              style: t.p(11.5, FontWeight.w400, t.muted),
            ),
          )
        else
          for (final (i, b) in _rows.take(3).indexed)
            Container(
              height: 46,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.line)),
              ),
              child: Row(
                children: [
                  // A label that clips mid-word reads as fake data: the side
                  // column showed «١ بلد» for «بيلد ١». It shrinks with an
                  // ellipsis instead.
                  Flexible(
                    child: Text(
                      'بيلد ${dashDigits('${i + 1}')}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.p(12, FontWeight.w600, t.ink),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _buildWord(b.status),
                    style: t.p(
                      11,
                      FontWeight.w400,
                      b.status == BuildStatus.success ? t.ink : t.muted,
                    ),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

/// A build's own state in one word. A timeout is a failure, not a third thing.
String _buildWord(BuildStatus status) => switch (status) {
  BuildStatus.success => 'نجح',
  BuildStatus.failure => 'فشل',
  BuildStatus.timedOut => 'فشل',
  BuildStatus.canceled => 'أُلغي',
  BuildStatus.queued => 'جاري',
  BuildStatus.dispatched => 'جاري',
  BuildStatus.inProgress => 'جاري',
};

/// The pages of the app's own dashboard: the eye hides or shows one, the handle
/// moves it. Both write straight to the app's settings, so nothing here is a
/// control that only looks like one.
class _DashboardPages extends StatefulWidget {
  const _DashboardPages({
    required this.t,
    required this.store,
    required this.app,
  });

  final Dash t;
  final AppsStore store;
  final AppProject app;

  @override
  State<_DashboardPages> createState() => _DashboardPagesState();
}

class _DashboardPagesState extends State<_DashboardPages> {
  List<DashboardPage> _pages = const [];
  List<String> _order = const [];
  Set<String> _hidden = {};
  bool _read = false;
  bool _busy = false;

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
    final saved = widget.app.settings['dashboard'];
    final custom = saved is Map ? saved : const {};
    final savedOrder =
        (custom['order'] as List?)?.whereType<String>() ?? const <String>[];
    final savedHidden =
        (custom['hidden'] as List?)?.whereType<String>() ?? const <String>[];
    final ids = pages.map((p) => p.id).toSet();
    setState(() {
      _pages = pages;
      _order = [
        ...savedOrder.where(ids.contains),
        ...pages.map((p) => p.id).where((id) => !savedOrder.contains(id)),
      ];
      _hidden = savedHidden.where(ids.contains).toSet();
      _read = true;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final saved = widget.app.settings['dashboard'];
      final custom = saved is Map ? saved : const {};
      final labels = custom['labels'];
      await widget.store.setDashboard(
        widget.app.id,
        order: _order,
        hidden: _hidden.toList(),
        labels: labels is Map
            ? {for (final e in labels.entries) '${e.key}': '${e.value}'}
            : const {},
      );
    } catch (_) {
      // The server kept the old settings; the row shows what it shows and the
      // person can tap again.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toggle(String id) {
    setState(() {
      if (!_hidden.remove(id)) _hidden.add(id);
    });
    _save();
  }

  /// `onReorderItem` hands the new index already adjusted for the removed row.
  void _reorderItem(int oldIndex, int newIndex) {
    setState(() {
      final id = _order.removeAt(oldIndex);
      _order.insert(newIndex, id);
    });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final byId = {for (final p in _pages) p.id: p};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Label(t, 'صفحات لوحة التحكم'),
        const SizedBox(height: 12),
        if (_read && _pages.isEmpty)
          Text(
            'لا توجد صفحات في داشبورد هذا التطبيق.',
            style: t.p(11, FontWeight.w400, t.muted),
          )
        else
          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: _order.length,
            onReorderItem: _reorderItem,
            itemBuilder: (context, i) {
              final id = _order[i];
              final page = byId[id];
              final hidden = _hidden.contains(id);
              return Container(
                key: ValueKey<String>(id),
                height: 46,
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: t.line)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        page?.label ?? id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.p(
                          12,
                          FontWeight.w400,
                          hidden ? t.muted : t.ink,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _busy ? null : () => _toggle(id),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          hidden
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 17,
                          color: t.muted,
                        ),
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.drag_indicator,
                          size: 17,
                          color: t.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}


/// What the app's page shows when the id is not in the list: nothing yet,
/// gone, or unreadable.
///
/// A cold link (`#/apps/<id>` — the dashboard's «فتح» and every notification
/// point at it) opens this page before the app list has arrived. The page used
/// to say «التطبيق غير موجود — يمكن اتحذف» in that window, so a correct app read
/// as a deleted one for the seconds the list took. It now waits, and only says
/// the app is not there when the list is here and the app is not in it. A load
/// that failed says that instead, and offers the retry the apps page has.
class _MissingApp extends StatelessWidget {
  const _MissingApp({required this.t, required this.store});

  final Dash t;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    // Signed out, there is no list to wait for: a link opened without a
    // session would spin for good, because the store is never asked. Send the
    // person to sign in and bring them back to this app afterwards.
    if (store.userId == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('سجّل الدخول الأول', style: t.a(17)),
          const SizedBox(height: 8),
          Text(
            'هذه الصفحة تفتح على حسابك، ويبقى التطبيق هنا بعد الدخول.',
            style: t.p(12, FontWeight.w400, t.muted),
          ),
          const SizedBox(height: 12),
          TextButton(
            key: const Key('app_details.signin'),
            onPressed: () => Navigator.of(context)
                .pushNamedAndRemoveUntil(AuthFeature.loginRoute, (_) => false),
            child: const Text('تسجيل الدخول'),
          ),
        ],
      );
    }
    final error = store.loadError;
    // A failed read leaves `loaded` false forever, so asking only about
    // `loaded` would show the spinner for good instead of saying what
    // happened: the wait is only while nothing is known yet.
    if (store.loading || (!store.loaded && error == null)) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          error == null ? 'التطبيق غير موجود' : 'تعذّر جلب تطبيقاتك',
          style: t.a(17),
        ),
        const SizedBox(height: 8),
        Text(
          error ?? 'يمكن اتحذف، أو الرابط قديم.',
          style: t.p(12, FontWeight.w400, t.muted),
        ),
        if (error != null) ...[
          const SizedBox(height: 12),
          TextButton(
            key: const Key('app_details.retry'),
            onPressed: () => store.reload(),
            child: const Text('جرّب مجددًا'),
          ),
        ],
      ],
    );
  }
}
