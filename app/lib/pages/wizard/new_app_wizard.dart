import 'package:app_core/app_core.dart' hide AppIcon;

import '../../platform_flags.dart';

import 'dart:ui' as ui;

import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../../apps_store.dart';
import '../../components_screen.dart';
import '../../component_requires.dart';
import '../../shell/embed_route.dart';
import '../../ui/pui.dart';
import '../../ui/build_stages.dart';
import '../../ui/busy_overlay.dart';
import '../account_page.dart';
import '../details_page.dart';
import '../../ui/app_icon.dart';
import '../../ui/dash/count.dart';
import '../../ui/dash/dash_nav.dart';
import '../../ui/dash/shell.dart';
import '../labels.dart';
import '../../template_art.dart';
import '../page_frame.dart';
import '../preview_widgets.dart';
import '../templates_page.dart';
import 'component_picker.dart';
import 'custom_color_dialog.dart';

/// The stages the create request runs through, in order.
///
/// This is the single field the waiting screen is built on. When the server
/// starts sending its own stage list with per-stage timings from its history
/// of builds, that list replaces this one and nothing in the UI changes: the
/// view takes stages, marks the one running and shows a countdown only when
/// the server sent estimates. Until then the screen shows the stage names and
/// the real elapsed time, and no percentage it cannot back.
const List<StageEntry> createStages = [
  StageEntry('بنجهّز إعدادات التطبيق'),
  StageEntry('نجهّز الميزات التي اخترتها'),
  StageEntry('بنسجّل التطبيق على حسابك'),
];

class NewAppWizard extends StatefulWidget {
  const NewAppWizard({
    super.key,
    required this.features,
    required this.store,
    this.initial,
    this.initialComponents,
    this.initialStep,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final AppTemplate? initial;

  /// Features to start with when the app is copied from another one; null
  /// means the template's own list.
  final List<String>? initialComponents;

  /// The step to open on; null starts at the template step, or at the features
  /// step when a template was already chosen.
  final int? initialStep;

  @override
  State<NewAppWizard> createState() => _NewAppWizardState();
}

class _NewAppWizardState extends State<NewAppWizard> {
  late int _step = widget.initialStep ?? (widget.initial == null ? 0 : 1);
  late AppTemplate? _template = widget.initial;
  late final TextEditingController _pkg = TextEditingController();
  late final TextEditingController _name = TextEditingController(
    text: widget.initial == null ? '' : '',
  );
  late final Set<String> _components = {
    ...?(widget.initialComponents ?? widget.initial?.components),
  };
  String? _error;
  String? _iconUrl;
  bool _uploadingIcon = false;
  bool _advancedOpen = false;
  bool _lookOpen = false;
  String _font = '';
  /// The app's own money and language. Preselected to the platform default
  /// (EGP, Egyptian Arabic) so a new app says what it is instead of leaving
  /// the reader to guess, and so the wizard's preview shows the same money
  /// the build will.
  String _currency = AppCurrency.egp.code;
  String _language = AppLanguage.arabicEgypt.code;
  String _radius = '';

  /// Picks a square image of at least 512px, uploads it, and keeps the URL to
  /// save on the app once it exists.
  Future<void> _pickIcon() async {
    if (_uploadingIcon) return;
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.length > 5 * 1024 * 1024) {
      setState(() => _error = 'الأيقونة أكبر من 5 ميجا. اختار صورة أصغر.');
      return;
    }
    int width;
    int height;
    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      width = frame.image.width;
      height = frame.image.height;
    } catch (_) {
      setState(() => _error = 'هذا الملف ليس صورة يمكن قراءتها.');
      return;
    }
    if (width != height) {
      setState(() => _error = 'الأيقونة لازم تكون مربعة (العرض = الطول).');
      return;
    }
    if (width < 512) {
      setState(() => _error = 'الأيقونة لازم تكون 512 بكسل أو أكبر.');
      return;
    }
    setState(() {
      _uploadingIcon = true;
      _error = null;
    });
    try {
      final url = await widget.store.uploadIcon(bytes, filename: picked.name);
      if (!mounted) return;
      setState(() => _iconUrl = url);
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _uploadingIcon = false);
    }
  }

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
  static const _steps = wizardSteps;

  @override
  void dispose() {
    _name.dispose();
    _pkg.dispose();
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

  /// What the create is doing right now, in the owner's words: signing the app
  /// onto the account, then seeding its content. Null before the press.
  String? _phase;

  Future<void> _next() async {
    if (_step == 0 && _template == null) {
      setState(() => _error = 'اختار قالب الأول');
      return;
    }
    if (_step == 2 && _name.text.trim().length < 2) {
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
      final pkgError = _packageIdError;
      if (pkgError != null) {
        setState(() => _error = pkgError);
        return;
      }
      // A double tap or a repeated submit must create one app only.
      if (_created || _creating) return;
      setState(() {
        _creating = true;
        _error = null;
        _phase = 'بنسجّل التطبيق على حسابك';
      });
      final AppProject app;
      try {
        app = await widget.store.create(
          name: _name.text,
          packageId: _pkg.text.trim(),
          onPhase: (p) {
            if (mounted) setState(() => _phase = p);
          },
          template: _template!,
          // A hidden feature never reaches a new app (platform_flags.dart).
          components: _components
              .where((c) => darkModeEnabled || c != 'theme_mode')
              .where((c) => adminFeatureEnabled || c != 'admin')
              .toList(),
          theme: {
            'themeMode': (darkModeEnabled && _dark) ? 'dark' : 'light',
            'primaryColor': ?_primaryHex,
            'secondaryColor': ?_secondaryHex,
            'cardColor': ?_cardHex,
            'backgroundColor': ?_backgroundHex,
            if (_font.isNotEmpty) 'fontFamily': _font,
            if (_radius.isNotEmpty) 'radiusScale': _radius,
            'currency': _currency,
            'language': _language,
          },
        );
        if (_iconUrl != null) {
          // The icon is uploaded before the app exists; it is saved on the new
          // app right after creation.
          try {
            await widget.store.setIcon(app.id, _iconUrl);
          } catch (_) {
            // The app exists either way; the icon can be added later.
          }
        }
      } on AppsFailure catch (e) {
        if (!mounted) return;
        setState(() {
          _creating = false;
          _phase = null;
          _error = e.message;
        });
        return;
      } catch (_) {
        // Anything else must not leave the button disabled with no word:
        // that is exactly how it looked when the request never answered.
        if (!mounted) return;
        setState(() {
          _creating = false;
          _phase = null;
          _error = 'حدثت مشكلة أثناء إنشاء التطبيق، جرّب مجددًا.';
        });
        return;
      }
      _created = true;
      if (!mounted) return;
      setState(() => _phase = null);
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
  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    // The dashboard's own shell from here on; below this width the sidebar is
    // gone and the bar keeps one line, so the wizard still fits a phone.
    final width = MediaQuery.sizeOf(context).width;
    final phone = width < 900;
    // The five labelled steps and both actions need about 1070 of content,
    // which is 1314 on screen once the sidebar is there; below that the bar
    // keeps one line and the actions go to the bottom.
    final compact = width < 1320;
    final isReview = _step == _steps.length - 1;
    Widget shell(String name) {
      // The platform's approved content width: on a wide screen the step's
      // body stops at 1200 and centres, it does not stretch to the window.
      Widget capped(Widget w) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: w,
        ),
      );
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_step == 1 && !compact)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'المختار: ${dashDigits('${_components.length}')}',
                key: const Key('wizard-selected-count'),
                style: t.p(11.5, FontWeight.w500, t.muted),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(_error!, style: t.p(12, FontWeight.w500, t.accent)),
            ),
          _body(),
        ],
      );
      return DashShell(
        name: name,
        crumbs: const ['تطبيقاتي', 'تطبيق جديد'],
        active: 'apps',
        store: widget.store,
        // Leaving the wizard is a real choice: the rail goes where it says,
        // and the create is guarded on the page itself.
        onHome: () => dashGoHome(context),
        onApps: () => dashGoApps(context),
        onAccount: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                AccountPage(store: widget.store, features: widget.features),
          ),
        ),
        pad: phone
            ? const EdgeInsets.fromLTRB(20, 20, 20, 24)
            : const EdgeInsets.fromLTRB(40, 34, 40, 40),
        scroll: !compact,
        // The step's content sits in the middle of the space under the bar, so
        // a short step (the identity one) has no dead space at the bottom.
        centerContent: !compact,
        header: _WizardHeader(
          t,
          step: _step,
          total: _steps.length,
          current: _steps[_step],
          label: _creating
              ? 'بننشئ التطبيق…'
              : _step == _steps.length - 1
              ? 'إنشاء التطبيق'
              : 'التالي — ${_steps[_step + 1]}',
          selected: _components.length,
          narrow: compact || isReview,
          onBack: _back,
          onNext: _creating ? null : _next,
        ),
        child: isReview
            ? _reviewPage(t, body)
            : compact
            ? Column(
                children: [
                  // A gap above and below the step: the last field clears the
                  // action bar instead of being cut by it, and a short step
                  // centres in the room that is left rather than hugging the top.
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        const gap = 24.0;
                        final room = (box.maxHeight - gap * 2).clamp(
                          0.0,
                          double.infinity,
                        );
                        return Scrollbar(
                          // A visible bar: at a laptop height the step scrolls,
                          // and without it the last field looked like the end of
                          // the page instead of something below the fold.
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            primary: true,
                            padding: const EdgeInsets.symmetric(vertical: gap),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: room),
                              child: Center(child: capped(body)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  _WizardActions(
                    t,
                    label: _creating
                        ? 'بننشئ التطبيق…'
                        : _step == _steps.length - 1
                        ? 'إنشاء التطبيق'
                        : 'التالي',
                    onBack: _back,
                    onNext: _creating ? null : _next,
                  ),
                ],
              )
            : capped(body),
      );
    }

    // The whole page goes busy while the app is being created: a minute of a
    // dead button read as a hang, a minute of this reads as a wait. Leaving is
    // blocked on purpose: dropping back to the form mid-create is what made
    // the same app appear twice.
    Widget withBusy(Widget page) => PopScope(
      canPop: !_creating,
      child: Stack(
        children: [
          page,
          if (_creating)
            BusyOverlay(
              title: _phase == null
                  ? 'جاري إنشاء تطبيقك، برجاء الانتظار'
                  : '$_phase…',
              hint: 'عند انتهائه تُفتح صفحة التطبيق فورًا.',
              stages: createStages,
            ),
        ],
      ),
    );

    if (auth == null) return withBusy(shell(''));
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        return withBusy(shell(name));
      },
    );
  }

  /// The review is the last step and its content is short: the cards sit in
  /// the middle of the space the screen gives them and the two actions follow
  /// them directly. The page ends where the content ends, instead of
  /// stretching to the bottom with the buttons pinned to the edge.
  Widget _reviewPage(Dash t, Widget body) {
    final actions = Row(
      children: [
        Expanded(
          flex: 2,
          child: DashPrimaryButton(
            t,
            label: _creating ? 'بننشئ التطبيق…' : 'إنشاء التطبيق',
            onTap: _creating ? () {} : _next,
            enabled: !_creating,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: DashGhostButton(t, label: 'رجوع', onTap: _back)),
      ],
    );
    return LayoutBuilder(
      builder: (context, _) => SingleChildScrollView(
        child: ConstrainedBox(
          // No minimum height: a short step used to stretch to the window and
          // read as a half-empty page. The page now ends with its content.
          constraints: const BoxConstraints(),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [body, const SizedBox(height: 18), actions],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body() {
    switch (_step) {
      case 0:
        return TemplateStep(
          selected: _template,
          onPick: _pick,
          onContinue: _next,
        );
      case 1:
        final picker = PuiCard(
          radius: 2,
          padding: const EdgeInsets.all(18),
          child: ComponentPicker(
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
        return EmulatorSplit(
          key: const Key('wizard.emulator.split'),
          templateId: _template!.id,
          selected: _components,
          picker: picker,
          features: widget.features,
        );
      case 2:
        // التخصيص: the look and the identity on one page, the phone beside
        // the form instead of above it.
        return _colorsStep(after: _nameStep());
      default:
        return _reviewStep();
    }
  }

  /// The review: four small cards, each with its own «تعديل» that walks back
  /// to the step it came from, and the phone beside them instead of a column
  /// of plain text.
  Widget _reviewStep() {
    final t = _template!;
    final art = templateArt[t.id];
    final cards = <Widget>[
        _reviewCard(
          id: 'template',
          icon: Icons.grid_view_rounded,
          title: 'القالب',
          summary:
              '${t.title} · ${dashDigits(t.screens.toString())} شاشة تقريبًا',
          onEdit: () => setState(() => _step = 0),
          body: Row(
            children: [
              if (art != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: Image.asset(
                    art,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                )
              else
                Container(width: 64, height: 64, color: Pui.surface2),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  t.blurb,
                  style: TextStyle(
                    color: Pui.muted,
                    fontSize: 11.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        _reviewCard(
          id: 'identity',
          icon: Icons.badge_outlined,
          title: 'الهوية',
          summary: _name.text.trim().isEmpty ? 'من غير اسم' : _name.text.trim(),
          onEdit: () => setState(() => _step = 2),
          body: Row(
            children: [
              AppIcon(
                name: _name.text.trim(),
                iconUrl: _iconUrl,
                size: 44,
                square: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _name.text.trim().isEmpty
                      ? 'لا يوجد اسم للتطبيق بعد'
                      : _name.text.trim(),
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        _reviewCard(
          id: 'features',
          icon: Icons.widgets_outlined,
          title: 'المميزات',
          summary: dashCount(_components.length, dashFeatures),
          onEdit: () => setState(() => _step = 1),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_autoAdded.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'أضفنا تلقائيًا لأنها لازمة لمكوّنات اخترتها: '
                    '${_autoAdded.map(_titleOf).join('، ')}',
                    style: TextStyle(
                      color: Pui.muted,
                      fontSize: 11.5,
                      height: 1.5,
                    ),
                  ),
                ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final id in _components)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Pui.surface2,
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(color: Pui.line),
                      ),
                      child: Text(
                        _titleOf(id),
                        style: TextStyle(
                          color: Pui.ink,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        _reviewCard(
          id: 'look',
          icon: Icons.palette_outlined,
          title: 'الشكل',
          summary: '$_colorLabel · $_fontLabel · $_radiusLabel',
          onEdit: () => setState(() => _step = 2),
        ),
    ];

    // The review is data only: the app's look was decided in the design step,
    // so the phone and the palette do not stand here again.
        // On a wide screen the cards fill the page in two columns instead of one
    // narrow strip with empty space on both sides.
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < 860) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                cards[i],
              ],
            ],
          );
        }
        const gap = 12.0;
        final w = (c.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: w, child: card),
          ],
        );
      },
    );
  }

  /// One review section: a small icon, a title, a one-line summary and the
  /// «تعديل» that takes the owner back to the step it came from.
  Widget _reviewCard({
    required String id,
    required IconData icon,
    required String title,
    required String summary,
    required VoidCallback onEdit,
    Widget? body,
  }) {
    return PuiCard(
      key: Key('review_$id'),
      radius: 2,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Pui.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                key: Key('review_$id.edit'),
                onPressed: onEdit,
                child: const Text('تعديل'),
              ),
            ],
          ),
          Text(summary, style: TextStyle(color: Pui.muted, fontSize: 12)),
          if (body != null) ...[const SizedBox(height: 8), body],
        ],
      ),
    );
  }

  /// One compact chip in the look card.
  Widget _lookChip(
    String label, {
    required bool chosen,
    required VoidCallback onTap,
    String? family,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: chosen ? Pui.accentSoft : Pui.surface2,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: chosen ? Pui.primary : Pui.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: family,
            color: chosen ? Pui.primary : Pui.ink,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  /// The identity card. The icon is the hero on a pastel block with the
  /// name sitting under it exactly as it will sit on the phone, the name is
  /// the first field, the icon upload is one secondary line, and the package
  /// id is folded away under «متقدم». One accent, everything else neutral.
  Widget _nameStep() {
    final name = _name.text.trim();
    return PuiCard(
      key: const Key('wizard.identity.card'),
      radius: 2,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22),
            decoration: BoxDecoration(
              color: Pui.accentSoft,
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                AppIcon(
                  name: name,
                  iconUrl: _iconUrl,
                  size: 76,
                  square: true,
                  color: _colorOf(_primaryHex) ?? Pui.primary,
                  placeholderIcon: _template == null
                      ? Icons.apps_rounded
                      : templateIcon(_template!.id),
                ),
                // The name under the icon only once there is one: the field
                // below already says «اسم تطبيقك», and saying it twice read as
                // two different things.
                if (name.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      name,
                      key: const Key('wizard.name.preview'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Pui.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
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
            'الاسم الذي سيظهر تحت الأيقونة على الموبايل',
            style: TextStyle(color: Pui.muted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('wizard.name.field'),
            // The theme leaves the caret its default teal; the dashboard's
            // caret is ink.
            cursorColor: Pui.ink,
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
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),
              filled: true,
              fillColor: Pui.surface2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: BorderSide(color: Pui.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: BorderSide(color: Pui.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: const BorderSide(color: Pui.accent, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'حرفان على الأقل. يمكنك تغييره لاحقًا من صفحة التطبيق.',
            style: TextStyle(color: Pui.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          // The icon is a secondary line, never a block above the name.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Pui.surface2,
              borderRadius: BorderRadius.circular(2),
              border: Border.all(color: Pui.line),
            ),
            child: Row(
              children: [
                Icon(Icons.image_outlined, size: 18, color: Pui.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _iconUrl == null
                        ? 'أيقونة التطبيق: اختيارية، مربعة 512×512 لحد 5 ميجا'
                        : 'أيقونة التطبيق اترفعت',
                    maxLines: 2,
                    style: TextStyle(color: Pui.muted, fontSize: 12),
                  ),
                ),
                TextButton(
                  key: const Key('wizard.icon.pick'),
                  onPressed: _uploadingIcon ? null : _pickIcon,
                  child: Text(
                    _uploadingIcon
                        ? 'بنرفع…'
                        : _iconUrl == null
                        ? 'ارفع أيقونة'
                        : 'غيّرها',
                  ),
                ),
                if (_iconUrl != null)
                  IconButton(
                    key: const Key('wizard.icon.clear'),
                    tooltip: 'احذف الأيقونة',
                    onPressed: () => setState(() => _iconUrl = null),
                    icon: Icon(Icons.close, size: 16, color: Pui.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _advancedSection(),
        ],
      ),
    );
  }

  /// The package id, folded away: most owners never touch it.
  Widget _advancedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          key: const Key('wizard.advanced.toggle'),
          onTap: () => setState(() => _advancedOpen = !_advancedOpen),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  _advancedOpen ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                  color: Pui.muted,
                ),
                const SizedBox(width: 6),
                Text(
                  'متقدم',
                  style: TextStyle(
                    color: Pui.muted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _advancedOpen ? '' : 'معرّف التطبيق (اختياري)',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Pui.muted, fontSize: 11.5),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_advancedOpen) ...[
          const SizedBox(height: 6),
          Text(
            'معرّف التطبيق (اختياري)',
            style: TextStyle(
              color: Pui.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'هذا ما يُكتب في المتاجر وفي كود التطبيق. إذا تركته فارغًا، نكوّنه من اسم التطبيق.',
            style: TextStyle(color: Pui.muted, fontSize: 12),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('wizard.packageId.field'),
            cursorColor: Pui.ink,
            controller: _pkg,
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: Pui.ink,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              hintText: 'com.nourstore.app',
              hintStyle: TextStyle(
                color: Pui.muted,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              filled: true,
              fillColor: Pui.surface2,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: BorderSide(color: Pui.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: BorderSide(color: Pui.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(2),
                borderSide: const BorderSide(color: Pui.accent, width: 1.6),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'حروف إنجليزي صغيرة وأرقام ونقط، جزأين على الأقل.',
            style: TextStyle(color: Pui.muted, fontSize: 11.5),
          ),
        ],
      ],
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
  /// The families the generated app can be built with (the same four the
  /// build screen used to offer, moved here so the design step owns them).
  static const _wizardFonts = <(String, String, String)>[
    ('plex', 'IBM Plex', 'IBMPlexSansArabic'),
    ('alexandria', 'Alexandria', 'Alexandria'),
    ('cairo', 'Cairo', 'Cairo'),
    ('noto', 'Noto', 'NotoSansArabic'),
  ];

  /// Corner choices, as the scale the generated app multiplies its radii by.
  static const _wizardRadii = <(String, String)>[
    ('0.6', 'حاد'),
    ('1', 'عادي'),
    ('1.6', 'دائري'),
  ];

  /// The four palettes owners ask for most. «أزرق» carries its own blue: the
  /// restaurant template's accent is near-black, so a preset that stored no
  /// colour painted the icon and the banner black while the chip said «أزرق».
  static const _presets = <(String, String, bool, String?, String?)>[
    ('أزرق', 'أزرق', false, '#2457E6', '#3B82F6'),
    ('بنفسجي', 'بنفسجي', false, '#7C3AED', '#A855F7'),
    ('أخضر', 'أخضر', false, '#16A34A', '#22C55E'),
    ('برتقالي', 'برتقالي', false, '#F59E0B', '#E11D48'),
  ];

  /// The package id the owner typed, checked the way Android reads it: two or
  /// more lowercase segments, each starting with a letter. Empty is fine - the
  /// export derives one from the app's name then.
  static final _packageIdPattern = RegExp(
    r'^[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+$',
  );

  String? get _packageIdError {
    final value = _pkg.text.trim();
    if (value.isEmpty) return null;
    if (!_packageIdPattern.hasMatch(value)) {
      return 'معرّف التطبيق لازم يكون زي com.nourstore.app: حروف إنجليزي صغيرة وأرقام ونقط، جزأين على الأقل.';
    }
    if (value.contains('banna')) {
      return 'المعرّف مايحتويش على اسم المنصة.';
    }
    return null;
  }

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

  /// The chosen colour's name, the way the review says it: the preset's own
  /// name when it is one of them, the hex the owner picked otherwise, and the
  /// template's own colour before any choice. No swatches on the review.
  String get _colorLabel {
    final hex = _primaryHex;
    if (hex == null) return 'افتراضي القالب';
    for (final preset in _presets) {
      final presetHex = preset.$4;
      if (presetHex != null && presetHex.toUpperCase() == hex.toUpperCase()) {
        return preset.$1;
      }
    }
    return hex.toUpperCase();
  }

  /// The chosen font's own name, the way the review says it.
  String get _fontLabel {
    final id = _font.isEmpty ? 'plex' : _font;
    for (final f in _wizardFonts) {
      if (f.$1 == id) return f.$2;
    }
    return _wizardFonts.first.$2;
  }

  /// The chosen corner scale, the way the review says it.
  String get _radiusLabel {
    final id = _radius.isEmpty ? '1' : _radius;
    for (final r in _wizardRadii) {
      if (r.$1 == id) return r.$2;
    }
    return _wizardRadii.first.$2;
  }

  /// The chosen corner scale, as the factor the preview multiplies its radii
  /// by.
  double get _radiusValue {
    final id = _radius.isEmpty ? '1' : _radius;
    return double.tryParse(id) ?? 1;
  }

  /// The font family name the app itself will use.
  String get _fontFamily {
    final id = _font.isEmpty ? 'plex' : _font;
    for (final f in _wizardFonts) {
      if (f.$1 == id) return f.$3;
    }
    return _wizardFonts.first.$3;
  }

  void _resetLook() => setState(() {
    _dark = false;
    _primaryHex = null;
    _secondaryHex = null;
    _cardHex = null;
    _backgroundHex = null;
  });

  Widget _colorsStep({Widget? after}) {
    Widget presetChip(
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
        borderRadius: BorderRadius.circular(2),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: on ? Pui.accentSoft : Pui.surface2,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: on ? Pui.primary : Pui.line),
          ),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [p, sec]),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (on) Icon(Icons.check, size: 14, color: Pui.primary),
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
      String prefix, {
      bool custom = false,
    }) {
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
              if (custom)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8, bottom: 8),
                  child: InkWell(
                    key: const Key('primary_custom'),
                    onTap: () async {
                      final picked = await showCustomColorDialog(
                        context,
                        initial: value,
                      );
                      if (picked == null) return;
                      onPick(picked);
                    },
                    borderRadius: BorderRadius.circular(99),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const SweepGradient(
                          colors: [
                            Color(0xFFEF4444),
                            Color(0xFFF59E0B),
                            Color(0xFF22C55E),
                            Color(0xFF06B6D4),
                            Color(0xFF6366F1),
                            Color(0xFFEC4899),
                            Color(0xFFEF4444),
                          ],
                        ),
                        border: Border.all(
                          color: value != null && !_swatches.contains(value)
                              ? Pui.ink
                              : Pui.line,
                          width: value != null && !_swatches.contains(value)
                              ? 2.4
                              : 1,
                        ),
                      ),
                      child: const Icon(
                        Icons.colorize,
                        size: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    final card = PuiCard(
      radius: 2,
      padding: const EdgeInsets.all(16),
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
          const SizedBox(height: 4),
          // One compact row of looks, not a shelf of colours: the identity is
          // the subject of this step, the palette is a setting.
          Row(
            key: const Key('look_presets'),
            children: [
              for (var i = 0; i < _presets.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: i == 0 ? 0 : 6),
                    child: presetChip(
                      _presets[i].$1,
                      _presets[i].$2,
                      _presets[i].$3,
                      _presets[i].$4,
                      _presets[i].$5,
                      i,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Text(
                'الخط',
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final f in _wizardFonts)
                _lookChip(
                  f.$2,
                  chosen: (_font.isEmpty ? 'plex' : _font) == f.$1,
                  family: f.$3,
                  onTap: () => setState(() => _font = f.$1),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Text(
                'الزوايا',
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final r in _wizardRadii)
                _lookChip(
                  r.$2,
                  chosen: (_radius.isEmpty ? '1' : _radius) == r.$1,
                  onTap: () => setState(() => _radius = r.$1),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Text(
                'العملة',
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final c in AppCurrency.selectable)
                _lookChip(
                  '${c.symbol}  ${c.code}',
                  chosen: _currency == c.code,
                  onTap: () => setState(() => _currency = c.code),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 6,
            children: [
              Text(
                'اللغة',
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              for (final l in AppLanguage.values)
                if (l == AppLanguage.english)
                  _lookChip(
                    'English · قريبًا',
                    chosen: false,
                    onTap: () {},
                  )
                else
                  _lookChip(
                    l.label,
                    chosen: _language == l.code,
                    onTap: () => setState(() => _language = l.code),
                  ),
            ],
          ),
          const SizedBox(height: 2),
          InkWell(
            key: const Key('look_advanced_toggle'),
            onTap: () => setState(() => _lookOpen = !_lookOpen),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    _lookOpen ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                    color: Pui.muted,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'متقدم: ألوان مخصصة',
                    style: TextStyle(
                      color: Pui.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_lookOpen) ...[
            swatchBlock(
              'اللون الأساسي',
              'الأزرار والعناوين والأشرطة. يمكنك اختيار لون مخصص من عجلة الألوان.',
              _primaryHex,
              (v) => setState(() {
                _primaryHex = v;
                // One pick gives a matching pair: the secondary follows the
                // primary unless the owner already chose one himself.
                if (v != null) _secondaryHex ??= shadeOf(v, -0.14);
              }),
              'primary',
              custom: true,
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
        ],
      ),
    );
    final preview = DefaultTextStyle.merge(
      style: TextStyle(fontFamily: _fontFamily),
      child: LookPreview(
        primary: _colorOf(_primaryHex) ?? _defaultPrimary,
        secondary:
            _colorOf(_secondaryHex) ?? _colorOf(_primaryHex) ?? _defaultPrimary,
        dark: _dark,
        card: _colorOf(_cardHex),
        background: _colorOf(_backgroundHex),
        title: _name.text.trim().isEmpty ? 'تطبيقك' : _name.text.trim(),
        fontFamily: _fontFamily,
        radiusScale: _radiusValue,
      ),
    );
    final previewCard = PuiCard(
      key: const Key('look_preview_card'),
      radius: 2,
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
        if (box.maxWidth < 860) {
          return Narrow(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                if (after != null) ...[const SizedBox(height: 14), after],
                const SizedBox(height: 14),
                previewCard,
              ],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                // A capped column instead of a stretched one: on a wide window
                // the form used to spread out with dead space on its side
                // while the phone stayed small.
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      card,
                      if (after != null) ...[const SizedBox(height: 16), after],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(width: 430, child: previewCard),
          ],
        );
      },
    );
  }
}
// ───────────────────────── help ─────────────────────────

/// The wizard's own bar under the top bar: the five steps and the two
/// actions on a wide screen, one line of where the person is on a phone
/// (where the actions move to a pinned bar at the bottom instead).
class _WizardHeader extends StatelessWidget {
  const _WizardHeader(
    this.t, {
    required this.step,
    required this.total,
    required this.current,
    required this.label,
    required this.selected,
    required this.narrow,
    required this.onBack,
    required this.onNext,
  });

  final Dash t;
  final int step;
  final int total;
  final String current;
  final String label;
  final int selected;
  final bool narrow;
  final VoidCallback onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('wizard-bottom-bar'),
    height: narrow ? 52 : 64,
    padding: EdgeInsets.symmetric(horizontal: narrow ? 20 : 40),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: t.line)),
    ),
    child: narrow ? _compact() : _wide(),
  );

  Widget _compact() => Row(
    children: [
      Expanded(
        child: Text(
          'الخطوة ${dashDigits('${step + 1}')} من ${dashDigits('$total')} · $current',
          // Two lines instead of an ellipsis: on a 390px phone the line needs
          // the second one, and "الخطوة ٢ من ٥ · الفيتش…" reads as broken.
          maxLines: 2,
          softWrap: true,
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
      ),
      if (step == 1)
        Text(
          'المختار: ${dashDigits('$selected')}',
          key: const Key('wizard-selected-count'),
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
    ],
  );

  Widget _wide() => Row(
    children: [
      DashStepBar(t, current: step),
      const Spacer(),
      DashGhostButton(t, label: 'رجوع', onTap: onBack),
      const SizedBox(width: 12),
      DashPrimaryButton(
        t,
        label: label,
        onTap: onNext ?? () {},
        enabled: onNext != null,
      ),
    ],
  );
}

/// The phone's pinned action bar: it sits under the scrolling body, so
/// «التالي» never scrolls away and never rides the keyboard.
class _WizardActions extends StatelessWidget {
  const _WizardActions(
    this.t, {
    required this.label,
    required this.onBack,
    required this.onNext,
  });

  final Dash t;
  final String label;
  final VoidCallback onBack;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
    decoration: BoxDecoration(
      color: t.bg,
      border: Border(top: BorderSide(color: t.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: DashGhostButton(t, label: 'رجوع', onTap: onBack),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: DashPrimaryButton(
            t,
            label: label,
            onTap: onNext ?? () {},
            enabled: onNext != null,
          ),
        ),
      ],
    ),
  );
}
