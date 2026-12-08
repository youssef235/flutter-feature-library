import 'package:flutter/services.dart' show Clipboard, ClipboardData;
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

  /// The signing-key card: a press hands the key over once, so the card keeps
  /// what came back (a file name or the server's refusal) instead of guessing.
  bool _exporting = false;
  String? _keystoreSaved;
  String? _keystoreError;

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

  /// One press: export the key, fetch it and save it. The link lives five
  /// minutes and works once, so a failure leaves an explicit state instead of
  /// a button that looks like it worked.
  Future<void> _exportKeystore() async {
    if (_exporting) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() {
      _exporting = true;
      _keystoreError = null;
    });
    try {
      final result = await widget.store.downloadKeystore(widget.app.id);
      final file = result.file;
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _keystoreSaved = file.fileName;
      });
      messenger?.showSnackBar(
        SnackBar(
          content: Text(
            result.saved
                ? 'نزل مفتاح التوقيع: ${file.fileName}'
                : 'المتصفح مش قادر يحفظ الملف — انسخ الباسوردات من اللي جاي.',
          ),
        ),
      );
      // The passwords are handed straight to the dialog and never stored on
      // this page: closing it drops them for good.
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _KeystoreSecretsDialog(file: file),
      );
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _exporting = false;
        _keystoreError = e.message;
      });
      messenger?.showSnackBar(SnackBar(content: Text(e.message)));
    }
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
            ? 'غير متاح: البناء الحالي ملف APK. الزرار ده بيبدأ بناء جديد بحزمة AAB.'
            : ios
            ? 'غير متاح: التطبيق ده بيتحسب لـiOS.'
            : 'لسه مفيش بناء ناجح. الزرار ده بيبدأ بناء AAB من الأول.',
        action: isBundle
            ? _Action('حمّل AAB', () => _run(
                () => widget.store.downloadApk(app.id),
                'بدأ تنزيل حزمة AAB.',
              ))
            : ios
            ? null
            : _Action(built ? 'اطلب نسخة AAB' : 'ابدأ بناء AAB', () async {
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
              }),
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
        title: 'تحميل مفتاح التوقيع',
        line: _loadingSigning
            ? 'بنسأل السيرفر عن مفتاح التوقيع…'
            : !_signing.configured
            ? 'المفتاح مش متاح: التطبيق لسه من غير مفتاح توقيع على السيرفر.'
            : _exporting
            ? 'بنصدّر المفتاح وبننزّله…'
            : _keystoreSaved != null
            ? 'نزل الملف: $_keystoreSaved — احفظه في مكان آمن.'
            : _keystoreError != null
            ? _keystoreError!
            : 'المفتاح موجود على السيرفر ومستعد للتصدير.',
        note: _signing.configured
            ? 'المفتاح بيتحمّل مرة واحدة بس، واللينك صالح ٥ دقايق. '
                  'احفظ الملف بعد التحميل — من غيره مش هتقدر تحدّث التطبيق على Play.'
            : null,
        action: _signing.configured && !_exporting
            ? _Action(
                _keystoreError != null
                    ? 'إعادة تصدير المفتاح'
                    : 'تحميل مفتاح التوقيع',
                _exportKeystore,
              )
            : null,
      ),
      _OutputCard(
        key: const Key('output.signing_fingerprint'),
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
              built
                  ? 'من السيرفر'
                  : widget.app.building
                  ? 'البناء شغال'
                  : 'لسه مفيش بناء',
              tone: built
                  ? PuiTone.ok
                  : widget.app.building
                  ? PuiTone.warn
                  : PuiTone.warn,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          widget.app.building && !built
              ? 'البناء شغال دلوقتي. الملفات هتظهر هنا أول ما يخلص، '
                    'وكل كارت بيقول إيه اللي ناقص لحد ساعتها.'
              : 'الملفات دي من بناء ${app.name} نفسه على السيرفر، والتحميل بيرجع ملف حقيقي. '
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
    this.note,
  });

  final String title;
  final String line;
  final _Action? action;

  /// A standing warning that stays on the card whether or not it was pressed.
  final String? note;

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
        if (note != null) ...[
          const SizedBox(height: 6),
          Text(note!, style: PuiText.mut.copyWith(color: Pui.warn)),
        ],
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

/// The two passwords Play asks for when the signing key is uploaded. They are
/// shown once, they are not written anywhere, and closing this dialog throws
/// them away: the server will never hand them out again.
class _KeystoreSecretsDialog extends StatefulWidget {
  const _KeystoreSecretsDialog({required this.file});

  final KeystoreFile file;

  @override
  State<_KeystoreSecretsDialog> createState() => _KeystoreSecretsDialogState();
}

class _KeystoreSecretsDialogState extends State<_KeystoreSecretsDialog> {
  String? _copied;

  Future<void> _copy(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    setState(() => _copied = label);
  }

  @override
  Widget build(BuildContext context) {
    final store = widget.file.storePassword;
    final key = widget.file.keyPassword;
    return AlertDialog(
      key: const Key('keystore.secrets'),
      title: const Text('باسوردات مفتاح التوقيع'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'دول بيتظهروا مرة واحدة بس. انسخهم وحطهم في مكان آمن قبل ما تقفل، '
              'ومن غيرهم مش هتقدر ترفع المفتاح على Play.',
              style: PuiText.mut.copyWith(color: Pui.warn),
            ),
            const SizedBox(height: 12),
            if (store != null && key != null) ...[
              _SecretRow(
                label: 'باسورد الـkeystore',
                value: store,
                copied: _copied == 'store',
                onCopy: () => _copy('store', store),
              ),
              const SizedBox(height: 10),
              _SecretRow(
                label: 'باسورد المفتاح',
                value: key,
                copied: _copied == 'key',
                onCopy: () => _copy('key', key),
              ),
            ] else
              Text(
                widget.file.passwordError ?? 'الباسوردات مش متاحة من السيرفر.',
                style: PuiText.mut,
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('قفلت، حفظتهم'),
        ),
      ],
    );
  }
}

/// One password with its own copy button, so each can be taken on its own.
class _SecretRow extends StatelessWidget {
  const _SecretRow({
    required this.label,
    required this.value,
    required this.copied,
    required this.onCopy,
  });

  final String label;
  final String value;
  final bool copied;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: PuiText.mut),
            const SizedBox(height: 2),
            SelectableText(
              value,
              style: const TextStyle(
                color: Pui.ink,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 8),
      TextButton.icon(
        onPressed: onCopy,
        icon: Icon(copied ? Icons.check_rounded : Icons.copy_rounded, size: 16),
        label: Text(copied ? 'اتنسخ' : 'انسخ'),
      ),
    ],
  );
}
