import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'embed_frame.dart';

/// Shown in the iframe when the embed route is given an id that is not a
/// template app id with a preview. It builds nothing else and loads no state.
class EmbedRejectedApp extends StatelessWidget {
  const EmbedRejectedApp({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
    textDirection: TextDirection.rtl,
    child: ColoredBox(
      color: Color(0xFFFFFFFF),
      child: Center(
        child: Text(
          'المعاينة دي مش متاحة',
          key: Key('embed.rejected'),
          style: TextStyle(color: Color(0xFF111827), fontSize: 14),
        ),
      ),
    ),
  );
}

/// A short Arabic reason for a failed preview start. No stack, no body.
String embedFailureReason(Object error) {
  if (error is ApiException) {
    final s = error.statusCode;
    if (s == 401 || s == 403) return 'السيرفر رفض فتح جلسة المعاينة (رمز $s)';
    if (s != null && s >= 500) return 'السيرفر بيرجّع خطأ (رمز $s)';
    if (s == null) return 'مفيش اتصال بالسيرفر';
    return 'السيرفر رد برمز $s';
  }
  return 'مفيش اتصال بالسيرفر';
}

/// Runs [start] (the preview's own sign-in) before showing [builder].
/// Loading, an honest failure with a reason and a retry button are all
/// inside the frame. On failure it never shows the template with sample
/// data in place of the real one. [onEvent] tells the parent page.
class EmbedGate extends StatefulWidget {
  const EmbedGate({
    super.key,
    required this.start,
    required this.builder,
    this.onEvent = notifyParent,
  });

  final Future<void> Function() start;
  final WidgetBuilder builder;
  final void Function(String event) onEvent;

  @override
  State<EmbedGate> createState() => _EmbedGateState();
}

class _EmbedGateState extends State<EmbedGate> {
  bool _ready = false;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    if (_ready || _failure != null) {
      setState(() {
        _ready = false;
        _failure = null;
      });
    }
    try {
      await widget.start();
    } catch (e) {
      if (!mounted) return;
      setState(() => _failure = embedFailureReason(e));
      widget.onEvent('failed');
      return;
    }
    if (!mounted) return;
    setState(() => _ready = true);
    widget.onEvent('ready');
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) return widget.builder(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _failure == null
                ? const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          key: Key('embed.loading'),
                          strokeWidth: 3,
                        ),
                      ),
                      SizedBox(height: 14),
                      Text(
                        'جاري تحميل المعاينة…',
                        style: TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 13,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'تعذّر تحميل المعاينة',
                        key: Key('embed.failed'),
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _failure!,
                        key: const Key('embed.reason'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 12.5,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Material(
                        color: const Color(0x00000000),
                        child: OutlinedButton(
                          key: const Key('embed.retry'),
                          onPressed: _run,
                          child: const Text('إعادة المحاولة'),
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
