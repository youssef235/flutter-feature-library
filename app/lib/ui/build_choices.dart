import 'package:app_core/app_core.dart';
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
    this.advanced = false,
  });

  /// Stable name for tests and keys, not shown to the owner.
  final String key;
  final String label;
  final String note;
  final BuildTarget target;
  final ApkAbi abi;

  /// Behind «خيارات متقدمة»: the owner never has to pick a processor type.
  final bool advanced;
}

/// Everything a build can produce, in the order the owner reads them.
const kBuildChoices = <BuildChoice>[
  // One file, any phone: this is what the owner builds unless he asks for
  // something else.
  BuildChoice(
    key: 'apk_universal',
    label: 'APK جاهز للتثبيت',
    note: 'ملف واحد بيشتغل على أي موبايل أندرويد. الافتراضي.',
    target: BuildTarget.android,
    abi: ApkAbi.universal,
  ),
  BuildChoice(
    key: 'apk_phone',
    label: 'APK أصغر للموبايل (\u2066ARM\u2069)',
    note: 'نفس التطبيق بحجم أصغر، لمعالج \u2066ARM\u2069 الموجود في أغلب الموبايلات.',
    target: BuildTarget.android,
    abi: ApkAbi.arm,
    advanced: true,
  ),
  BuildChoice(
    key: 'apk_emulator',
    label: 'APK للمحاكي (\u2066x86_64\u2069)',
    note: 'يعمل على محاكي الكمبيوتر، وفيه أيضًا \u2066ARM\u2069. أكبر حجمًا.',
    target: BuildTarget.android,
    abi: ApkAbi.emulator,
    advanced: true,
  ),
  // iOS is not offered, and it is not a server limitation: the backend
  // dispatches iOS builds today (18 Dec 2026, 276a2a45; proven on 19 Dec,
  // run 50524856469, the ios job on macos-latest finished SUCCESS) and the
  // build workflow has a platform input for it. What is missing is signing.
  // The build produces an unsigned artifact that cannot be installed on an
  // iPhone, and signing needs an Apple developer account. A button that
  // yields a file the owner cannot install is worse than no button, so the
  // choice comes back when there is signing, not when there is a dispatch.
];

/// Starts [choice] on [app] and says what happened. One place, so a build
/// started from any screen asks the server for the same thing.
/// Null when the build started; the refusal's own words when it did not.
///
/// The answer is returned rather than shown: the sheet covers the bottom of
/// the screen, so a snackbar raised from inside it was drawn behind the sheet
/// and the owner saw a button that did nothing (24 Dec 2026, refused for a
/// missing feature). The caller shows it where the eye already is.
Future<String?> startBuildChoice(
  BuildContext context, {
  required AppsStore store,
  required AppProject app,
  required BuildChoice choice,
}) async {
  try {
    await store.startBuild(app.id, abi: choice.abi, target: choice.target);
    return null;
  } on AppsFailure catch (e) {
    return e.message;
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
  late BuildChoice _choice =
      widget.initial ?? kBuildChoices.firstWhere((c) => !c.advanced);
  bool _busy = false;

  String? _error;

  Future<void> _start() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final refused = await startBuildChoice(
      context,
      store: widget.store,
      app: widget.app,
      choice: _choice,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = refused;
    });
    if (refused == null) Navigator.of(context).pop();
  }

  Widget _choiceRow(BuildChoice c, ColorScheme scheme) => InkWell(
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
                  style: const TextStyle(fontWeight: FontWeight.w600),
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
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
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
              for (final c in kBuildChoices.where((c) => !c.advanced))
                _choiceRow(c, scheme),
              // The processor types are not the owner's question: they live
              // here, closed, for the one who asks for them.
              Theme(
                data: Theme.of(context)
                    .copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  key: const Key('build_advanced'),
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 4),
                  title: Text(
                    'خيارات متقدمة',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  children: [
                    for (final c in kBuildChoices.where((c) => c.advanced))
                      _choiceRow(c, scheme),
                  ],
                ),
              ),
              // A refusal is shown where the press happened, in the sheet the
              // owner is looking at, and it stays until he acts on it.
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('build_sheet_error'),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.errorContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _error!,
                    style: TextStyle(
                      fontSize: 13,
                      color: scheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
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
