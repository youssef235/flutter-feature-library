import 'dart:async';

import 'package:app_core/app_core.dart' show ApiException;
import 'package:material_ui/material_ui.dart';

import '../preview_session.dart';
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
String embedFailureReason(Object error) => PreviewSession.reasonFor(error);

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
  bool _slow = false;
  String? _failure;
  Timer? _slowTimer;

  /// After this long the frame says the wait is a real one instead of showing
  /// a spinner with nothing to read. The preview still opens when the server
  /// answers; this only replaces silence.
  static const Duration _slowAfter = Duration(seconds: 5);

  /// Waits before each silent retry of the session start.
  static const List<Duration> _retryWaits = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    _slowTimer?.cancel();
    _slow = false;
    _slowTimer = Timer(_slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
    if (_ready || _failure != null) {
      setState(() {
        _ready = false;
        _failure = null;
      });
    }
    // The session is what every call inside the preview hangs off. A server
    // that answers 401/403 is saying the session is not ready yet, not that
    // it is down: wait and ask again, silently, before failing. Anything
    // else (a timeout, a 5xx, a refusal) is a real failure and is reported.
    var attempt = 0;
    while (true) {
      try {
        await widget.start();
        break;
      } catch (e) {
        final notReadyYet =
            e is ApiException &&
            (e.statusCode == 401 || e.statusCode == 403);
        if (notReadyYet && attempt < _retryWaits.length) {
          await Future<void>.delayed(_retryWaits[attempt]);
          attempt++;
          if (!mounted) return;
          continue;
        }
        _slowTimer?.cancel();
        if (!mounted) return;
        setState(() => _failure = embedFailureReason(e));
        widget.onEvent('failed');
        return;
      }
    }
    _slowTimer?.cancel();
    if (!mounted) return;
    setState(() => _ready = true);
    widget.onEvent('ready');
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    super.dispose();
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
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          key: Key('embed.loading'),
                          strokeWidth: 3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'جاري تحميل المعاينة…',
                        style: TextStyle(
                          color: Color(0xFF374151),
                          fontSize: 13,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (_slow)
                        const Text(
                          'المعاينة بتاخد وقت — بنجيب جلسة التطبيق من السيرفر. '
                          'متقفلش الصفحة.',
                          key: Key('embed.slow'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF6B7280),
                            fontSize: 12,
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
