import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../templates.g.dart';
import '../../pages/account_page.dart';
import 'features_page.dart';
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
        builder: (_) => DashFeaturesPage(
          features: widget.features,
          store: widget.store,
          template: t,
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
                const SizedBox(height: 26),
                // Five steps do not fit a phone row: scroll them sideways
                // instead of squeezing them.
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DashStepBar(t, current: 0),
                ),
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
                  TemplatePickerRow(
                    picked: _picked,
                    onPick: (tpl) => _pick(tpl),
                    onNext: _next,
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
        Text('اختار القالب', style: t.a(26)),
        const SizedBox(height: 6),
        Text(
          'القالب بيحدد الشاشات الأساسية ونوع الطلب. الفيتشرز بتتظبط بعد كده، ومش مربوطة بيه.',
          style: t.p(12, FontWeight.w400, t.muted),
        ),
      ],
    );
    final actions = Row(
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

class TemplatePickerRow extends StatelessWidget {
  const TemplatePickerRow({
    super.key,
    required this.picked,
    required this.onPick,
    required this.onNext,
  });

  final AppTemplate? picked;
  final ValueChanged<AppTemplate> onPick;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    // The cards are the templates the preset data gives a picker entry, in
    // the order that data sets (right to left in an RTL row).
    final templates = builtInTemplates.where((x) => x.inPicker).toList()
      ..sort((x, y) => (x.pickerOrder ?? 0).compareTo(y.pickerOrder ?? 0));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: LayoutBuilder(
          builder: (context, box) {
            const gap = 24.0;
            const tileWidth = 150.0;
            final wide = box.maxWidth >= 720;
            // The three cards share what the row has left beside the tile, so
            // the whole row stays inside one max width at any size.
            final w = wide ? (box.maxWidth - gap * 3 - tileWidth) / 3 : 300.0;
            final row = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < templates.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  SizedBox(
                    width: w,
                    child: TemplateCard(
                      template: templates[i],
                      width: w,
                      selected: picked?.id == templates[i].id,
                      onTap: () => onPick(templates[i]),
                      onNext: onNext,
                    ),
                  ),
                ],
                const SizedBox(width: gap),
                // The owner's own app: the blank template, which used to be a
                // fourth card. It is a tile of its own, with content, never an
                // empty white box.
                SizedBox(
                  width: tileWidth,
                  child: TemplateAddTile(
                    selected: picked?.id == AppTemplate.blank.id,
                    onTap: () => onPick(AppTemplate.blank),
                  ),
                ),
              ],
            );
            // Under 720 the cards stop being readable side by side, so the row
            // scrolls instead of squeezing or clipping.
            if (wide) return row;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: 3 * w + gap * 3 + tileWidth, child: row),
            );
          },
        ),
      ),
    );
  }
}

/// The owner's own app, beside the three cards: it picks the blank template,
/// which opens every component. A tile with its own words, so the row never
/// ends in an empty white box.
class TemplateAddTile extends StatefulWidget {
  const TemplateAddTile({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  State<TemplateAddTile> createState() => _TemplateAddTileState();
}

class _TemplateAddTileState extends State<TemplateAddTile> {
  static const Color lime = Color(0xFFD7F75B);
  static const Color navy = Color(0xFF0E1220);

  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return Semantics(
      label: 'قالب تطبيق فارغ',
      button: true,
      selected: selected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          key: const Key('template.picker.blank'),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            height: 300,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected || _hovered ? lime : const Color(0xFFE3E6EF),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: navy.withValues(alpha: .08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: lime,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, size: 22, color: navy),
                ),
                const SizedBox(height: 14),
                const Text(
                  'ابنِ بنفسك',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Alexandria',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'تطبيق فاضي، تختار مكوّناته بنفسك',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'IBMPlexSansArabic',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Color(0xFF5B6070),
                    height: 1.45,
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

/// One template card: picture, the white wave, the name, three lines and the
/// button. The composition is the spec's, in that order.
class TemplateCard extends StatefulWidget {
  const TemplateCard({
    super.key,
    required this.template,
    required this.width,
    required this.selected,
    required this.onTap,
    required this.onNext,
  });

  final AppTemplate template;
  final double width;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onNext;

  @override
  State<TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<TemplateCard> {
  /// The platform's lime, the same one the sign-in page uses.
  static const Color lime = Color(0xFFD7F75B);
  static const Color navy = Color(0xFF0E1220);

  bool _hovered = false;

  String get _id => widget.template.id;
  String get _name => widget.template.pickerName ?? widget.template.title;
  List<String> get _lines => widget.template.pickerLines;

  void _onButton() {
    if (widget.selected) {
      widget.onNext();
    } else {
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final lift = _hovered && !selected;
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      transform: Matrix4.translationValues(0, lift ? -2 : 0, 0),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: selected || _hovered ? lime : Colors.transparent,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: .10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          if (selected)
            BoxShadow(
              color: lime.withValues(alpha: .45),
              blurRadius: 26,
              spreadRadius: 1,
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _picture(),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  _name,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    fontFamily: 'Alexandria',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: navy,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                for (final line in _lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      height: 40,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 18,
                            height: 18,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: const BoxDecoration(
                              color: lime,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 12,
                              color: navy,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              line,
                              textAlign: TextAlign.right,
                              maxLines: 2,
                              style: const TextStyle(
                                fontFamily: 'IBMPlexSansArabic',
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: navy,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 4),
                SizedBox(
                  height: 44,
                  child: Material(
                    color: lime,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _onButton,
                      child: const Center(
                        child: Text(
                          'اختار القالب',
                          style: TextStyle(
                            fontFamily: 'IBMPlexSansArabic',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: navy,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: 'قالب $_name',
      button: true,
      selected: selected,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(onTap: widget.onTap, child: card),
      ),
    );
  }

  /// The picture on its own flat colour, with the white wave over its bottom
  /// edge. The wave is a vector path, so it stays crisp at any width.
  Widget _picture() {
    final amplitude = (14 * widget.width / 380).clamp(6.0, 20.0);
    final backdrop = widget.template.pickerBackdrop;
    final background = backdrop == null
        ? const Color(0xFFE8EBFA)
        : Color(backdrop);
    return AspectRatio(
      aspectRatio: 16 / 10,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: background),
          Image.asset(
            'assets/templates/$_id.webp',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stack) => Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/templates/placeholder.webp',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) =>
                      const ColoredBox(color: Color(0xFFE8EBFA)),
                ),
                Center(
                  child: Text(
                    _name,
                    style: const TextStyle(
                      fontFamily: 'Alexandria',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28 + amplitude * 2,
            child: CustomPaint(
              painter: TemplateWavePainter(
                color: Colors.white,
                amplitude: amplitude,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The white shape between the picture and the card body: a shallow wave with
/// two crests, filling everything under it so the body continues seamlessly.
class TemplateWavePainter extends CustomPainter {
  const TemplateWavePainter({required this.color, required this.amplitude});

  final Color color;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = amplitude;
    final path = Path()
      ..moveTo(0, a)
      ..quadraticBezierTo(w * .125, -a * .4, w * .25, a * .55)
      ..quadraticBezierTo(w * .375, a * 1.9, w * .5, a)
      ..quadraticBezierTo(w * .625, -a * .4, w * .75, a * .55)
      ..quadraticBezierTo(w * .875, a * 1.9, w, a)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(TemplateWavePainter old) =>
      old.color != color || old.amplitude != amplitude;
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
