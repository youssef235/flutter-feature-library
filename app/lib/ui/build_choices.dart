import 'package:material_ui/material_ui.dart';

import '../apps_api.dart';
import '../apps_store.dart';

/// A platform and ABI to build. Android builds produce APK and AAB together.
class BuildChoice {
  const BuildChoice({
    required this.key,
    required this.label,
    required this.note,
    required this.target,
    required this.abi,
  });

  /// Stable name for tests and keys, not shown to the owner.
  final String key;
  final String label;
  final String note;
  final BuildTarget target;
  final ApkAbi abi;
}

/// Everything a build can produce, in the order the owner reads them.
const kBuildChoices = <BuildChoice>[
  BuildChoice(
    key: 'apk_phone',
    label: 'APK للموبايل',
    note: 'ملف يتثبّت على الموبايل على طول. الأصغر حجمًا وهو الافتراضي.',
    target: BuildTarget.android,
    abi: ApkAbi.arm,
  ),
  BuildChoice(
    key: 'apk_emulator',
    label: 'APK للمحاكي (\u2066x86_64\u2069)',
    note: 'يشتغل على محاكي الكمبيوتر، وفيه كمان \u2066ARM\u2069. أكبر حجمًا.',
    target: BuildTarget.android,
    abi: ApkAbi.emulator,
  ),
  BuildChoice(
    key: 'apk_universal',
    label: 'APK مجمّع (\u2066universal\u2069)',
    note: 'ملف واحد لكل المعماريات اللي يدعمها \u2066Flutter\u2069.',
    target: BuildTarget.android,
    abi: ApkAbi.universal,
  ),
  BuildChoice(
    key: 'ios',
    label: 'iOS (ملف غير موقّع)',
    note:
        'ملف غير موقّع: مش هيتثبّت على الآيفون. '
        'التوقيع محتاج حساب \u2066Apple Developer\u2069.',
    target: BuildTarget.ios,
    abi: ApkAbi.arm,
  ),
];

/// Starts [choice] on [app] and says what happened. One place, so a build
/// started from any screen asks the server for the same thing.
Future<bool> startBuildChoice(
  BuildContext context, {
  required AppsStore store,
  required AppProject app,
  required BuildChoice choice,
}) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await store.startBuild(app.id, abi: choice.abi, target: choice.target);
    messenger?.showSnackBar(
      SnackBar(content: Text('بدأ بناء ${choice.label}. المراحل هتظهر هنا.')),
    );
    return true;
  } on AppsFailure catch (e) {
    messenger?.showSnackBar(SnackBar(content: Text(e.message)));
    return false;
  }
}

/// Asks what to build, then builds it. Used by every screen that can start a
/// build, so the answer to "what can I build?" never depends on where the
/// owner pressed.
Future<void> showBuildSheet(
  BuildContext context, {
  required AppsStore store,
  required AppProject app,
  BuildChoice? initial,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _BuildSheet(store: store, app: app, initial: initial),
  );
}

class _BuildSheet extends StatefulWidget {
  const _BuildSheet({required this.store, required this.app, this.initial});

  final AppsStore store;
  final AppProject app;
  final BuildChoice? initial;

  @override
  State<_BuildSheet> createState() => _BuildSheetState();
}

class _BuildSheetState extends State<_BuildSheet> {
  late BuildChoice _choice = widget.initial ?? kBuildChoices.first;
  bool _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    final started = await startBuildChoice(
      context,
      store: widget.store,
      app: widget.app,
      choice: _choice,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (started) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'تبني إيه؟',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'بناء أندرويد بيطلع APK وAAB مع بعض.',
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              for (final c in kBuildChoices)
                InkWell(
                  key: Key('build_choice_${c.key}'),
                  onTap: _busy ? null : () => setState(() => _choice = c),
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _choice.key == c.key
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          size: 20,
                          color: _choice.key == c.key ? scheme.primary : null,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.label,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                c.note,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('build_sheet_start'),
                onPressed: _busy ? null : _start,
                child: Text(_busy ? 'بيبدأ…' : 'ابدأ البناء'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
