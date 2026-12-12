import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'build_stages.dart';
import 'pui.dart';

/// A whole-screen busy state for an action that takes long enough that a
/// disabled button would read as a hang.
///
/// It covers the page, swallows every tap and drag so the form behind it
/// cannot be edited mid-flight, and says what is happening and that leaving
/// would lose the work. The motion is a slow pair of arcs with a breathing
/// dot, not a spinner: it reads as "working", not as "stuck".
class BusyOverlay extends StatefulWidget {
  const BusyOverlay({
    super.key,
    required this.title,
    this.note,
    this.hint,
    this.stages = const [],
    this.startedAt,
  });

  /// What is happening now, in the owner's words.
  final String title;

  /// Why he should wait. Defaults to the page-leaving warning.
  final String? note;

  /// A smaller line under the note, e.g. what happens next.
  final String? hint;

  /// The named stages of the work, in the order the server runs them. When
  /// they are given the overlay shows which one is done, which one is running
  /// and how long it has been going, instead of one frozen sentence.
  final List<StageEntry> stages;

  /// When the work started, for the elapsed line. Defaults to first build.
  final DateTime? startedAt;

  @override
  State<BusyOverlay> createState() => _BusyOverlayState();
}

class _BusyOverlayState extends State<BusyOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.stages.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 18),
            child: BuildStagesView(
              stages: widget.stages,
              startedAt: widget.startedAt,
            ),
          );
    // The overlay sits in a Stack beside the page, not inside its Material or
    // Scaffold, so it supplies its own Material and its own text style. Without
    // that, every word here inherits a family with no Arabic in it and draws as
    // boxes on the web build.
    return Positioned.fill(
      child: AbsorbPointer(
        child: Material(
          type: MaterialType.transparency,
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              fontFamily: Pui.font,
              fontFamilyFallback: PuiText.fallback,
            ),
            child: ColoredBox(
              color: const Color(0xE60B0D12),
              child: Center(
                // Scrolls rather than clips: however many stages the server
                // sends, the last one is readable.
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Container(
                        key: const Key('busy.card'),
                        padding: const EdgeInsets.fromLTRB(28, 30, 28, 26),
                        decoration: BoxDecoration(
                          color: Pui.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Pui.line),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 40,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 92,
                              height: 92,
                              child: AnimatedBuilder(
                                animation: _spin,
                                builder: (context, _) => CustomPaint(
                                  painter: _BusyPainter(_spin.value),
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              widget.title,
                              key: const Key('busy.title'),
                              textAlign: TextAlign.center,
                              style: PuiText.h3,
                            ),
                            if (step != null) ...[
                              const SizedBox(height: 8),
                              step,
                            ],
                            const SizedBox(height: 12),
                            Text(
                              widget.note ??
                                  'متقفلش الصفحة ولا ترجع لوراء لحد ما نخلص.',
                              key: const Key('busy.note'),
                              textAlign: TextAlign.center,
                              style: PuiText.mut,
                            ),
                            if (widget.hint != null) ...[
                              const SizedBox(height: 14),
                              Text(
                                widget.hint!,
                                textAlign: TextAlign.center,
                                style: PuiText.mut,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two arcs turning at different speeds around a dot that breathes. Drawn
/// rather than assembled from widgets so the whole thing is one cheap repaint.
class _BusyPainter extends CustomPainter {
  const _BusyPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 6;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Track
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = Pui.line,
    );

    // Outer arc, one turn per cycle.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      t * 2 * math.pi,
      1.5,
      false,
      stroke
        ..strokeWidth = 4
        ..color = Pui.accent,
    );

    // Inner arc, opposite direction, half speed.
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.62),
      -t * 2 * math.pi,
      1.1,
      false,
      stroke
        ..strokeWidth = 3
        ..color = Pui.accent.withValues(alpha: 0.45),
    );

    // Breathing dot in the middle.
    final breathe = 0.5 + 0.5 * math.sin(t * 2 * math.pi);
    canvas.drawCircle(
      c,
      5 + 2 * breathe,
      Paint()..color = Pui.accent.withValues(alpha: 0.35 + 0.5 * breathe),
    );
  }

  @override
  bool shouldRepaint(_BusyPainter old) => old.t != t;
}
