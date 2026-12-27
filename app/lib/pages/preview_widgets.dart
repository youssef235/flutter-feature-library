import 'dart:async';

import 'package:app_core/app_core.dart';

import '../ui/pui.dart';
import '../ui/dash/site_page.dart';

import 'package:material_ui/material_ui.dart';

import 'package:feature_admin/feature_admin.dart';
import 'package:image_picker/image_picker.dart';

import '../apps_api.dart';
import '../site_api.dart';
import '../apps_store.dart';
import '../component_requires.dart';
import '../composition_closure.dart';
import '../preview_session.dart';
import '../components_screen.dart';
import '../shell/inline_preview.dart';
import 'labels.dart';

/// How long a build has been running, in words: the screen says "شغال من
/// ١٢ دقيقة" instead of a clock nobody asked for, and says "أقل من دقيقة" for
/// the first minute rather than "٠".
String _sinceLabel(int seconds) {
  if (seconds < 60) return 'أقل من دقيقة';
  final m = seconds ~/ 60;
  final word = (m >= 3 && m <= 10) ? 'دقايق' : 'دقيقة';
  return '${arabicIndicDigits('$m')} $word';
}

/// The build's stages, one row each, in the order the server sent them. The
/// stage that is running is marked, and every row carries its own state word,
/// so "ملغي" never reads as "فشل".
class _BuildStages extends StatelessWidget {
  const _BuildStages({required this.stages});

  final List<BuildStage> stages;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('build_stages'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < stages.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == stages.length - 1 ? 0 : 6),
            child: Row(
              children: [
                _StageDot(status: stages[i].status),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    stages[i].title,
                    key: Key('build_stage_${stages[i].key}'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: stages[i].status == StageStatus.running
                          ? FontWeight.w800
                          : FontWeight.w600,
                      color: stages[i].status == StageStatus.pending
                          ? Pui.muted
                          : Pui.ink,
                    ),
                  ),
                ),
                Text(
                  stages[i].status.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: switch (stages[i].status) {
                      StageStatus.done => Pui.accent,
                      StageStatus.running => Pui.warn,
                      StageStatus.failed => Pui.danger,
                      StageStatus.canceled => Pui.muted,
                      StageStatus.pending => Pui.muted,
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StageDot extends StatelessWidget {
  const _StageDot({required this.status});

  final StageStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      StageStatus.done => Pui.accent,
      StageStatus.running => Pui.warn,
      StageStatus.failed => Pui.danger,
      StageStatus.canceled => Pui.muted,
      StageStatus.pending => Pui.line,
    };
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: status == StageStatus.pending ? Colors.transparent : color,
        border: Border.all(color: color, width: 2),
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Real build progress: current step, steps done of total, elapsed time and
/// a bar that is labelled as an estimate. Without data from the backend it
/// shows an indeterminate bar and says nothing more than the truth.
class BuildProgressView extends StatelessWidget {
  const BuildProgressView({
    super.key,
    required this.progress,
    this.stages = const [],
    this.startedAt,
    this.logLine,
    this.stale = false,
  });

  final BuildProgress? progress;

  /// The build's stages, in order, as the server reports them. Empty when the
  /// server does not send them: the screen then shows the overall state only,
  /// and never invents a step.
  final List<BuildStage> stages;

  /// When the server accepted the build. Used for the running time when the
  /// server sends no progress, so the wait shown is the real one.
  final DateTime? startedAt;

  /// The newest line of the build's log, straight from the server. Null when
  /// there is none yet: the screen then says nothing about the log.
  final String? logLine;

  /// True when the server could not be asked about this build for several
  /// polls in a row. The screen then says it cannot read the state instead of
  /// running a clock: a build nobody can read is not a build that is going.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    const amber = Pui.warn;
    final p = progress;
    if (stale) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        key: const Key('build_progress'),
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(99)),
            child: const SizedBox(
              height: 8,
              child: LinearProgressIndicator(
                value: null,
                color: amber,
                backgroundColor: Pui.soft,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'تعذّر قراءة حالة البناء. نعيد المحاولة…',
            key: Key('build_elapsed'),
            style: TextStyle(
              color: amber,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }
    // The wait the screen shows: the server's own elapsed count when it sends
    // one, else the time since the build was accepted. Never a percentage
    // worked out here.
    final elapsed =
        p?.elapsedSeconds ??
        (startedAt == null
            ? null
            : DateTime.now().difference(startedAt!).inSeconds);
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
        if (stages.isNotEmpty) ...[
          _BuildStages(stages: stages),
          const SizedBox(height: 12),
        ],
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
          Text(
            elapsed == null
                ? 'نقرأ حالة البناء من السيرفر، والصفحة تتحدّث تلقائيًا.'
                : 'البناء شغال من ${_sinceLabel(elapsed)}',
            key: const Key('build_elapsed'),
            style: const TextStyle(
              color: amber,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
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
                'الخطوة ${arabicIndicDigits(p.stepIndex)} من ${arabicIndicDigits(p.stepTotal)}',
                key: const Key('build_step_count'),
                style: TextStyle(color: Pui.muted, fontSize: 12),
              ),
              const Spacer(),
              Text(
                'البناء شغال من ${_sinceLabel(p.elapsedSeconds)}',
                key: const Key('build_elapsed'),
                style: TextStyle(color: Pui.muted, fontSize: 12),
              ),
            ],
          ),
          if (p.estimate)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                'هذا الشريط تقديري، وليس نسبة دقيقة',
                key: const Key('build_estimate'),
                style: TextStyle(color: Pui.muted, fontSize: 11.5),
              ),
            ),
        ],
        if (logLine != null) ...[
          const SizedBox(height: 10),
          Text(
            'آخر سطر في لوج البناء',
            style: TextStyle(color: Pui.muted, fontSize: 11.5),
          ),
          const SizedBox(height: 3),
          Text(
            logLine!,
            key: const Key('build_log_tail'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.left,
            style: TextStyle(color: Pui.ink, fontSize: 11.5, height: 1.5),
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
class EmulatorSplit extends StatefulWidget {
  const EmulatorSplit({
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
  State<EmulatorSplit> createState() => EmulatorSplitState();
}

class EmulatorSplitState extends State<EmulatorSplit> {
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
  void didUpdateWidget(covariant EmulatorSplit oldWidget) {
    super.didUpdateWidget(oldWidget);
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
            label: const Text(
              'عرض المعاينة',
              style: TextStyle(decoration: TextDecoration.underline),
            ),
            style: TextButton.styleFrom(foregroundColor: Pui.ink),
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
  storeName: app.name,
  imagePicker: _pickGalleryImage,
  tabs: StoreAdminTab.fromSettings(
    app.settings['dashboard'],
    StoreAdminStrings.forAppLanguage,
  ),
  siteBuilder: (ctx) {
    final client = PreviewSession.client;
    final uid = AppsStore.instance.userId;
    if (client == null || uid == null) return const SizedBox.shrink();
    return SitePage(api: SiteApi(client), userId: uid, appId: app.id);
  },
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
class LookPreview extends StatelessWidget {
  const LookPreview({
    super.key,
    required this.primary,
    required this.secondary,
    required this.dark,
    required this.title,
    this.card,
    this.background,
    this.fontFamily,
    this.radiusScale = 1,
  });

  final Color primary;
  final Color secondary;
  final bool dark;
  final String title;
  final Color? card;
  final Color? background;

  /// The family the owner picked, so the preview draws in that font.
  final String? fontFamily;

  /// The owner's corner pick, as the factor the app's own radii are scaled by.
  final double radiusScale;

  @override
  Widget build(BuildContext context) {
    final k = radiusScale;
    final bg = background ?? Midnight.bg;
    final ink = dark ? const Color(0xFFF4EFE4) : const Color(0xFF17150F);
    final muted = dark ? const Color(0xFF9C9385) : const Color(0xFF7C7365);
    final surface = card ?? Midnight.glass;
    final line = dark ? const Color(0x26F4EFE4) : const Color(0x2117150F);
    final onAccent = primary.computeLuminance() > .45
        ? const Color(0xFF111827)
        : Colors.white;

    Widget cardShell({required Widget child, EdgeInsets? padding}) => Container(
      padding: padding ?? const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14 * k),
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
              borderRadius: BorderRadius.circular(10 * k),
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
              fontSize: 11,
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
                    fontSize: 11,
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
              fontSize: 11,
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
        borderRadius: BorderRadius.circular(30 * k),
        border: Border.all(color: line),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24 * k),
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
                        fontSize: 11,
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
                        borderRadius: BorderRadius.circular(9 * k),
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
                          borderRadius: BorderRadius.circular(16 * k),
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
                              'خصومات على تشكيلة الشتا',
                              style: TextStyle(
                                color: onAccent.withValues(alpha: 0.85),
                                fontSize: 11,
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
                                borderRadius: BorderRadius.circular(8 * k),
                              ),
                              child: Text(
                                'تسوّق الآن',
                                style: TextStyle(
                                  color: primary,
                                  fontSize: 11,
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
                          for (final c in [
                            'أحذية',
                            'ملابس',
                            'شنط',
                            'إكسسوارات',
                          ])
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
                                            7 * k,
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
                                          fontSize: 11,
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
                              fontSize: 11,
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
                          gradient: LinearGradient(
                            colors: [primary, secondary],
                          ),
                          borderRadius: BorderRadius.circular(12 * k),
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

/// The store-admin repository for the builder app: the real backend through
/// the shared platform client when the host has one, else the in-memory API.
///
/// It lives here, not in `preview_session.dart`, because a generated app has no
/// admin feature: the export drops `feature_admin`, and an import of it left in
/// a shared file failed every build. This file is the dashboard's own and is
/// not exported.
StoreAdminRepository storeAdminRepository() {
  final c = PreviewSession.client;
  return c == null
      ? FakeStoreAdminRepository()
      : SpringBootStoreAdminRepository(apiClient: c);
}
