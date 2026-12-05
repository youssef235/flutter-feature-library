import 'package:app_core/app_core.dart';

import 'ui/pui.dart';
import 'ui/platform_features.dart';

import 'package:feature_admin/feature_admin.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'apps_api.dart';
import 'app_deep_link.dart';
import 'apps_store.dart';
import 'sent_notifications_dialog.dart';
import 'dashboard_customizer.dart';
import 'payments_setup.dart';
import 'local_runner.dart';
import 'component_info.dart';
import 'components_screen.dart';
import 'component_requires.dart';
import 'composition_closure.dart';

import 'dart:async';

import 'broadcast_dialog.dart';
import 'preview_session.dart';
import 'shell/embed_route.dart';
import 'shell/inline_preview.dart';
import 'presets/presets.dart';
import 'shell/preview_shell.dart';

MidnightTint get _tint => MidnightTint.platform;

IconData templateIcon(String id) => Presets.templateIconFor(id);

String arabicDigits(Object n) {
  const d = '٠١٢٣٤٥٦٧٨٩';
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

String timeLabel(int ms) {
  final diff = DateTime.now().difference(
    DateTime.fromMillisecondsSinceEpoch(ms),
  );
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${arabicDigits(diff.inMinutes)} دقيقة';
  if (diff.inHours < 24) return 'منذ ${arabicDigits(diff.inHours)} ساعة';
  return 'منذ ${arabicDigits(diff.inDays)} يوم';
}

/// Shared frame of the inner pages: brand, back link, title, body.
class _PageFrame extends StatelessWidget {
  const _PageFrame({
    required this.title,
    this.subtitle,
    required this.children,
    this.bottom,
  });

  /// A bar pinned under the scrolling content (the wizard's next button).
  final Widget? bottom;

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PuiScaffold(
        tint: _tint,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: puiGutter(context, bottom: 40),
                children: [
                  Row(
                    children: [
                      const PuiBrand(),
                      const Spacer(),
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          final nav = Navigator.of(context);
                          // An app link can be the only page: go to the apps.
                          if (nav.canPop()) {
                            nav.pop();
                          } else {
                            nav.pushReplacementNamed('/apps');
                          }
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '→ رجوع',
                            style: TextStyle(color: Pui.muted, fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    style: TextStyle(
                      color: Pui.ink,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(color: Pui.muted, fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 20),
                  ...children,
                ],
              ),
            ),
            ?bottom,
          ],
        ),
      ),
    );
  }
}

void _toast(BuildContext context, String msg) {
  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
    SnackBar(
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Text(msg),
      ),
    ),
  );
}

/// Children laid out in 1 column on a phone, 2 on a tablet and 3 on a wide
/// desktop page. Each child gets the same width.
class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({required this.children, this.compact = false});
  final List<Widget> children;

  /// Small cards (the component picker): up to 4 per row.
  final bool compact;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = compact
          ? (c.maxWidth >= 680 ? 4 : (c.maxWidth >= 520 ? 3 : 2))
          : (c.maxWidth >= 900 ? 3 : (c.maxWidth >= 620 ? 2 : 1));
      // Rows of equal-height cells, so cards of different text length line up.
      return Column(
        children: [
          for (var i = 0; i < children.length; i += cols) ...[
            if (i > 0) const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < cols; j++) ...[
                    if (j > 0) const SizedBox(width: 12),
                    Expanded(
                      child: i + j < children.length
                          ? children[i + j]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}

/// A form-sized column (name, review) centred on a wide page.
class _Narrow extends StatelessWidget {
  const _Narrow({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.topStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: child,
    ),
  );
}

// ───────────────────────── templates ─────────────────────────

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({super.key, required this.features, required this.store});

  final List<FeatureModule> features;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'القوالب',
      subtitle: 'اختار قالب جاهز وابدأ تطبيقك في أقل من دقيقة',
      children: [
        _ResponsiveGrid(
          children: [
            for (final t in AppTemplate.all)
              _TemplateCard(
                template: t,
                onTap: () => Navigator.of(context).push(
                  PageRouteBuilder(
                    pageBuilder: (_, _, _) => NewAppWizard(
                      features: features,
                      store: store,
                      initial: t,
                    ),
                    transitionDuration: Duration.zero,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final AppTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(template.colorValue);
    return PuiCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Color.lerp(color, Colors.white, .55),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Pui.line, width: 1.5),
            ),
            child: Icon(templateIcon(template.id), color: Pui.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  template.title,
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  template.blurb,
                  style: TextStyle(color: Pui.muted, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  '${arabicDigits(template.screens)} شاشة · '
                  '${arabicDigits(template.components.length)} مكوّنات',
                  style: TextStyle(color: color, fontSize: 11.5),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left, color: Pui.muted),
        ],
      ),
    );
  }
}

/// Step 1 of the wizard (app type), laid out per the owner's approved
/// mockup: a white card on one side carrying "اختر نوع تطبيقك" and a 2x2
/// grid of the four real templates, and a live phone preview of the selected
/// template on the other. The preview is the real embedded preview of the
/// whole template; before any pick it shows a neutral note instead of
/// pretending a choice, and the custom (blank) template explains why it has
/// no canned preview. On a narrow page the cards stack and the preview stays
/// out, like before.
class _TemplateStep extends StatelessWidget {
  const _TemplateStep({required this.selected, required this.onPick});

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1000 ? 4 : 2;
    final art = width >= 1000 ? 330.0 : 190.0;
    final all = AppTemplate.all;
    Widget card(AppTemplate t) => _TypeCard(
      template: t,
      selected: selected?.id == t.id,
      onTap: () => onPick(t),
      artHeight: art,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر نوع التطبيق',
          style: TextStyle(
            color: Pui.ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'اختر القالب الذي يناسب فكرتك، وتقدر تخصصه بعدين.',
          style: TextStyle(color: Pui.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < all.length; i += cols) ...[
          if (i > 0) const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: 16),
                  Expanded(
                    child: i + j < all.length
                        ? card(all[i + j])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// One app-type card in the Owner's Gemini design: phone art on top, the
/// template's real title and blurb, its real component and screen counts,
/// and a pick button. The selected card gets a blue border and glow.
class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.template,
    required this.selected,
    required this.onTap,
    this.artHeight = 330,
  });

  final AppTemplate template;
  final bool selected;
  final VoidCallback onTap;
  final double artHeight;

  Widget _stat(IconData icon, String text) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 22, color: Pui.muted),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            color: Pui.ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasArt = const {
      'blank',
      'bookings',
      'store',
      'restaurant',
    }.contains(template.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pui.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? Pui.primary : Pui.line,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (selected ? Pui.primary : const Color(0xFF1E3A8A))
                  .withValues(alpha: selected ? 0.22 : 0.07),
              blurRadius: selected ? 26 : 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasArt)
              Container(
                height: artHeight,
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 0.3),
                    radius: 0.9,
                    colors: [
                      Pui.primary.withValues(alpha: 0.16),
                      Pui.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
                child: Image.asset(
                  'assets/templates/${template.id}.webp',
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  isAntiAlias: true,
                  excludeFromSemantics: true,
                ),
              )
            else
              Container(
                height: 120,
                color: Pui.surface2,
                child: Icon(templateIcon(template.id), color: Pui.ink),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              child: Column(
                children: [
                  Text(
                    template.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Pui.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    template.blurb,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Pui.muted,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _stat(
                        Icons.settings_outlined,
                        '${arabicDigits(template.components.length)} مكونات',
                      ),
                      Container(width: 1, height: 36, color: Pui.line),
                      _stat(
                        Icons.grid_view_rounded,
                        '${arabicDigits(template.screens)} شاشات',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? Pui.primary : Pui.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Pui.primary, width: 1.5),
                    ),
                    child: Text(
                      selected ? 'القالب مختار' : 'اختر القالب',
                      style: TextStyle(
                        color: selected ? Colors.white : Pui.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────── wizard ─────────────────────────

/// Labeled step indicator of the wizard, in the style of the owner's
/// approved mockup: numbered circles joined by a line, the current step in
/// blue. Labels are the real four steps.
class _WizardStepper extends StatelessWidget {
  const _WizardStepper({required this.current, required this.labels});

  final int current;
  final List<String> labels;

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.edit_outlined,
    Icons.extension_outlined,
    Icons.check_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 460;
        final size = narrow ? 36.0 : 44.0;
        Widget step(int i) {
          final active = i == current;
          final done = i < current;
          return SizedBox(
            width: narrow ? 64 : 80,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? Pui.primary : Pui.surface,
                    border: Border.all(
                      color: active || done ? Pui.primary : Pui.line,
                      width: 1.5,
                    ),
                    boxShadow: active
                        ? [
                            BoxShadow(
                              color: Pui.primary.withValues(alpha: 0.3),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    _icons[i % _icons.length],
                    size: narrow ? 18 : 22,
                    color: active
                        ? Colors.white
                        : (done ? Pui.primary : Pui.muted),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      color: active ? Pui.primary : Pui.muted,
                      fontSize: 12.5,
                      fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++) ...[
              if (i > 0)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: size / 2 - 1),
                    child: Container(
                      height: 2,
                      color: i <= current ? Pui.primary : Pui.line,
                    ),
                  ),
                ),
              step(i),
            ],
          ],
        );
      },
    );
  }
}

class NewAppWizard extends StatefulWidget {
  const NewAppWizard({
    super.key,
    required this.features,
    required this.store,
    this.initial,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final AppTemplate? initial;

  @override
  State<NewAppWizard> createState() => _NewAppWizardState();
}

class _NewAppWizardState extends State<NewAppWizard> {
  late int _step = widget.initial == null ? 0 : 1;
  late AppTemplate? _template = widget.initial;
  late final TextEditingController _name = TextEditingController(
    text: widget.initial == null ? '' : '',
  );
  late final Set<String> _components = {...?widget.initial?.components};
  String? _error;
  List<String> _autoAdded = const [];

  /// The app's look: light by default, with the template's own color until
  /// the owner picks one. Stored on the app and read by every build path.
  bool _dark = false;
  String? _primaryHex;
  String? _secondaryHex;
  String? _cardHex;
  String? _backgroundHex;

  String _titleOf(String id) {
    for (final f in widget.features) {
      if (f.id == id) return ComponentsScreen.titleOf(f);
    }
    return id;
  }

  // The name is asked last, right before the review: the owner picks what the
  // app is made of first and names it once he has seen the shape of it.
  static const _steps = ['القالب', 'المكوّنات', 'الألوان', 'الاسم', 'المراجعة'];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _pick(AppTemplate t) => setState(() {
    _template = t;
    _components
      ..clear()
      ..addAll(t.components);
    _error = null;
  });

  bool _created = false;
  bool _creating = false;

  Future<void> _next() async {
    if (_step == 0 && _template == null) {
      setState(() => _error = 'اختار قالب الأول');
      return;
    }
    if (_step == 3 && _name.text.trim().length < 2) {
      setState(() => _error = 'اكتب اسم التطبيق (حرفين على الأقل)');
      return;
    }
    if (_step == 1 && _components.isEmpty) {
      setState(() => _error = 'اختار مكوّن واحد على الأقل');
      return;
    }
    if (_step == 1) {
      // Mandatory dependencies are added before the review, never left for
      // the build request to reject.
      final List<String> added;
      try {
        added = missingRequirements(_components, target: 'android');
      } on RequirementsUnresolved catch (e) {
        setState(() => _error = e.message);
        return;
      }
      _components.addAll(added);
      _autoAdded = added;
    }
    if (_step == _steps.length - 1) {
      // A double tap or a repeated submit must create one app only.
      if (_created || _creating) return;
      setState(() {
        _creating = true;
        _error = null;
      });
      final AppProject app;
      try {
        app = await widget.store.create(
          name: _name.text,
          template: _template!,
          components: _components.toList(),
          theme: {
            'themeMode': _dark ? 'dark' : 'light',
            'primaryColor': ?_primaryHex,
            'secondaryColor': ?_secondaryHex,
            'cardColor': ?_cardHex,
            'backgroundColor': ?_backgroundHex,
          },
        );
      } on AppsFailure catch (e) {
        if (!mounted) return;
        setState(() {
          _creating = false;
          _error = e.message;
        });
        return;
      }
      _created = true;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, _, _) => AppDetailsPage(
            features: widget.features,
            store: widget.store,
            appId: app.id,
          ),
          transitionDuration: Duration.zero,
        ),
      );
      return;
    }
    setState(() {
      _step++;
      _error = null;
    });
  }

  void _back() {
    if (_step == 0 || (widget.initial != null && _step == 1)) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _step--;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'تطبيق جديد',
      subtitle:
          'الخطوة ${arabicDigits(_step + 1)} من ${arabicDigits(_steps.length)} · ${_steps[_step]}',
      bottom: _bottomBar(),
      children: [
        _WizardStepper(current: _step, labels: _steps),
        const SizedBox(height: 20),
        _body(),
      ],
    );
  }

  Widget _bottomBar() {
    final n = _components.length;
    return PuiBottomBar(
      key: const Key('wizard-bottom-bar'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: const TextStyle(color: Pui.danger, fontSize: 13),
              ),
            ),
          Row(
            children: [
              SizedBox(
                width: 150,
                child: PuiButton(ghost: true, label: 'رجوع', onPressed: _back),
              ),
              Expanded(
                child: Center(
                  child: _step == 1
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: Pui.accentSoft,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.task_alt_rounded,
                                color: Pui.primary,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'المختار: ${arabicDigits(n)}',
                                key: const Key('wizard-selected-count'),
                                style: TextStyle(
                                  color: Pui.ink,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              SizedBox(
                width: 200,
                child: PuiButton(
                  tint: _tint,
                  label: _step == _steps.length - 1
                      ? 'إنشاء التطبيق'
                      : 'التالي',
                  loading: _creating,
                  onPressed: _creating ? null : _next,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _body() {
    switch (_step) {
      case 0:
        return _TemplateStep(selected: _template, onPick: _pick);
      case 1:
        final picker = PuiCard(
          radius: 18,
          padding: const EdgeInsets.all(18),
          child: _ComponentPicker(
            features: widget.features,
            template: _template!,
            selected: _components,
            onChanged: () => setState(() => _error = null),
          ),
        );
        if (_template!.id == 'blank' ||
            EmbedRoute.validFeatures(_template!.id, const ['auth']) == null) {
          return picker;
        }
        return _EmulatorSplit(
          key: const Key('wizard.emulator.split'),
          templateId: _template!.id,
          selected: _components,
          picker: picker,
          features: widget.features,
        );
      case 2:
        return _colorsStep();
      case 3:
        return _nameStep();
      default:
        final t = _template!;
        return _Narrow(
          child: PuiCard(
            radius: 18,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('الاسم', _name.text.trim()),
                _kv('القالب', t.title),
                _kv('المكوّنات', '${arabicDigits(_components.length)} مكوّن'),
                _kv('الشاشات', '${arabicDigits(t.screens)} شاشة تقريبًا'),
                _kv('المظهر', _lookLabel),
                if (_autoAdded.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'أضفنا تلقائيًا لأنها لازمة لمكوّنات اخترتها: '
                      '${_autoAdded.map(_titleOf).join('، ')}',
                      style: TextStyle(color: Pui.muted, fontSize: 12.5),
                    ),
                  ),
              ],
            ),
          ),
        );
    }
  }

  /// The last thing asked before the review: the app's name. It gets a full
  /// card and a large field, because it is the one word the owner's customers
  /// read under the icon.
  Widget _nameStep() {
    return _Narrow(
      child: PuiCard(
        radius: 18,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: Pui.accentSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.badge_outlined,
                    color: Pui.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'اسم تطبيقك',
                        style: TextStyle(
                          color: Pui.ink,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'الاسم اللي هيظهر تحت الأيقونة على الموبايل',
                        style: TextStyle(color: Pui.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key('wizard.name.field'),
              controller: _name,
              autofocus: true,
              style: TextStyle(
                color: Pui.ink,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: (_) => _next(),
              decoration: InputDecoration(
                hintText: 'مثال: متجر يوسف',
                hintStyle: TextStyle(
                  color: Pui.muted,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                prefixIcon: Icon(Icons.edit_outlined, size: 19, color: Pui.muted),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                filled: true,
                fillColor: Pui.surface2,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Pui.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: Pui.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Pui.accent, width: 1.6),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'حرفين على الأقل. تقدر تغيّره بعدين من صفحة التطبيق.',
              style: TextStyle(color: Pui.muted, fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }

  /// The colors the owner can pick, as `#RRGGBB`.
  static const _swatches = [
    '#2457E6',
    '#0D9488',
    '#7C3AED',
    '#E11D48',
    '#F59E0B',
    '#16A34A',
    '#0EA5E9',
    '#111827',
  ];

  /// Ready-made looks, so a client can pick one in a tap.
  static const _presets = <(String, String, bool, String?, String?)>[
    ('بَنّاء', 'الأزرق الافتراضي', false, null, null),
    ('غامق', 'أزرق على أسود', true, '#2457E6', '#7C3AED'),
    ('دافئ', 'برتقالي وأحمر', false, '#F59E0B', '#E11D48'),
    ('أخضر', 'أخضر وسماء', false, '#16A34A', '#0EA5E9'),
  ];

  Color get _defaultPrimary => Color(_template!.colorValue);

  Color? _colorOf(String? hex) => hex == null
      ? null
      : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

  bool get _isDefaultLook =>
      !_dark &&
      _primaryHex == null &&
      _secondaryHex == null &&
      _cardHex == null &&
      _backgroundHex == null;

  String get _lookLabel {
    if (_isDefaultLook) return 'الافتراضي';
    final parts = <String>[_dark ? 'غامق' : 'فاتح'];
    if (_primaryHex != null) parts.add('أساسي \u2066$_primaryHex\u2069');
    if (_secondaryHex != null) parts.add('ثانوي \u2066$_secondaryHex\u2069');
    if (_cardHex != null) parts.add('كارت \u2066$_cardHex\u2069');
    if (_backgroundHex != null) parts.add('خلفية \u2066$_backgroundHex\u2069');
    return parts.join(' · ');
  }

  void _resetLook() => setState(() {
    _dark = false;
    _primaryHex = null;
    _secondaryHex = null;
    _cardHex = null;
    _backgroundHex = null;
  });

  Widget _colorsStep() {
    Widget modeChip(String label, bool dark, Key key) {
      final on = _dark == dark;
      return InkWell(
        key: key,
        onTap: () => setState(() => _dark = dark),
        borderRadius: BorderRadius.circular(99),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: on ? Pui.accentSoft : Pui.surface2,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: on ? Pui.primary : Pui.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                size: 16,
                color: on ? Pui.primary : Pui.muted,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: on ? Pui.primary : Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget presetCard(
      String name,
      String note,
      bool dark,
      String? primary,
      String? secondary,
      int index,
    ) {
      final on =
          _dark == dark &&
          _primaryHex == primary &&
          _secondaryHex == secondary &&
          _cardHex == null &&
          _backgroundHex == null;
      final p = _colorOf(primary) ?? _defaultPrimary;
      final sec = _colorOf(secondary) ?? p;
      return InkWell(
        key: Key('preset_$index'),
        onTap: () => setState(() {
          _dark = dark;
          _primaryHex = primary;
          _secondaryHex = secondary;
          _cardHex = null;
          _backgroundHex = null;
        }),
        borderRadius: BorderRadius.circular(13),
        child: Container(
          width: 132,
          margin: const EdgeInsetsDirectional.only(end: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: on ? Pui.accentSoft : Pui.surface2,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: on ? Pui.primary : Pui.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [p, sec]),
                      borderRadius: BorderRadius.circular(7),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: dark
                          ? const Color(0xFF0B0F1C)
                          : const Color(0xFFF6F7FB),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: Pui.line),
                    ),
                  ),
                  const Spacer(),
                  if (on)
                    Icon(Icons.check_circle, size: 16, color: Pui.primary),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                name,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(note, style: TextStyle(color: Pui.muted, fontSize: 11)),
            ],
          ),
        ),
      );
    }

    Widget swatchBlock(
      String label,
      String hint,
      String? value,
      ValueChanged<String?> onPick,
      String prefix,
    ) {
      Widget dot(String? hex, Key key) {
        final c = _colorOf(hex);
        final chosen = value == hex;
        return Padding(
          padding: const EdgeInsetsDirectional.only(end: 8, bottom: 8),
          child: InkWell(
            key: key,
            onTap: () => onPick(hex),
            borderRadius: BorderRadius.circular(99),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c ?? Pui.surface2,
                border: Border.all(
                  color: chosen ? Pui.ink : Pui.line,
                  width: chosen ? 2.4 : 1,
                ),
              ),
              child: c == null
                  ? Icon(Icons.format_color_reset, size: 16, color: Pui.muted)
                  : chosen
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: c.computeLuminance() > .45
                          ? const Color(0xFF111827)
                          : Colors.white,
                    )
                  : null,
            ),
          ),
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Pui.ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(hint, style: TextStyle(color: Pui.muted, fontSize: 11.5)),
          const SizedBox(height: 8),
          Wrap(
            children: [
              dot(null, Key('${prefix}_default')),
              for (final hex in _swatches) dot(hex, Key('${prefix}_$hex')),
            ],
          ),
        ],
      );
    }

    final card = PuiCard(
      radius: 18,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'شكل التطبيق',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                key: const Key('look_reset'),
                onPressed: _isDefaultLook ? null : _resetLook,
                child: const Text('رجّع الافتراضي'),
              ),
            ],
          ),
          Text(
            'اختار شكل جاهز، أو ظبّط كل حاجة لوحدها. الشكل بيتحفظ على '
            'التطبيق وبيتطبق في البناء الجاي.',
            style: TextStyle(color: Pui.muted, fontSize: 12.5, height: 1.6),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 108,
            child: ListView(
              key: const Key('look_presets'),
              scrollDirection: Axis.horizontal,
              children: [
                for (var i = 0; i < _presets.length; i++)
                  presetCard(
                    _presets[i].$1,
                    _presets[i].$2,
                    _presets[i].$3,
                    _presets[i].$4,
                    _presets[i].$5,
                    i,
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'الوضع',
            style: TextStyle(
              color: Pui.ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'فاتح للنهار، غامق لليل. بيغيّر الخلفية ولون النص.',
            style: TextStyle(color: Pui.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              modeChip('فاتح', false, const Key('theme_mode_light')),
              const SizedBox(width: 8),
              modeChip('غامق', true, const Key('theme_mode_dark')),
            ],
          ),
          const SizedBox(height: 16),
          swatchBlock(
            'اللون الأساسي',
            'الأزرار والعناوين والأشرطة.',
            _primaryHex,
            (v) => setState(() => _primaryHex = v),
            'primary',
          ),
          const SizedBox(height: 10),
          swatchBlock(
            'اللون الثانوي',
            'بيكمّل الأول في التدرجات.',
            _secondaryHex,
            (v) => setState(() => _secondaryHex = v),
            'secondary',
          ),
          const SizedBox(height: 10),
          swatchBlock(
            'لون الكارت',
            'خلفية الكروت والقوائم.',
            _cardHex,
            (v) => setState(() => _cardHex = v),
            'card',
          ),
          const SizedBox(height: 10),
          swatchBlock(
            'لون الخلفية',
            'خلفية الشاشات.',
            _backgroundHex,
            (v) => setState(() => _backgroundHex = v),
            'background',
          ),
        ],
      ),
    );
    final preview = _LookPreview(
      primary: _colorOf(_primaryHex) ?? _defaultPrimary,
      secondary:
          _colorOf(_secondaryHex) ?? _colorOf(_primaryHex) ?? _defaultPrimary,
      dark: _dark,
      card: _colorOf(_cardHex),
      background: _colorOf(_backgroundHex),
      title: _name.text.trim().isEmpty ? 'تطبيقك' : _name.text.trim(),
    );
    final previewCard = PuiCard(
      key: const Key('look_preview_card'),
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_iphone_rounded, size: 16, color: Pui.primary),
              const SizedBox(width: 6),
              Text(
                'معاينة حية',
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'بتتغير مع كل اختيار',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Pui.muted, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          preview,
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) {
        // Wide screens watch the preview while they pick: the controls and the
        // app look stand next to each other instead of one above the other.
        if (box.maxWidth < 1000) {
          return _Narrow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                const SizedBox(height: 14),
                previewCard,
              ],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: card),
            const SizedBox(width: 16),
            SizedBox(width: 380, child: previewCard),
          ],
        );
      },
    );
  }

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Text(k, style: TextStyle(color: Pui.muted, fontSize: 13)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            v,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: Pui.ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ComponentPicker extends StatefulWidget {
  const _ComponentPicker({
    required this.features,
    required this.template,
    required this.selected,
    required this.onChanged,
  });

  final List<FeatureModule> features;
  final AppTemplate template;
  final Set<String> selected;
  final VoidCallback onChanged;

  @override
  State<_ComponentPicker> createState() => _ComponentPickerState();
}

enum _PickFilter { all, chosen, notChosen }

class _ComponentPickerState extends State<_ComponentPicker> {
  String _query = '';
  _PickFilter _filter = _PickFilter.all;
  final Set<String> _collapsed = {};

  List<FeatureModule> get _allowed =>
      widget.features.where((f) => widget.template.allows(f.id)).toList();

  /// Recommended partners of [id] that this template offers and the user
  /// has not chosen yet. These are suggestions, never hard requirements:
  /// features stay independent and talk through host-wired events.
  List<FeatureModule> _missingPartners(String id) {
    final partners = componentPartners[id] ?? const <String>[];
    return [
      for (final f in _allowed)
        if (partners.contains(f.id) && !widget.selected.contains(f.id)) f,
    ];
  }

  /// Title of the first chosen component that needs [id], if any.
  String? _requiredBy(String id) {
    for (final f in widget.features) {
      if (f.id != id &&
          widget.selected.contains(f.id) &&
          (componentRequires[f.id] ?? const <String>[]).contains(id)) {
        return ComponentsScreen.titleOf(f);
      }
    }
    return null;
  }

  void _toggle(String id) {
    setState(() {
      if (!widget.selected.remove(id)) widget.selected.add(id);
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final all = _allowed;
    final q = _query.trim();
    final list = all.where((f) {
      final on = widget.selected.contains(f.id);
      if (_filter == _PickFilter.chosen && !on) return false;
      if (_filter == _PickFilter.notChosen && on) return false;
      if (q.isEmpty) return true;
      final info = componentInfo[f.id];
      final hay =
          '${ComponentsScreen.titleOf(f)} ${info?.what ?? ''} '
          '${info?.adds.join(' ') ?? ''}';
      return hay.contains(q);
    }).toList();
    final chosenCount = all.where((f) => widget.selected.contains(f.id)).length;
    final searchField = TextField(
      key: const Key('component-search'),
      onChanged: (v) => setState(() => _query = v),
      style: TextStyle(color: Pui.ink, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'دوّر على مكوّن...',
        hintStyle: TextStyle(color: Pui.muted, fontSize: 13.5),
        prefixIcon: Icon(Icons.search, size: 20, color: Pui.muted),
        isDense: true,
        filled: true,
        fillColor: Pui.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: Pui.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: Pui.line),
        ),
      ),
    );
    final chipsRow = Row(
      children: [
        for (final (f, label) in [
          (_PickFilter.all, 'الكل (${arabicDigits(all.length)})'),
          (_PickFilter.chosen, 'المحدد (${arabicDigits(chosenCount)})'),
          (
            _PickFilter.notChosen,
            'غير المحدد (${arabicDigits(all.length - chosenCount)})',
          ),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: InkWell(
                key: Key('component-filter-${f.name}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _filter == f ? Pui.primary : Pui.surface,
                    border: Border.all(
                      color: _filter == f ? Pui.primary : Pui.soft,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : Pui.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Pui.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Pui.line),
          ),
          child: LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 640
                ? Row(
                    children: [
                      SizedBox(width: 330, child: chipsRow),
                      const SizedBox(width: 12),
                      Expanded(child: searchField),
                    ],
                  )
                : Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      chipsRow,
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'مفيش مكوّن بالاسم ده.',
              style: TextStyle(color: Pui.muted, fontSize: 13),
            ),
          ),
        LayoutBuilder(
          builder: (context, c) {
            final used = <String>{};
            final groups = <(String, IconData, List<FeatureModule>)>[];
            for (final (title, icon, ids) in _componentGroups) {
              final fs = [
                for (final f in list)
                  if (ids.contains(f.id)) f,
              ];
              used.addAll(ids);
              if (fs.isNotEmpty) groups.add((title, icon, fs));
            }
            final rest = [
              for (final f in list)
                if (!used.contains(f.id)) f,
            ];
            if (rest.isNotEmpty) {
              groups.add(('أخرى', Icons.extension_rounded, rest));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (title, icon, fs) in groups) ...[
                  _GroupHeader(
                    title,
                    icon,
                    fs.where((f) => widget.selected.contains(f.id)).length,
                    fs.length,
                    open: !_collapsed.contains(title),
                    onTap: () => setState(() {
                      if (!_collapsed.remove(title)) _collapsed.add(title);
                    }),
                  ),
                  if (!_collapsed.contains(title))
                    _ResponsiveGrid(
                      compact: true,
                      children: [
                        for (final f in fs)
                          _ComponentCard(
                            id: f.id,
                            title: ComponentsScreen.titleOf(f),
                            info: componentInfo[f.id],
                            on: widget.selected.contains(f.id),
                            onTap: () => _toggle(f.id),
                            requiredBy: _requiredBy(f.id),
                            hint:
                                widget.selected.contains(f.id) &&
                                    _missingPartners(f.id).isNotEmpty
                                ? 'يشتغل أحسن مع: ${_missingPartners(f.id).map(ComponentsScreen.titleOf).join('، ')}'
                                : null,
                            onAddHint: () {
                              for (final p in _missingPartners(f.id)) {
                                widget.selected.add(p.id);
                              }
                              setState(() {});
                              widget.onChanged();
                            },
                          ),
                      ],
                    ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Functional groups of the wizard's picker, in display order. A component
/// outside every group lands in the last, "أخرى", so a new feature never
/// disappears from the list.
const List<(String, IconData, List<String>)> _componentGroups = [
  (
    'الحسابات والأساسيات',
    Icons.person_rounded,
    ['auth', 'profile', 'settings', 'notifications', 'theme_mode', 'addresses'],
  ),
  (
    'العرض والبحث',
    Icons.storefront_rounded,
    [
      'catalog',
      'store_catalog',
      'booking_catalog',
      'booking_search',
      'booking_branches',
    ],
  ),
  (
    'الطلب والدفع',
    Icons.shopping_bag_rounded,
    [
      'cart',
      'store_cart',
      'store_payment',
      'orders',
      'store_orders',
      'coupons',
      'store_coupons',
      'loyalty',
    ],
  ),
  (
    'الحجز',
    Icons.event_available_rounded,
    ['booking_flow', 'my_bookings', 'booking_reminders'],
  ),
  (
    'التفاعل والدعم',
    Icons.forum_rounded,
    [
      'favorites',
      'store_favorites',
      'rating',
      'booking_rating',
      'support',
      'store_support',
      'booking_chat',
    ],
  ),
];

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(
    this.title,
    this.icon,
    this.chosen,
    this.total, {
    this.open = true,
    this.onTap,
  });
  final String title;
  final IconData icon;
  final int chosen;
  final int total;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${arabicDigits(chosen)} من ${arabicDigits(total)}',
              style: TextStyle(color: Pui.muted, fontSize: 12),
            ),
            const SizedBox(width: 6),
            Icon(
              open
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: Pui.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  const _ComponentCard({
    required this.id,
    required this.title,
    required this.info,
    required this.on,
    required this.onTap,
    this.requiredBy,
    this.hint,
    this.onAddHint,
  });

  final String id;
  final String title;
  final ComponentInfo? info;
  final bool on;
  final VoidCallback onTap;

  /// Title of a chosen component that needs this one, when there is one.
  final String? requiredBy;
  final String? hint;
  final VoidCallback? onAddHint;

  @override
  Widget build(BuildContext context) {
    final screens = info?.adds.length ?? 0;
    return Semantics(
      button: true,
      selected: on,
      label: title,
      child: GestureDetector(
        key: Key('component-card-$id'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: on ? Pui.accentSoft : Pui.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: on ? Pui.primary : Pui.line,
              width: on ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Icon(
                  on
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: on ? Pui.primary : Pui.line,
                  size: 22,
                ),
              ),
              Icon(
                info?.icon ?? Icons.extension_rounded,
                color: Pui.primary,
                size: 30,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (info != null) ...[
                const SizedBox(height: 4),
                Text(
                  info!.what,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Pui.muted,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Tooltip(
                  message: info!.adds.join(' • '),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.desktop_windows_outlined,
                        size: 13,
                        color: Pui.muted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'بيضيف: ${arabicDigits(screens)} ${screens == 1 ? 'شاشة' : 'شاشات'}',
                          style: TextStyle(color: Pui.muted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (requiredBy != null) ...[
                const SizedBox(height: 8),
                PuiTag(
                  on
                      ? 'مطلوب لـ $requiredBy'
                      : 'هيتضاف تلقائيًا · مطلوب لـ $requiredBy',
                  tone: PuiTone.warn,
                ),
              ],
              if (hint != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      hint!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Pui.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GestureDetector(
                      key: const Key('component-add-partners'),
                      onTap: onAddHint,
                      child: Text(
                        'ضيفه',
                        style: TextStyle(
                          color: Pui.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────── details / dashboard ─────────────────────────

/// The app's details page. On a wide screen the preview opens beside the
/// details (the platform turns light while it is open); on a narrow one it is
/// a full-screen route.
class AppDetailsPage extends StatefulWidget {
  const AppDetailsPage({
    super.key,
    required this.features,
    required this.store,
    required this.appId,
    this.dashboard = false,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final String appId;
  final bool dashboard;

  @override
  State<AppDetailsPage> createState() => _AppDetailsPageState();
}

class _AppDetailsPageState extends State<AppDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= PreviewHost.sideBySideMinWidth;
    final body = _AppDetailsBody(
      features: widget.features,
      store: widget.store,
      appId: widget.appId,
      dashboard: widget.dashboard,
      previewBelow: !wide,
    );
    if (!wide) return body;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final app = widget.store.byId(widget.appId);
        final id = app?.template.id;
        if (id == null || !previewTabs.containsKey(id)) return body;
        // The preview is always there, beside the details. It loads its own
        // session; this page never holds a token for it.
        return Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(child: body),
            ColoredBox(
              color: Pui.bg,
              child: SizedBox(
                width: 440,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: EmbeddedPreviewPanel(
                    key: ValueKey('details.preview.$id'),
                    templateId: id,
                    features: app!.components,
                    look: EmbedRoute.lookOf(app.settings, name: app.name),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AppDetailsBody extends StatelessWidget {
  const _AppDetailsBody({
    required this.features,
    required this.store,
    required this.appId,
    required this.previewBelow,
    this.dashboard = false,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final String appId;
  final bool dashboard;
  final bool previewBelow;

  /// The owner's own inbox, so a sent entry is visible without leaving the
  /// dashboard.
  /// The notifications this app's owner already sent, read from the app's
  /// own store-admin route rather than the platform inbox.
  void _openOwnerInbox(BuildContext context, String appId) {
    showDialog<void>(
      context: context,
      builder: (_) => SentNotificationsDialog(store: store, appId: appId),
    );
  }

  /// Opens the send form for this app's customers: everyone, or one.
  Future<void> _sendNotification(BuildContext context, String appId) async {
    await showDialog<void>(
      context: context,
      builder: (_) => BroadcastDialog(store: store, appId: appId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final app = store.byId(appId);
        if (app == null) {
          return const _PageFrame(title: 'التطبيق غير موجود', children: []);
        }
        final build = app.build;
        final status = build?.status;
        final ready = status == BuildStatus.success;
        final running = app.building;
        final failed =
            status == BuildStatus.failure || status == BuildStatus.timedOut;
        final t = app.template;
        final color = Color(t.colorValue);
        final byId = {for (final f in features) f.id: f};
        return _PageFrame(
          title: app.name,
          subtitle: '${t.kind} · أندرويد',
          children: [
            PuiCard(
              radius: 20,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: Color.lerp(color, Colors.white, .55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Pui.line, width: 1.5),
                        ),
                        child: Icon(
                          templateIcon(t.id),
                          color: Pui.ink,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          build == null
                              ? '● مسودة — لم يبدأ البناء'
                              : '● ${status!.label}',
                          style: TextStyle(
                            color: ready
                                ? Pui.accent
                                : failed
                                ? Pui.danger
                                : build == null
                                ? Pui.muted
                                : Pui.warn,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (running) ...[
                    const SizedBox(height: 16),
                    BuildProgressView(progress: build?.progress),
                  ],
                  if (failed) ...[
                    const SizedBox(height: 12),
                    Text(
                      build!.failureMessage ??
                          'البناء ما نجحش. تقدر تحاول تاني.',
                      key: const Key('build_failure'),
                      style: const TextStyle(
                        color: Pui.danger,
                        fontSize: 12.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 18,
                    runSpacing: 6,
                    children: [
                      _meta('${arabicDigits(t.screens)} شاشة'),
                      _meta('${arabicDigits(app.components.length)} مكوّنات'),
                      _meta('أُنشئ ${timeLabel(app.createdAt)}'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _AppLinkRow(
                    label: 'لينك التطبيق:',
                    url: AppLink(app.id).url(Uri.base),
                    linkKey: const Key('app-link'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BuildButton(store: store, app: app),
                const SizedBox(height: 10),
                // Local builds are off the platform UI (owner decision
                // 2026-12-04): builds run on Codemagic only. LocalBuildPanel
                // stays in the code, dormant, for a later return.
                DashboardCustomizer(store: store, app: app),
                const SizedBox(height: 10),
                // The client's own Paymob keys: checked here, saved nowhere
                // until the backend is approved to store them.
                const PaymobSetupCard(),
              ],
            ),
            if (t.id == 'store') ...[
              _AppLinkRow(
                label: 'لينك إدارة المتجر:',
                url: AppLink(app.id, admin: true).url(Uri.base),
                linkKey: const Key('app-link-admin'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('open-store-admin'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => storeAdminPageFor(app),
                  ),
                ),
                icon: const Icon(Icons.storefront_outlined),
                label: const Text('إدارة المتجر'),
              ),
            ],
            // Sending a notification is the owner's own action, not a
            // per-app one: every app page offers it while the platform
            // composes the notifications feature.
            if (byId.containsKey('notifications')) ...[
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('send-notification'),
                onPressed: () => _sendNotification(context, app.id),
                icon: const Icon(Icons.campaign_outlined),
                label: const Text('إرسال إشعار'),
              ),
            ],
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('open-owner-inbox'),
              onPressed: () => _openOwnerInbox(context, app.id),
              icon: const Icon(Icons.notifications_none_rounded),
              label: const Text('الإشعارات المُرسلة'),
            ),
            if (!previewTabs.containsKey(t.id))
              const NoPreviewNote()
            else if (previewBelow)
              EmbeddedPreviewPanel(
                key: ValueKey('details.preview.${t.id}'),
                templateId: t.id,
                features: app.components,
                look: EmbedRoute.lookOf(app.settings, name: app.name),
                lazy: true,
              ),
            if (ready) ...[
              const SizedBox(height: 22),
              DeliverySection(
                appName: app.name,
                wide: MediaQuery.sizeOf(context).width >= 900,
                onOpen: (f) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PlatformFeaturePage(
                      feature: f,
                      appName: app.name,
                      live: f.id == 'source'
                          ? {
                              f.actions.first: () async {
                                try {
                                  final saved = await store.downloadSource(
                                    app.id,
                                  );
                                  return saved
                                      ? 'بدأ تنزيل كود المصدر. المتصفح هيعرض شريط التقدّم.'
                                      : 'التنزيل متاح من المتصفح فقط.';
                                } on AppsFailure catch (e) {
                                  return e.message;
                                }
                              },
                            }
                          : const {},
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            Text(
              'المكوّنات المركّبة',
              style: TextStyle(
                color: Pui.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            PuiCard(
              radius: 18,
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  for (final c in app.components)
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        final f = byId[c];
                        if (f != null) {
                          Navigator.of(context).pushNamed(f.initialRoute);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: Pui.surface2,
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Pui.line),
                        ),
                        child: Text(
                          byId[c] == null
                              ? c
                              : ComponentsScreen.titleOf(byId[c]!),
                          style: TextStyle(
                            color: Pui.ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PuiButton(
                    ghost: true,
                    label: 'تعديل المكوّنات',
                    onPressed: () => Navigator.of(context).push(
                      PageRouteBuilder(
                        pageBuilder: (_, _, _) => EditComponentsPage(
                          features: features,
                          store: store,
                          appId: appId,
                        ),
                        transitionDuration: Duration.zero,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: PuiButton(
                    ghost: true,
                    label: 'إعادة التسمية',
                    onPressed: () => _renameDialog(context, app),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _deleteDialog(context, app),
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Center(
                  child: Text(
                    'حذف التطبيق',
                    style: TextStyle(
                      color: Pui.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _meta(String s) =>
      Text(s, style: TextStyle(color: Pui.muted, fontSize: 12));

  void _renameDialog(BuildContext context, AppProject app) {
    final ctrl = TextEditingController(text: app.name);
    showDialog<void>(
      context: context,
      builder: (dctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Pui.surface,
          title: Text(
            'إعادة التسمية',
            style: TextStyle(color: Pui.ink, fontSize: 16),
          ),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            style: TextStyle(color: Pui.ink),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dctx).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dctx).pop();
                try {
                  await store.rename(app.id, ctrl.text);
                } on AppsFailure catch (e) {
                  if (context.mounted) _toast(context, e.message);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteDialog(BuildContext context, AppProject app) {
    showDialog<void>(
      context: context,
      builder: (dctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Pui.surface,
          title: Text(
            'حذف «${app.name}»؟',
            style: TextStyle(color: Pui.ink, fontSize: 16),
          ),
          content: Text(
            'هيتحذف من حسابك نهائيًا.',
            style: TextStyle(color: Pui.muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dctx).pop(),
              child: const Text('إلغاء'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(dctx).pop();
                try {
                  await store.remove(app.id);
                } on AppsFailure catch (e) {
                  if (context.mounted) _toast(context, e.message);
                  return;
                }
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
  }
}

class EditComponentsPage extends StatefulWidget {
  const EditComponentsPage({
    super.key,
    required this.features,
    required this.store,
    required this.appId,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final String appId;

  @override
  State<EditComponentsPage> createState() => _EditComponentsPageState();
}

class _EditComponentsPageState extends State<EditComponentsPage> {
  late final Set<String> _sel = {
    ...widget.store.byId(widget.appId)!.components,
  };
  String? _note;

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'تعديل المكوّنات',
      subtitle: 'اضغط على المكوّن لإضافته أو إزالته',
      children: [
        PuiCard(
          radius: 18,
          padding: const EdgeInsets.all(18),
          child: _ComponentPicker(
            features: widget.features,
            template: widget.store.byId(widget.appId)!.template,
            selected: _sel,
            onChanged: () {},
          ),
        ),
        const SizedBox(height: 16),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _note!,
              style: TextStyle(color: Pui.muted, fontSize: 12.5),
            ),
          ),
        PuiButton(
          tint: _tint,
          label: 'حفظ التعديلات',
          onPressed: () {
            if (_sel.isEmpty) return;
            final List<String> added;
            try {
              added = missingRequirements(_sel, target: 'android');
            } on RequirementsUnresolved catch (e) {
              setState(() => _note = e.message);
              return;
            }
            if (added.isNotEmpty) {
              final names = added.map((id) {
                for (final f in widget.features) {
                  if (f.id == id) return ComponentsScreen.titleOf(f);
                }
                return id;
              });
              setState(() {
                _sel.addAll(added);
                _note =
                    'أضفنا تلقائيًا لأنها لازمة: ${names.join('، ')}. '
                    'راجع ثم اضغط حفظ مرة تانية.';
              });
              return;
            }
            () async {
              try {
                await widget.store.setComponents(widget.appId, _sel.toList());
                if (context.mounted) Navigator.of(context).pop();
              } on AppsFailure catch (e) {
                if (context.mounted) _toast(context, e.message);
              }
            }();
          },
        ),
      ],
    );
  }
}

/// The build / download control on the app page. What it offers follows the
/// server's build status: build, wait, download, or try again.
class _BuildButton extends StatefulWidget {
  const _BuildButton({required this.store, required this.app});

  final AppsStore store;
  final AppProject app;

  @override
  State<_BuildButton> createState() => _BuildButtonState();
}

class _BuildButtonState extends State<_BuildButton> {
  bool _busy = false;
  ApkAbi _abi = ApkAbi.arm;
  BuildTarget _target = BuildTarget.android;

  /// After a successful build, the picker stays hidden until the user asks
  /// for another build with a different APK type.
  bool _another = false;

  static const _abiOptions = [
    (
      ApkAbi.arm,
      'موبايل (\u2066ARM\u2069)',
      'للموبايلات الحقيقية. الأصغر حجمًا وهو الافتراضي.',
    ),
    (
      ApkAbi.emulator,
      'محاكي (\u2066x86_64\u2069)',
      'يشتغل على محاكي الكمبيوتر، وفيه كمان \u2066ARM\u2069. أكبر حجمًا.',
    ),
    (
      ApkAbi.universal,
      'نسخة مجمّعة (\u2066universal\u2069)',
      'ملف واحد لكل المعماريات اللي يدعمها \u2066Flutter\u2069: \u2066ARM\u2069 و\u2066x86_64\u2069.',
    ),
  ];

  /// The platform choice. iOS is offered as an unsigned file and says so
  /// before the build starts, not after it finishes.
  Widget _targetPicker() {
    const options = [
      (
        BuildTarget.android,
        'أندرويد (APK)',
        'ملف يتثبّت على الموبايل على طول.',
      ),
      (
        BuildTarget.ios,
        'iOS (ملف غير موقّع)',
        'ملف غير موقّع: مش هيتثبّت على الآيفون. التوقيع محتاج حساب Apple Developer.',
      ),
    ];
    return Column(
      key: const Key('target_picker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            'نوع البناء',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        for (final o in options)
          InkWell(
            key: Key('target_${o.$1.wire}'),
            onTap: _busy ? null : () => setState(() => _target = o.$1),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _target == o.$1
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: _target == o.$1
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.$2,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(o.$3, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _iosNote() {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('ios_unsigned_note'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'هيتنزّل ملف \u2066zip\u2069 فيه التطبيق بدون توقيع. '
              'مش هيتثبّت على الآيفون، ومحتاج توقيع بحساب \u2066Apple Developer\u2069 على \u2066Mac\u2069.',
              style: TextStyle(fontSize: 12, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _picker() {
    return Column(
      key: const Key('abi_picker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 6),
          child: Text(
            'نوع ملف الـ \u2066APK\u2069',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        for (final o in _abiOptions)
          InkWell(
            key: Key('abi_${o.$1.wire}'),
            onTap: _busy ? null : () => setState(() => _abi = o.$1),
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _abi == o.$1
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    size: 20,
                    color: _abi == o.$1
                        ? Theme.of(context).colorScheme.primary
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          o.$2,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(o.$3, style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (done != null && mounted) _toast(context, done);
    } on AppsFailure catch (e) {
      if (mounted) _toast(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _downloadButton(AppProject app) {
    final ios = app.buildTarget == BuildTarget.ios;
    return PuiButton(
      key: Key(ios ? 'download_ios' : 'download_apk'),
      tint: _tint,
      loading: _busy,
      label: _busy
          ? 'جاري تجهيز التحميل'
          : (ios ? 'تحميل ملف iOS (غير موقّع)' : 'تحميل APK'),
      onPressed: _busy
          ? null
          : () async {
              final messenger = ScaffoldMessenger.maybeOf(context);
              setState(() => _busy = true);
              String msg;
              try {
                final saved = ios
                    ? await widget.store.downloadIos(app.id)
                    : await widget.store.downloadApk(app.id);
                msg = saved
                    ? 'بدأ التحميل. المتصفح هيعرض شريط التقدّم، والملف كبير فممكن ياخد وقت.'
                    : 'التنزيل متاح من المتصفح فقط.';
              } on AppsFailure catch (e) {
                msg = e.message;
              }
              if (mounted) setState(() => _busy = false);
              messenger?.showSnackBar(
                SnackBar(
                  content: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(msg),
                  ),
                ),
              );
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final status = app.buildStatus;
    if (app.building) {
      return PuiButton(
        ghost: true,
        loading: true,
        label: 'جاري البناء',
        onPressed: null,
      );
    }
    if (status == BuildStatus.success && !_another) {
      final ios = app.buildTarget == BuildTarget.ios;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (ios) _iosNote(),
          _downloadButton(app),
          TextButton(
            key: const Key('build_another_apk'),
            onPressed: () => setState(() => _another = true),
            child: const Text('بناء نسخة تانية (نوع مختلف)'),
          ),
        ],
      );
    }
    final ios = _target == BuildTarget.ios;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _targetPicker(),
        if (ios) _iosNote() else _picker(),
        PuiButton(
          key: const Key('start_build'),
          loading: _busy,
          label: ios
              ? 'ابدأ بناء iOS'
              : (status == null ? 'ابدأ البناء' : 'إعادة البناء'),
          onPressed: _busy
              ? null
              : () => _run(() async {
                  await widget.store.startBuild(
                    app.id,
                    abi: _abi,
                    target: _target,
                  );
                  if (mounted) setState(() => _another = false);
                }),
        ),
      ],
    );
  }
}

/// For tests: the runner the panel talks to.
LocalRunnerClient debugLocalRunner = const HttpLocalRunnerClient();

/// "Build on my computer": the site asks the runner on the user's laptop to
/// build the APK, shows its progress, then hands the file to the browser.
/// Needs the runner started on that computer (tools/local_runner).
class LocalBuildPanel extends StatefulWidget {
  const LocalBuildPanel({super.key, required this.app});

  final AppProject app;

  @override
  State<LocalBuildPanel> createState() => _LocalBuildPanelState();
}

class _LocalBuildPanelState extends State<LocalBuildPanel> {
  final LocalRunnerClient _client = debugLocalRunner;
  bool? _connected;
  String? _jobId;
  LocalJob? _job;
  String? _error;
  Timer? _poll;
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    final ok = await _client.available();
    if (mounted) setState(() => _connected = ok);
  }

  Future<void> _start() async {
    final app = widget.app;
    setState(() {
      _starting = true;
      _error = null;
      _job = null;
    });
    try {
      final features = app.components.isNotEmpty
          ? List<String>.from(app.components)
          : List<String>.from(app.settings['features'] as List? ?? const []);
      _jobId = await _client.start(
        appId: app.id,
        appName: app.name,
        blueprint: localBlueprint(
          template: (app.settings['template'] as String?) ?? app.templateId,
          features: features,
          settings: app.settings,
        ),
      );
      _poll?.cancel();
      _poll = Timer.periodic(const Duration(seconds: 3), (_) => _tick());
      await _tick();
    } on LocalRunnerException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'ما قدرتش أوصل للبرنامج على جهازك. اتأكد إنه شغال.';
      _connected = false;
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _tick() async {
    final id = _jobId;
    if (id == null) return;
    try {
      final j = await _client.job(id);
      if (!mounted) return;
      setState(() => _job = j);
      if (j.terminal) _poll?.cancel();
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'انقطع الاتصال بالبرنامج على جهازك.');
        _poll?.cancel();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final job = _job;
    final running = job != null && !job.terminal;
    final connected = _connected;
    return Column(
      key: const Key('local_build_panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'البناء على جهازك',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          connected == null
              ? 'بنفحص البرنامج على جهازك…'
              : connected
              ? 'البرنامج متصل. اضغط وهنبني الـ APK على جهازك.'
              : 'البرنامج مش شغال على جهازك. شغّله (run.ps1) وبعدها اضغط «افحص الاتصال».',
          key: const Key('local_status'),
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 8),
        if (connected == false && !running)
          TextButton(
            key: const Key('local_recheck'),
            onPressed: _check,
            child: const Text('افحص الاتصال'),
          ),
        if (connected == true && (job == null || job.failed))
          PuiButton(
            key: const Key('local_build'),
            ghost: true,
            loading: _starting,
            label: job == null ? 'ابنِ على جهازي' : 'جرّب تاني',
            onPressed: _starting ? null : _start,
          ),
        if (running)
          Column(
            key: const Key('local_progress'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LinearProgressIndicator(),
              const SizedBox(height: 6),
              Text(job.step, key: const Key('local_step')),
              if (job.lastLine != null)
                Text(
                  job.lastLine!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 11),
                ),
            ],
          ),
        if (job != null && job.done)
          PuiButton(
            key: const Key('local_download'),
            tint: _tint,
            label: 'تحميل الـ APK من جهازك',
            onPressed: () async {
              await _client.download(_jobId!, widget.app.id);
            },
          ),
        if (job != null && job.failed)
          Text(
            'فشل البناء: ${job.error ?? ''}',
            key: const Key('local_failed'),
            textDirection: TextDirection.ltr,
          ),
        if (_error != null) Text(_error!, key: const Key('local_error')),
      ],
    );
  }
}

// ───────────────────────── help ─────────────────────────

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _faq = [
    (
      'إزاي أبدأ تطبيق جديد؟',
      'اضغط «+ تطبيق جديد»، اختار قالب، اكتب الاسم، حدّد المكوّنات وراجع. التطبيق بيتحفظ على حسابك، وبعدها تضغط «ابدأ البناء» من صفحته وتتابع حالة البناء.',
    ),
    (
      'إيه هي المكوّنات؟',
      'كل مكوّن ميزة جاهزة ومختبرة (سلة، دفع، حجز…). بتركّبها في تطبيقك وبتتجرّب من صفحة «المكوّنات».',
    ),
    (
      'أقدر أعدّل تطبيق بعد ما يتبني؟',
      'أيوه. من صفحة التطبيق اختار «تعديل المكوّنات» أو «إعادة التسمية».',
    ),
    (
      'إمتى أنزّل ملف الـ APK؟',
      'اضغط «ابدأ البناء» من صفحة التطبيق. البناء بياخد كام دقيقة، ولما يكتمل يظهر زر «تحميل APK» وتنزّل الملف مباشرة.',
    ),
    (
      'بياناتي محفوظة فين؟',
      'تطبيقاتك وحسابك محفوظين على السيرفر، فتلاقيهم لما تسجّل من أي جهاز. التطبيقات اللي كانت محفوظة على جهازك قبل كده بتترفع لحسابك تلقائيًا.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _PageFrame(
      title: 'المساعدة',
      subtitle: 'إجابات سريعة على أكتر الأسئلة',
      children: [
        for (final q in _faq) ...[_Faq(q.$1, q.$2), const SizedBox(height: 10)],
      ],
    );
  }
}

class _Faq extends StatefulWidget {
  const _Faq(this.q, this.a);

  final String q;
  final String a;

  @override
  State<_Faq> createState() => _FaqState();
}

class _FaqState extends State<_Faq> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => PuiCard(
    radius: 16,
    padding: const EdgeInsets.all(16),
    onTap: () => setState(() => _open = !_open),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.q,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Icon(
              _open ? Icons.expand_less : Icons.expand_more,
              color: Pui.muted,
            ),
          ],
        ),
        if (_open) ...[
          const SizedBox(height: 10),
          Text(
            widget.a,
            style: TextStyle(color: Pui.muted, fontSize: 13, height: 1.6),
          ),
        ],
      ],
    ),
  );
}

String _clock(int seconds) {
  final m = seconds ~/ 60;
  final r = seconds % 60;
  return arabicDigits(
    '${m.toString().padLeft(2, '0')}:${r.toString().padLeft(2, '0')}',
  );
}

/// Real build progress: current step, steps done of total, elapsed time and
/// a bar that is labelled as an estimate. Without data from the backend it
/// shows an indeterminate bar and says nothing more than the truth.
class BuildProgressView extends StatelessWidget {
  const BuildProgressView({super.key, required this.progress});

  final BuildProgress? progress;

  @override
  Widget build(BuildContext context) {
    const amber = Pui.warn;
    final p = progress;
    if (p != null && p.phase == 'DONE') {
      // The backend's time numbers are not reliable for finished builds,
      // so a DONE build shows only the outcome.
      return const Text(
        'اكتمل البناء',
        key: Key('build_progress'),
        style: TextStyle(
          color: Pui.accent,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const Key('build_progress'),
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(99)),
          child: SizedBox(
            height: 8,
            child: LinearProgressIndicator(
              value: p == null ? null : p.percent / 100,
              color: amber,
              backgroundColor: Pui.soft,
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (p == null)
          const Text(
            'البناء بياخد كام دقيقة. بنتابع حالته من السيرفر وهتتحدّث الصفحة لوحدها.',
            style: TextStyle(color: amber, fontSize: 12),
          )
        else ...[
          Text(
            p.stepLabel,
            key: const Key('build_step'),
            style: const TextStyle(
              color: amber,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Text(
                'الخطوة ${arabicDigits(p.stepIndex)} من ${arabicDigits(p.stepTotal)}',
                key: const Key('build_step_count'),
                style: TextStyle(color: Pui.muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                'الوقت: ${_clock(p.elapsedSeconds)}',
                key: const Key('build_elapsed'),
                style: TextStyle(color: Pui.muted, fontSize: 12),
              ),
            ],
          ),
          if (p.estimate)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                'الشريط تقدير تقريبي (${arabicDigits(p.percent)}٪)',
                key: const Key('build_estimate'),
                style: TextStyle(color: Pui.muted, fontSize: 11),
              ),
            ),
        ],
      ],
    );
  }
}

/// The wizard's components step with a live phone beside the cards (a button
/// opens it on narrow screens). The phone shows exactly what the app will
/// contain: [compositionClosure], the same set the export and the APK use.
/// Changes are applied after a short pause so a burst of taps loads once.
class _EmulatorSplit extends StatefulWidget {
  const _EmulatorSplit({
    super.key,
    required this.templateId,
    required this.selected,
    required this.picker,
    required this.features,
  });

  final List<FeatureModule> features;
  final String templateId;
  final Set<String> selected;
  final Widget picker;

  @override
  State<_EmulatorSplit> createState() => _EmulatorSplitState();
}

class _EmulatorSplitState extends State<_EmulatorSplit> {
  static const _pause = Duration(milliseconds: 700);
  Timer? _timer;
  List<String> _shown = const [];
  String _toast = '';

  List<String> _closure() {
    try {
      return compositionClosure(widget.selected);
    } on RequirementsUnresolved {
      return widget.selected.toList()..sort();
    }
  }

  @override
  void initState() {
    super.initState();
    _shown = _closure();
  }

  @override
  void didUpdateWidget(covariant _EmulatorSplit old) {
    super.didUpdateWidget(old);
    final now = _closure();
    if (now.join(',') == _shown.join(',')) {
      _timer?.cancel();
      return;
    }
    _timer?.cancel();
    _timer = Timer(_pause, () {
      if (!mounted) return;
      final added = now.where((e) => !_shown.contains(e)).toList();
      setState(() {
        _toast = added.isEmpty
            ? 'تم تحديث المعاينة'
            : 'اتضاف للمعاينة: ${added.map(_titleOfId).join('، ')}';
        _shown = now;
      });
    });
  }

  String _titleOfId(String id) {
    for (final f in widget.features) {
      if (f.id == id) return ComponentsScreen.titleOf(f);
    }
    return id;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _phone() => Column(
    children: [
      if (_toast.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            _toast,
            key: const Key('wizard.emulator.toast'),
            textAlign: TextAlign.center,
            style: TextStyle(color: Pui.muted, fontSize: 12.5),
          ),
        ),
      SizedBox(
        height: 640,
        child: EmbeddedPreviewPanel(
          key: ValueKey('wizard.emulator.${_shown.join(',')}'),
          templateId: widget.templateId,
          features: _shown,
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: widget.picker),
          const SizedBox(width: 20),
          SizedBox(width: 360, child: _phone()),
        ],
      );
    }
    return Column(
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('wizard.emulator.open'),
            icon: const Icon(Icons.phone_iphone_rounded),
            label: const Text('شوف المعاينة'),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => SizedBox(height: 700, child: _phone()),
            ),
          ),
        ),
        widget.picker,
      ],
    );
  }
}

/// Opens the device gallery and returns the chosen image for upload.
/// The store admin of [app], following the app's saved dashboard. Shared by
/// the "إدارة المتجر" button and the `/app/<id>/admin` link.
Widget storeAdminPageFor(AppProject app) => StoreAdminScreen.create(
  repository: storeAdminRepository(),
  appId: app.id,
  imagePicker: _pickGalleryImage,
  tabs: StoreAdminTab.fromSettings(app.settings['dashboard']),
);

Future<AdminPickedImage?> _pickGalleryImage() async {
  final f = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 1600,
    imageQuality: 85,
  );
  if (f == null) return null;
  return AdminPickedImage(filename: f.name, bytes: await f.readAsBytes());
}

/// The live look of the app inside the wizard: a whole phone screen drawn with
/// the colours the owner is picking, so he sees his choice on a header, a
/// banner, category tiles, product cards, a button and the bottom bar at once.
class _LookPreview extends StatelessWidget {
  const _LookPreview({
    required this.primary,
    required this.secondary,
    required this.dark,
    required this.title,
    this.card,
    this.background,
  });

  final Color primary;
  final Color secondary;
  final bool dark;
  final String title;
  final Color? card;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final bg =
        background ??
        (dark ? const Color(0xFF0B0F1C) : const Color(0xFFF6F7FB));
    final ink = dark ? const Color(0xFFEEF2FB) : const Color(0xFF111827);
    final muted = dark ? const Color(0xFF8D97B4) : const Color(0xFF6B7280);
    final surface = card ?? (dark ? const Color(0xFF151B2B) : Colors.white);
    final line = dark ? const Color(0xFF232B3F) : const Color(0xFFE7E9F2);
    final onAccent = primary.computeLuminance() > .45
        ? const Color(0xFF111827)
        : Colors.white;

    Widget cardShell({required Widget child, EdgeInsets? padding}) => Container(
      padding: padding ?? const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: line),
      ),
      child: child,
    );

    Widget productTile(String name, String price, String old) => cardShell(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 54,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  primary.withValues(alpha: 0.22),
                  secondary.withValues(alpha: 0.16),
                ],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(Icons.image_outlined, size: 18, color: primary),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: ink,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Row(
            children: [
              Text(
                price,
                style: TextStyle(
                  color: primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  old,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted,
                    fontSize: 9,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    Widget navItem(IconData icon, String label, {bool on = false}) => Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 17, color: on ? primary : muted),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: on ? FontWeight.w900 : FontWeight.w600,
              color: on ? primary : muted,
            ),
          ),
        ],
      ),
    );

    return Container(
      key: const Key('theme_preview'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF0A0E18) : const Color(0xFFEDEFF7),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          color: bg,
          height: 600,
          child: Column(
            children: [
              // status bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(
                  children: [
                    Text(
                      '9:41',
                      style: TextStyle(
                        color: ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Icon(Icons.signal_cellular_alt, size: 11, color: muted),
                    const SizedBox(width: 4),
                    Icon(Icons.wifi, size: 11, color: muted),
                    const SizedBox(width: 4),
                    Icon(Icons.battery_full, size: 11, color: muted),
                  ],
                ),
              ),
              // header
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [primary, secondary]),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(Icons.storefront, size: 14, color: onAccent),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Icon(Icons.search, size: 16, color: muted),
                    const SizedBox(width: 10),
                    Icon(Icons.notifications_none, size: 16, color: muted),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // banner
                      Container(
                        height: 112,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topRight,
                            end: Alignment.bottomLeft,
                            colors: [primary, secondary],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'تخفيضات نهاية الموسم',
                              style: TextStyle(
                                color: onAccent,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'لحد ٥٠٪ على تشكيلة الشتا',
                              style: TextStyle(
                                color: onAccent.withValues(alpha: 0.85),
                                fontSize: 9.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: onAccent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'تسوّق دلوقتي',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // category tiles
                      Row(
                        children: [
                          for (final c in ['أحذية', 'ملابس', 'شنط', 'إكسسوارات'])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: cardShell(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 22,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: primary.withValues(
                                            alpha: 0.16,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            7,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.category_outlined,
                                          size: 12,
                                          color: primary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        c,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: ink,
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            'وصل حديثًا',
                            style: TextStyle(
                              color: ink,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            'عرض الكل',
                            style: TextStyle(
                              color: primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: productTile(
                              'ساعة ذكية',
                              'ج ١٬٠٩٩',
                              'ج ١٬٤٩٩',
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: productTile(
                              'تيشيرت أوفرسايز',
                              'ج ٣٥٠',
                              'ج ٤٢٠',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: productTile('شنطة جلد', 'ج ٨٥٠', 'ج ٩٩٠'),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: productTile(
                              'كوتشي رياضي',
                              'ج ١٬٢٥٠',
                              'ج ١٬٦٠٠',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // wide action button
                      Container(
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [primary, secondary]),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'أضف للسلة',
                          style: TextStyle(
                            color: onAccent,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // bottom bar
              Container(
                height: 54,
                decoration: BoxDecoration(
                  color: surface,
                  border: Border(top: BorderSide(color: line)),
                ),
                child: Row(
                  children: [
                    navItem(Icons.home_rounded, 'الرئيسية', on: true),
                    navItem(Icons.grid_view_rounded, 'الأقسام'),
                    navItem(Icons.shopping_bag_outlined, 'السلة'),
                    navItem(Icons.person_outline, 'حسابي'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// An address that opens this app's page (or its store admin) from any
/// browser after signing in. Tapping copies it.
class _AppLinkRow extends StatelessWidget {
  const _AppLinkRow({
    required this.label,
    required this.url,
    required this.linkKey,
  });

  final String label;
  final String url;
  final Key linkKey;

  @override
  Widget build(BuildContext context) {
    return InkWell(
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
            const Icon(Icons.copy_rounded, size: 14, color: Pui.muted),
            const SizedBox(width: 6),
            Text('$label ', style: TextStyle(color: Pui.muted, fontSize: 12)),
            Expanded(
              child: Text(
                url,
                textDirection: TextDirection.ltr,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Pui.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
