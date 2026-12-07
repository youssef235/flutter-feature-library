import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_pages.dart';
import '../../apps_store.dart';
import '../../component_info.dart';
import '../../templates.g.dart';
import '../../pages/account_page.dart';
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
    MaterialPageRoute<void>(builder: (_) => AccountPage(store: widget.store)),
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
            appsCount: widget.store.apps.length,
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
                const SizedBox(height: 26),
                _StepBar(t),
                const SizedBox(height: 22),
                _TabsBar(
                  t,
                  tab: _tab,
                  onTab: (i) => setState(() {
                    _tab = i;
                    if (i == 0) _copyFrom = null;
                  }),
                ),
                const SizedBox(height: 24),
                if (_tab == 0)
                  _Grid(t, picked: _picked, onPick: (tpl) => _pick(tpl))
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
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('اختار القالب', style: t.a(26)),
            const SizedBox(height: 6),
            Text(
              'القالب بيحدد الشاشات الأساسية ونوع الطلب. الفيتشرز بتتظبط بعد كده، ومش مربوطة بيه.',
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ],
        ),
      ),
      const SizedBox(width: 24),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          children: [
            DashGhostButton(t, label: 'رجوع', onTap: onBack),
            const SizedBox(width: 12),
            DashPrimaryButton(
              t,
              label: 'التالي — الفيتشرز',
              onTap: onNext,
              enabled: picked != null,
            ),
          ],
        ),
      ),
    ],
  );
}

/// The five steps the wizard takes, the template one lit.
class _StepBar extends StatelessWidget {
  const _StepBar(this.t);

  final Dash t;

  static const _steps = ['القالب', 'الفيتشرز', 'الهوية', 'الاسم', 'المراجعة'];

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
        _Step(t, number: i + 1, label: _steps[i], done: i == 0),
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
  });

  final Dash t;
  final int number;
  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 21,
        height: 21,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: done ? t.ink : Colors.transparent,
          border: Border.all(color: done ? t.ink : t.line),
        ),
        child: Text(
          dashDigits('$number'),
          style: t
              .p(11, FontWeight.w600, done ? t.bg : t.muted)
              .copyWith(height: 1),
        ),
      ),
      const SizedBox(width: 8),
      Text(
        label,
        style: t.p(
          11,
          done ? FontWeight.w600 : FontWeight.w400,
          done ? t.ink : t.muted,
        ),
      ),
    ],
  );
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

class _Grid extends StatelessWidget {
  const _Grid(this.t, {required this.picked, required this.onPick});

  final Dash t;
  final AppTemplate? picked;
  final ValueChanged<AppTemplate> onPick;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // Two columns: four templates fill the grid as a 2x2 square, and a
      // half-empty second row never reads as a missing card.
      const gap = 14.0;
      final w = (box.maxWidth - gap) / 2;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final tpl in builtInTemplates)
            SizedBox(
              width: w,
              child: _Card(
                t,
                template: tpl,
                selected: picked?.id == tpl.id,
                onTap: () => onPick(tpl),
              ),
            ),
        ],
      );
    },
  );
}

class _Card extends StatelessWidget {
  const _Card(
    this.t, {
    required this.template,
    required this.selected,
    required this.onTap,
  });

  final Dash t;
  final AppTemplate template;
  final bool selected;
  final VoidCallback onTap;

  /// A short Arabic name for the template's features, from the catalog the
  /// wizard already uses. An id the catalog does not know is skipped.
  String get _features {
    final names = [
      for (final c in template.components)
        if (componentInfo[c]?.adds.firstOrNull != null)
          componentInfo[c]!.adds.first,
    ];
    return names.take(4).join(' · ');
  }

  @override
  Widget build(BuildContext context) => Material(
    color: t.panel,
    child: InkWell(
      onTap: onTap,
      // 1px transparent, then the real border: a selected card grows a second
      // hairline without moving its content.
      child: Container(
        padding: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? t.ink : Colors.transparent),
        ),
        child: Stack(
          children: [
            Container(
              height: 214,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 14),
              decoration: BoxDecoration(
                border: Border.all(color: selected ? t.ink : t.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    color: t.field,
                    child: BannaIcon(template.iconKey, size: 48, color: t.ink),
                  ),
                  const SizedBox(height: 12),
                  Text(template.title, style: t.a(16)),
                  const SizedBox(height: 7),
                  Text(
                    template.blurb,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: t
                        .p(12, FontWeight.w400, t.muted)
                        .copyWith(height: 1.45),
                  ),
                  const Spacer(),
                  Container(height: 1, color: t.line),
                  const SizedBox(height: 8),
                  Text(
                    _features,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t
                        .p(10.5, FontWeight.w400, t.muted)
                        .copyWith(height: 1.2),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${dashDigits('${template.screens}')} شاشة · '
                    '${dashDigits('${template.components.length}')} فيتشر',
                    style: t
                        .p(10, FontWeight.w400, t.muted)
                        .copyWith(height: 1.2),
                  ),
                ],
              ),
            ),
            if (selected)
              Positioned(
                top: 18,
                left: 18,
                child: Container(
                  width: 18,
                  height: 18,
                  alignment: Alignment.center,
                  color: t.ink,
                  child: Icon(Icons.check, size: 12, color: t.bg),
                ),
              ),
          ],
        ),
      ),
    ),
  );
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
                        style: t.p(10.5, FontWeight.w400, t.muted),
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
              style: t.p(10.5, FontWeight.w400, t.muted),
            ),
            if (p != null) ...[
              TextSpan(text: p.title, style: t.p(10.5, FontWeight.w600)),
              TextSpan(
                text:
                    ' · ${dashDigits('${p.screens}')} شاشة · '
                    '${dashDigits('${p.components.length}')} فيتشر',
                style: t.p(10.5, FontWeight.w400, t.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
