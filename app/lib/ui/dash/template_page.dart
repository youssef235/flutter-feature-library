import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../templates.g.dart';
import '../../pages/account_page.dart';
import '../../pages/templates_page.dart';
import '../../pages/wizard/new_app_wizard.dart';
import 'shell.dart';

/// اختيار القالب, the dashboard's second screen: the step bar, the tabs, the
/// template cards and the pick that carries into the wizard. Every number on a
/// card comes from `docs/presets/*.json` through `templates.g.dart`.
class DashTemplatePage extends StatefulWidget {
  const DashTemplatePage({
    super.key,
    required this.features,
    required this.store,
  });

  final List<FeatureModule> features;
  final AppsStore store;

  @override
  State<DashTemplatePage> createState() => _DashTemplatePageState();
}

class _DashTemplatePageState extends State<DashTemplatePage> {
  int _tab = 0;
  AppTemplate? _picked;

  /// When the pick came from «نسخ من تطبيق», the app it came from: the wizard
  /// starts with that app's features selected.
  AppProject? _copyFrom;

  void _pick(AppTemplate t, {AppProject? from}) => setState(() {
    _picked = t;
    _copyFrom = from;
  });

  void _next() {
    final t = _picked;
    if (t == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewAppWizard(
          features: widget.features,
          store: widget.store,
          initial: t,
          initialComponents: _copyFrom?.components,
        ),
      ),
    );
  }

  void _account() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          AccountPage(store: widget.store, features: widget.features),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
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
            crumbs: const ['تطبيقاتي', 'تطبيق جديد', 'القالب'],
            active: 'apps',
            store: widget.store,
            onNewApp: () => setState(() => _tab = 0),
            onHome: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/home', (_) => false),
            onApps: () => Navigator.of(context).popUntil((r) => r.isFirst),
            onAccount: _account,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(
                  t,
                  picked: _picked,
                  onBack: () => Navigator.of(context).maybePop(),
                  onNext: _next,
                ),
                const SizedBox(height: 14),
                // Five steps do not fit a phone row: scroll them sideways
                // instead of squeezing them.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DashStepBar(t, current: 0),
                ),
                const SizedBox(height: 12),
                _TabsBar(
                  t,
                  tab: _tab,
                  onTab: (i) => setState(() {
                    _tab = i;
                    if (i == 0) _copyFrom = null;
                  }),
                ),
                const SizedBox(height: 12),
                if (_tab == 0)
                  // The same wheel the wizard step draws: one card in the
                  // middle, the neighbours turned away, the swipe picks. The
                  // dashboard owns the header, so the wheel comes bare.
                  TemplateStep(
                    selected: _picked,
                    onPick: (tpl) => _pick(tpl),
                    onContinue: _next,
                    showHeader: false,
                    // The chosen card carries its own way on: press «اختيار
                    // القالب» and the features step opens.
                    chosenLabel: 'اختيار القالب',
                  )
                else
                  _CopyList(
                    t,
                    apps: widget.store.apps,
                    picked: _copyFrom,
                    onPick: (a) {
                      final tpl = builtInTemplates
                          .where((x) => x.id == a.templateId)
                          .firstOrNull;
                      if (tpl != null) _pick(tpl, from: a);
                    },
                  ),
                const SizedBox(height: 18),
                _Note(t, picked: _picked),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Head extends StatelessWidget {
  const _Head(
    this.t, {
    required this.picked,
    required this.onBack,
    required this.onNext,
  });

  final Dash t;
  final AppTemplate? picked;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ما التطبيق الذي تريد بناءه؟', style: t.a(26)),
        const SizedBox(height: 6),
        Text(
          'اختر القالب الذي يناسب فكرتك، وتقدر تخصصه بعدين.',
          style: t.p(12, FontWeight.w400, t.muted),
        ),
      ],
    );
    final p = picked;
    final canGo = p != null && p.available;
    final soon = p != null && !p.available;
    final actions = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: DashGhostButton(t, label: 'رجوع', onTap: onBack),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                DashPrimaryButton(
                  t,
                  label: 'التالي — الفيتشرز',
                  onTap: onNext,
                  // A type that is not built yet cannot be carried forward.
                  enabled: canGo,
                ),
                if (soon) ...[
                  const SizedBox(height: 6),
                  Text(
                    'هذا النوع قريبًا',
                    style: t.p(11, FontWeight.w600, t.muted),
                  ),
                ],
              ],
            ),
          ],
        ),
      ],
    );
    // A phone row of title + two buttons overflows; the buttons take their own
    // line under the title instead.
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [title, const SizedBox(height: 14), actions],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: title),
        const SizedBox(width: 24),
        Padding(padding: const EdgeInsets.only(top: 4), child: actions),
      ],
    );
  }
}

class _TabsBar extends StatelessWidget {
  const _TabsBar(this.t, {required this.tab, required this.onTab});

  final Dash t;
  final int tab;
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        _tab('جديد', 0),
        const SizedBox(width: 26),
        _tab('نسخ من تطبيق', 1),
      ],
    ),
  );

  Widget _tab(String label, int i) {
    final active = tab == i;
    return InkWell(
      onTap: () => onTab(i),
      child: Container(
        padding: const EdgeInsets.only(bottom: 11),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? t.ink : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: t.p(
            12,
            active ? FontWeight.w600 : FontWeight.w400,
            active ? t.ink : t.muted,
          ),
        ),
      ),
    );
  }
}

/// «نسخ من تطبيق»: the owner's own apps, so a new app can start from one.
class _CopyList extends StatelessWidget {
  const _CopyList(
    this.t, {
    required this.apps,
    required this.picked,
    required this.onPick,
  });

  final Dash t;
  final List<AppProject> apps;
  final AppProject? picked;
  final ValueChanged<AppProject> onPick;

  @override
  Widget build(BuildContext context) {
    if (apps.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text('مفيش تطبيق تنسخ منه', style: t.a(17)),
            const SizedBox(height: 8),
            Text(
              'لما يبقى عندك تطبيق، هتقدر تبدأ واحد جديد بنفس قالبه وفيتشرزه.',
              textAlign: TextAlign.center,
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        for (final a in apps)
          Container(
            height: 58,
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(a.name, style: t.p(13, FontWeight.w600)),
                      Text(
                        '${dashDigits('${a.components.length}')} فيتشر',
                        style: t.p(11, FontWeight.w400, t.muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  picked?.id == a.id ? 'مختار' : 'نسخ',
                  style: t
                      .p(11.5, FontWeight.w600)
                      .copyWith(
                        decoration: TextDecoration.underline,
                        decorationColor: t.ink,
                      ),
                ),
                const SizedBox(width: 2),
              ],
            ),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.t, {required this.picked});

  final Dash t;
  final AppTemplate? picked;

  @override
  Widget build(BuildContext context) {
    final p = picked;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: p == null ? 'مفيش قالب مختار' : 'القالب المختار: ',
              style: t.p(11, FontWeight.w400, t.muted),
            ),
            if (p != null) ...[
              TextSpan(text: p.title, style: t.p(11, FontWeight.w600)),
              TextSpan(
                text:
                    ' · ${dashDigits('${p.screens}')} شاشة · '
                    '${dashDigits('${p.components.length}')} فيتشر',
                style: t.p(11, FontWeight.w400, t.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
