import 'dart:async';

import 'package:app_core/app_core.dart' hide AppIcon;

import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;

import '../app_deep_link.dart';
import '../apps_api.dart';
import '../apps_store.dart';
import '../ui/app_icon.dart';
import '../ui/dash/store_pages.dart' show StorePageKind;
import 'build_outputs.dart';
import '../broadcast_dialog.dart';
import '../components_screen.dart';
import '../component_requires.dart';
import '../local_runner.dart';
import '../sent_notifications_dialog.dart';
import '../shell/embed_route.dart';
import '../shell/inline_preview.dart';
import '../shell/preview_shell.dart';

import 'labels.dart';
import 'page_frame.dart';
import 'preview_widgets.dart';
import 'wizard/component_picker.dart';

MidnightTint get _tint => MidnightTint.platform;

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
  void initState() {
    super.initState();
    // The app list carries no build, so a build started on another device or
    // before a reload is invisible until the server is asked.
    unawaited(widget.store.loadBuilds(widget.appId));
  }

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
                    appId: app.id,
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
          return const PageFrame(title: 'التطبيق غير موجود', children: []);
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
        // The store's own admin screen manages the store's products: it is
        // where an empty store adds its first category, so a store app keeps
        // it even before it has a feature. An app that took the store's
        // catalog from any other template has it too, so the empty template
        // can hold the store and the bookings at once.
        final hasStoreAdmin =
            t.id == 'store' || app.components.contains('store_catalog');
        return PageFrame(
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
                      AppIcon(
                        name: app.name,
                        iconUrl: app.iconUrl,
                        size: 54,
                        color: color,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Row(
                          children: [
                            PuiStatusDot(
                              size: 8,
                              color: ready
                                  ? Pui.accent
                                  : failed
                                  ? Pui.danger
                                  : build == null
                                  ? Pui.muted
                                  : Pui.warn,
                            ),
                            const SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                build == null
                                    ? 'مسودة — لم يبدأ البناء'
                                    : status!.label,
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
                      ),
                    ],
                  ),
                  if (running) ...[
                    const SizedBox(height: 16),
                    BuildProgressView(
                      progress: build?.progress,
                      stages: build?.stages ?? const [],
                      startedAt: build?.createdAt,
                      logLine: store.logTailFor(build?.buildId),
                    ),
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
                      _meta(screensLabel(t.screens)),
                      _meta(componentsLabel(app.components.length)),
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
            // The files are the point of this page: they sit above the
            // build button, not at the bottom under everything else.
            BuildOutputsSection(
              app: app,
              store: store,
              wide: MediaQuery.sizeOf(context).width >= 900,
            ),
            const SizedBox(height: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _BuildButton(store: store, app: app),
                // Local builds are off the platform UI (owner decision
                // 2026-12-04): builds run on Codemagic only. LocalBuildPanel
                // stays in the code, dormant, for a later return.
              ],
            ),
            if (hasStoreAdmin) ...[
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
            // Every other app type reaches its dashboard from here: the same
            // pages a store opens, without the store's own admin screen. A
            // store keeps the two rows it already had.
            if (t.id != 'store') ...[
              _AppLinkRow(
                label: 'لينك إدارة التطبيق:',
                url: dashboardUrlFor(app),
                linkKey: const Key('app-link-dashboard'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                key: const Key('open-app-dashboard'),
                onPressed: () => Navigator.of(context).pushNamed(
                  '/apps/${app.id}/${StorePageKind.overview.segment}',
                ),
                icon: const Icon(Icons.space_dashboard_outlined),
                label: const Text('لوحة التحكم'),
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
                appId: app.id,
                lazy: true,
              ),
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
                  if (context.mounted) showToast(context, e.message);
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
                  if (context.mounted) showToast(context, e.message);
                  return;
                }
                // Back to the owner's apps, not to whatever pushed this page:
                // an app created from the wizard would otherwise drop the
                // owner back into that wizard, which still holds the app that
                // no longer exists.
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/apps',
                    (_) => false,
                  );
                }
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

  /// In [_sel] because a chosen component needs it, not because the owner
  /// picked it. The card says «لازمة» so it never reads as the owner's choice.
  final Set<String> _auto = {};

  String? _note;
  bool _error = false;
  bool _saved = false;
  bool _busy = false;

  String _titleOf(String id) {
    for (final f in widget.features) {
      if (f.id == id) return ComponentsScreen.titleOf(f);
    }
    return id;
  }

  String _names(Iterable<String> ids) => ids.map(_titleOf).join('، ');

  /// One press is one save. The required components are added by the same
  /// press and the page then reports what the server actually kept: a press
  /// that only prepares a second press reads as a save that did nothing.
  Future<void> _save() async {
    if (_sel.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = false;
    });
    final required = <String>{};
    try {
      required.addAll(missingRequirements(_sel, target: 'android'));
    } on RequirementsUnresolved catch (e) {
      setState(() {
        _busy = false;
        _error = true;
        _note = e.message;
      });
      return;
    }
    _sel.addAll(required);
    _auto.addAll(required);
    final sent = Set<String>.of(_sel);
    final List<String> kept;
    try {
      kept = await widget.store.setComponents(widget.appId, sent.toList());
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = true;
        _note = e.message;
      });
      return;
    }
    if (!mounted) return;
    final dropped = sent.where((id) => !kept.contains(id)).toList();
    final addedByServer = kept.where((id) => !sent.contains(id)).toList();
    if (dropped.isNotEmpty) {
      widget.store.noteRefused(
        widget.store.byId(widget.appId)!.templateId,
        dropped,
      );
      setState(() {
        _busy = false;
        _error = true;
        _sel
          ..clear()
          ..addAll(kept);
        _auto.clear();
        _note =
            'السيرفر مش قابِل ${_names(dropped)}: الفيتشر ده مش مسموح في '
            'القالب، محتاج تغيّر القالب الأول.';
      });
      return;
    }
    setState(() {
      _busy = false;
      _saved = true;
      _sel
        ..clear()
        ..addAll(kept);
      _auto.addAll(addedByServer);
      final lines = <String>['اتحفظ: ${_names(kept)}.'];
      if (_auto.isNotEmpty) {
        lines.add('اتضافت تلقائيًا لأنها لازمة: ${_names(_auto)}.');
      }
      _note = lines.join(' ');
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.store.byId(widget.appId)!;
    return PageFrame(
      title: 'تعديل المكوّنات',
      subtitle: 'اضغط على المكوّن لإضافته أو إزالته',
      children: [
        PuiCard(
          radius: 18,
          padding: const EdgeInsets.all(18),
          child: ComponentPicker(
            features: widget.features,
            template: app.template,
            selected: _sel,
            autoAdded: _auto,
            blocked: widget.store.refusedComponents(app.templateId),
            onChanged: () {},
          ),
        ),
        const SizedBox(height: 16),
        if (_note != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _note!,
              key: const Key('components_note'),
              style: TextStyle(
                color: _error ? const Color(0xFFB3261E) : Pui.ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          ),
        PuiButton(
          tint: _tint,
          label: _saved
              ? 'رجوع للتطبيق'
              : (_busy ? 'بيتحفظ...' : 'حفظ التعديلات'),
          onPressed: _saved
              ? () => Navigator.of(context).pop()
              : (_sel.isEmpty || _busy ? null : _save),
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
  bool _cancelling = false;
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

  /// Asks before cancelling, then waits for the server's answer: the build
  /// comes back with its own state, so a build that already finished is shown
  /// finished, not cancelled.
  Future<void> _cancel(String appId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إلغاء البناء؟'),
        content: const Text(
          'البناء هيتوقف ومش هيكمّل. تقدر تبدأ بناء جديد بعدها.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('رجوع'),
          ),
          TextButton(
            key: const Key('cancel_build_confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('إلغاء البناء'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await widget.store.cancelBuild(appId);
    } on AppsFailure catch (e) {
      if (mounted) showToast(context, e.message);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    setState(() => _busy = true);
    try {
      await action();
      if (done != null && mounted) showToast(context, done);
    } on AppsFailure catch (e) {
      if (mounted) showToast(context, e.message);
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
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PuiButton(
            ghost: true,
            loading: true,
            label: 'جاري البناء',
            onPressed: null,
          ),
          const SizedBox(height: 8),
          // Cancelling is offered while the build is queued or running, and
          // only there: a finished build has nothing to cancel.
          PuiButton(
            key: const Key('cancel_build'),
            ghost: true,
            loading: _cancelling,
            label: 'إلغاء البناء',
            onPressed: _cancelling ? null : () => _cancel(app.id),
          ),
        ],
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
          // One build at a time: while one runs the button says so and sends
          // nothing, and an unknown state never offers a new build.
          label: app.building
              ? 'فيه بناء شغال'
              : (app.build == null && app.buildUnknown)
              ? 'مش قادر أجيب حالة البناء'
              : ios
              ? 'ابدأ بناء iOS'
              : (status == null ? 'ابدأ البناء' : 'إعادة البناء'),
          onPressed:
              _busy || app.building || (app.build == null && app.buildUnknown)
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
