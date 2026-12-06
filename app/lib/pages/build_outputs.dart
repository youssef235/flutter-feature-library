import 'package:material_ui/material_ui.dart';

import '../apps_api.dart';
import '../apps_store.dart';
import '../ui/pui.dart';

/// What this app's last build produced, from the server: the download files,
/// the signing fingerprint, and an honest "غير متاح" wherever the server has
/// nothing to give yet. Nothing here is sample data.
class BuildOutputsSection extends StatefulWidget {
  const BuildOutputsSection({
    super.key,
    required this.app,
    required this.store,
    this.wide = true,
  });

  final AppProject app;
  final AppsStore store;
  final bool wide;

  @override
  State<BuildOutputsSection> createState() => _BuildOutputsSectionState();
}

class _BuildOutputsSectionState extends State<BuildOutputsSection> {
  SigningInfo _signing = const SigningInfo.notConfigured();
  bool _loadingSigning = true;
  String? _fileName;
  bool _probing = true;

  @override
  void initState() {
    super.initState();
    _loadSigning();
    _probeFile();
  }

  /// The server fixes the file type when a build starts, so the page asks for
  /// the name of the newest build's file: a name ending in .aab means this
  /// build made a Play Store bundle, not an APK.
  Future<void> _probeFile() async {
    final name = await widget.store.downloadFileName(widget.app.id);
    if (!mounted) return;
    setState(() {
      _fileName = name;
      _probing = false;
    });
  }

  @override
  void didUpdateWidget(covariant BuildOutputsSection old) {
    super.didUpdateWidget(old);
    if (old.app.id != widget.app.id) {
      _loadSigning();
      _probeFile();
    } else if (old.app.build?.buildId != widget.app.build?.buildId) {
      _probeFile();
    }
  }

  Future<void> _loadSigning() async {
    final info = await widget.store.signingInfo(widget.app.id);
    if (!mounted) return;
    setState(() {
      _signing = info;
      _loadingSigning = false;
    });
  }

  Future<void> _run(Future<bool> Function() action, String done) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final ok = await action();
      messenger?.showSnackBar(
        SnackBar(
          content: Text(ok ? done : 'التنزيل متاح من المتصفح فقط.'),
        ),
      );
    } on AppsFailure catch (e) {
      messenger?.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final build = app.build;
    final built = build != null && build.status == BuildStatus.success;
    final ios = app.buildTarget == BuildTarget.ios ||
        build?.target == BuildTarget.ios;
    final isBundle = _fileName?.toLowerCase().endsWith('.aab') ?? false;

    final cards = <Widget>[
      _OutputCard(
        key: const Key('output.apk'),
        title: 'ملف APK',
        line: built && !ios && !isBundle
            ? 'جاهز للتحميل — ملف التثبيت على أندرويد.'
            : isBundle
            ? 'غير متاح: البناء الحالي طلع حزمة AAB مش APK.'
            : 'غير متاح: محتاج بناء أندرويد ناجح الأول.',
        action: built && !ios && !isBundle
            ? _Action('حمّل APK', () => _run(
                () => widget.store.downloadApk(app.id),
                'بدأ تنزيل الـAPK.',
              ))
            : null,
      ),
      _OutputCard(
        key: const Key('output.aab'),
        title: 'حزمة AAB',
        line: _probing
            ? 'بنسأل السيرفر عن نوع ملف البناء…'
            : isBundle
            ? 'جاهز للتحميل — حزمة جوجل بلاي من البناء ده.'
            : built && !ios
            ? 'غير متاح: البناء الحالي ملف APK. اطلب نسخة AAB لو محتاجها.'
            : 'غير متاح: محتاج بناء ناجح الأول.',
        action: isBundle
            ? _Action('حمّل AAB', () => _run(
                () => widget.store.downloadApk(app.id),
                'بدأ تنزيل حزمة AAB.',
              ))
            : built && !ios
            ? _Action('اطلب نسخة AAB', () async {
                await _run(
                  () async {
                    await widget.store.startBuild(
                      app.id,
                      artifact: BuildArtifact.aab,
                    );
                    return true;
                  },
                  'بدأ بناء حزمة AAB. هتلاقي المراحل فوق.',
                );
                await _probeFile();
              })
            : null,
      ),
      _OutputCard(
        key: const Key('output.ios'),
        title: 'ملف iOS (غير موقّع)',
        line: built && ios
            ? 'جاهز للتحميل. التثبيت على الآيفون محتاج توقيع بحساب Apple Developer.'
            : 'غير متاح: محتاج بناء iOS ناجح الأول.',
        action: built && ios
            ? _Action('تحميل ملف iOS', () => _run(
                () => widget.store.downloadIos(app.id),
                'بدأ تنزيل ملف iOS.',
              ))
            : null,
      ),
      _OutputCard(
        key: const Key('output.source'),
        title: 'كود المصدر',
        line: built
            ? 'كود Flutter الكامل للتطبيق ده، من نفس البناء.'
            : 'غير متاح: محتاج بناء ناجح الأول.',
        action: built
            ? _Action('تحميل السورس', () => _run(
                () => widget.store.downloadSource(app.id),
                'بدأ تنزيل كود المصدر.',
              ))
            : null,
      ),
      _OutputCard(
        key: const Key('output.signing'),
        title: 'بصمة مفتاح التوقيع',
        line: _loadingSigning
            ? 'بنسأل السيرفر عن مفتاح التوقيع…'
            : _signing.configured && _signing.certificateSha256 != null
            ? 'SHA-256: ${_signing.certificateSha256}'
            : 'غير متاح: التطبيق لسه من غير مفتاح توقيع على السيرفر.',
        action: null,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            const Text('مخرجات البناء', style: PuiText.h3),
            PuiTag(
              built ? 'من السيرفر' : 'لسه مفيش بناء',
              tone: built ? PuiTone.ok : PuiTone.warn,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'الملفات دي من بناء ${app.name} نفسه على السيرفر، والتحميل بيرجع ملف حقيقي. '
          'أي حاجة السيرفر مش بيوفّرها مكتوب عليها غير متاح.',
          style: PuiText.mut,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final c in cards)
              SizedBox(
                width: widget.wide
                    ? (MediaQuery.sizeOf(context).width >= 1180 ? 320 : 300)
                    : double.infinity,
                child: c,
              ),
          ],
        ),
      ],
    );
  }
}

class _Action {
  const _Action(this.label, this.run);
  final String label;
  final Future<void> Function() run;
}

class _OutputCard extends StatelessWidget {
  const _OutputCard({
    super.key,
    required this.title,
    required this.line,
    required this.action,
  });

  final String title;
  final String line;
  final _Action? action;

  @override
  Widget build(BuildContext context) => PuiCard(
    radius: 18,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Pui.ink,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(line, style: PuiText.mut),
        if (action != null) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => action!.run(),
            icon: const Icon(Icons.download_rounded, size: 18),
            label: Text(action!.label),
          ),
        ],
      ],
    ),
  );
}
