import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'pui.dart';

/// One stage of a build, in the order the server runs it.
///
/// The server's own shape is `{"key": "...", "label": "...", "status": "..."}`,
/// with `medianMs` added per stage once it has measured enough builds. [label]
/// is what the screen shows, [key] is the stable identity, [status] is one of
/// PENDING, RUNNING, DONE, FAILED or CANCELED, and [estimate] is how long the
/// stage usually takes. A stage with no [estimate] is shown as a stage with no
/// time claim, never with an invented percentage or a made-up countdown.
class StageEntry {
  const StageEntry(this.label, {this.key, this.status, this.estimate});

  /// What the stage does, in the server's words.
  final String label;

  /// Stable identity: prepare, branding, signing, apk / aab / ios.
  final String? key;

  /// PENDING, RUNNING, DONE, FAILED or CANCELED, as the server reports it.
  final String? status;

  /// How long the stage usually takes, from the server. Null when unknown.
  final Duration? estimate;

  bool get isRunning => status == 'RUNNING';
  bool get isDone => status == 'DONE';

  /// The server's stage list, read exactly as it sends it.
  static List<StageEntry> fromServer(Object? json) {
    if (json is! List) return const [];
    final out = <StageEntry>[];
    for (final item in json) {
      if (item is Map) {
        // `label` is the field the backend sends; `name` is kept for older
        // payloads so a rename on one side does not blank the screen.
        final label = '${item['label'] ?? item['name'] ?? ''}'.trim();
        if (label.isEmpty) continue;
        final ms = item['medianMs'];
        final status = '${item['status'] ?? ''}'.trim();
        out.add(StageEntry(
          label,
          key: '${item['key'] ?? ''}'.trim().isEmpty
              ? null
              : '${item['key']}'.trim(),
          status: status.isEmpty ? null : status,
          estimate: ms is num ? Duration(milliseconds: ms.round()) : null,
        ));
      } else if (item is String && item.trim().isNotEmpty) {
        out.add(StageEntry(item.trim()));
      }
    }
    return out;
  }

  /// The stage that is running now, from the statuses the server sent, falling
  /// back to `progress.stepIndex` and then to the count of finished stages.
  static int activeIndexFrom(
    List<StageEntry> stages, {
    int? stepIndex,
    int? stepTotal,
  }) {
    if (stages.isEmpty) return 0;
    for (var i = 0; i < stages.length; i++) {
      if (stages[i].isRunning) return i;
    }
    final done = stages.where((s) => s.isDone).length;
    if (done > 0) return done >= stages.length ? -1 : done;
    if (stepIndex != null) {
      // `progress.stepIndex` counts from 1 and is a position, not an offset.
      final total = stepTotal ?? stages.length;
      final scaled = total <= 1
          ? 0
          : ((stepIndex - 1) * (stages.length - 1) / (total - 1)).round();
      return scaled.clamp(0, stages.length - 1);
    }
    return 0;
  }
}

/// A stage list plus the one running now, ready for [BuildStagesView].
final class ServerStages {
  const ServerStages(this.stages, this.activeIndex);

  final List<StageEntry> stages;
  final int activeIndex;

  static const ServerStages empty = ServerStages([], 0);

  /// Reads the build payload's `stages` (and `progress`, when present).
  static ServerStages fromJson(Object? stagesJson, {Object? progress}) {
    final stages = StageEntry.fromServer(stagesJson);
    if (stages.isEmpty) return ServerStages.empty;
    int? stepIndex;
    int? stepTotal;
    if (progress is Map) {
      final i = progress['stepIndex'];
      final t = progress['stepTotal'];
      if (i is num) stepIndex = i.toInt();
      if (t is num) stepTotal = t.toInt();
    }
    return ServerStages(
      stages,
      StageEntry.activeIndexFrom(
        stages,
        stepIndex: stepIndex,
        stepTotal: stepTotal,
      ),
    );
  }
}

/// The progress of a build, as a list of named stages.
///
/// The owner asked for stages instead of a bar sliding back and forth: he
/// wants to know how much is left, how long each stage takes, and which stage
/// the build has just entered. So this draws every stage, marks the ones that
/// are done, marks the one running now, and says how long it has been running
/// (always true) and how long is left (only when the server sent estimates).
class BuildStagesView extends StatefulWidget {
  const BuildStagesView({
    super.key,
    required this.stages,
    this.activeIndex = 0,
    this.followEstimates = true,
    this.startedAt,
    this.now,
    this.accent,
    this.ink,
    this.muted,
    this.line,
  });

  final List<StageEntry> stages;

  /// The stage running now. Without estimates this is the whole story.
  final int activeIndex;

  /// Whether the estimate timeline may move the active stage by itself. False
  /// when the server reports each stage's status: that is the truth, and a
  /// clock must not overrule it.
  final bool followEstimates;

  /// When the build started, for the elapsed line. Defaults to first build.
  final DateTime? startedAt;

  /// Test seam: the clock. Defaults to [DateTime.now].
  final DateTime Function()? now;

  /// Colours, so the same stages draw in the platform's light kit and in the
  /// store dashboard's dark one. Defaults are the platform kit.
  final Color? accent;
  final Color? ink;
  final Color? muted;
  final Color? line;

  @override
  State<BuildStagesView> createState() => _BuildStagesViewState();
}

class _BuildStagesViewState extends State<BuildStagesView>
    with SingleTickerProviderStateMixin {
  late final DateTime _started = widget.startedAt ?? _clock();
  Timer? _tick;

  /// The sheen that runs along the segment of the stage that is running now.
  /// It is the only moving thing on the screen, so "which one is happening"
  /// is answered by motion, not by the reader comparing two shades of blue.
  late final AnimationController _sheen = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  DateTime _clock() => (widget.now ?? DateTime.now)();

  /// No stage is running: the build has stopped, so nothing on this view may
  /// move. The last stage is not "running now" just because it is the last.
  bool get _finished => widget.activeIndex < 0;

  @override
  void initState() {
    super.initState();
    if (!_finished) _startTick();
  }

  @override
  void didUpdateWidget(covariant BuildStagesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The build can stop while the view is on screen: the tick that counts the
    // wait has to stop with it, and start again if a new build begins.
    if (_finished) {
      _tick?.cancel();
      _tick = null;
    } else if (_tick == null) {
      _startTick();
    }
  }

  /// One tick a second: the elapsed line is the only thing that changes, and
  /// it must not redraw the whole overlay on every frame.
  void _startTick() {
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    _sheen.dispose();
    super.dispose();
  }

  /// The stage the estimate timeline says we are in, or null when the server
  /// has not sent estimates for every stage before it.
  int? get _estimatedIndex {
    final stages = widget.stages;
    if (stages.isEmpty || !widget.followEstimates) return null;
    if (stages.any((s) => s.estimate == null)) return null;
    var elapsed = _clock().difference(_started);
    for (var i = 0; i < stages.length; i++) {
      final e = stages[i].estimate!;
      if (elapsed < e) return i;
      elapsed -= e;
    }
    return stages.length - 1;
  }

  /// How much is left, from the medians the server sent for the stages that
  /// are still ahead, and whether that number is a floor.
  ///
  /// A stage with no median yet (the server is still collecting samples) makes
  /// the total a lower bound, not a guess: the screen then says «على الأقل»
  /// instead of pretending the missing stage takes no time. With no medians at
  /// all there is no number, and the line falls back to the stage position.
  ({Duration? left, bool atLeast}) get _remaining {
    final stages = widget.stages;
    if (stages.isEmpty || _finished) return (left: null, atLeast: false);
    final active = _active;
    var sum = Duration.zero;
    var known = false;
    var missing = false;
    for (var i = active; i < stages.length; i++) {
      final e = stages[i].estimate;
      if (e == null) {
        missing = true;
      } else {
        sum += e;
        known = true;
      }
    }
    if (!known) return (left: null, atLeast: false);
    // Take off the part of the running stage that has already gone by, but
    // only when every stage before it has a median to measure it against.
    final before = stages.take(active).toList();
    if (active > 0 && before.every((s) => s.estimate != null)) {
      final stageStart = before.fold(Duration.zero, (a, s) => a + s.estimate!);
      final inStage = _clock().difference(_started) - stageStart;
      if (inStage > Duration.zero) {
        final cap = stages[active].estimate ?? inStage;
        sum -= inStage < cap ? inStage : cap;
        if (sum.isNegative) sum = Duration.zero;
      }
    }
    return (left: sum, atLeast: missing);
  }

  int get _active => _finished
      ? -1
      : (_estimatedIndex ?? widget.activeIndex.clamp(0, widget.stages.length - 1));

  /// ١٢٣: the screen is Arabic, so a position reads as a position.
  static String _ar(int n) =>
      '$n'.split('').map((c) {
        const western = '0123456789';
        const eastern = '٠١٢٣٤٥٦٧٨٩';
        final i = western.indexOf(c);
        return i < 0 ? c : eastern[i];
      }).join();

  @override
  Widget build(BuildContext context) {
    final stages = widget.stages;
    if (stages.isEmpty) return const SizedBox.shrink();
    final accent = widget.accent ?? Pui.accent;
    final line = widget.line ?? Pui.line;
    final ink = widget.ink ?? Pui.ink;
    final muted = widget.muted ?? Pui.muted;
    final active = _active;
    final remaining = _remaining;
    final position = _finished
        ? 'خلص — ${_ar(stages.length)} مراحل'
        : 'المرحلة ${_ar(active + 1)} من ${_ar(stages.length)}';
    final left = remaining.left;
    // One line, both facts: where we are, and how much is left when the
    // server's medians allow a number at all.
    final leftText = left == null
        ? null
        : remaining.atLeast
            ? 'فاضل ${_mmss(left)} على الأقل'
            : 'فاضل حوالي ${_mmss(left)}';
    final positionText = leftText == null ? position : '$position · $leftText';
    return Column(
      key: const Key('build.stages'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // How far along this is, said honestly: the stage we are in and how
        // many there are, or the time left once the server sends per-stage
        // medians. Never a percentage nothing backs.
        Text(
          positionText,
          key: const Key('build.position'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: Pui.font,
            fontFamilyFallback: PuiText.fallback,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: muted,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < stages.length; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: _Segment(
                  key: Key('build.segment.$i'),
                  done: _finished || i < active,
                  running: !_finished && i == active,
                  accent: accent,
                  line: line,
                  sheen: _sheen,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < stages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _StageRow(
              key: Key('build.stage.$i'),
              name: stages[i].label,
              estimate: stages[i].estimate,
              state: _finished || i < active
                  ? _StageState.done
                  : i == active
                      ? _StageState.running
                      : _StageState.waiting,
              accent: accent,
              ink: ink,
              muted: muted,
              line: line,
            ),
          ),
        if (!_finished) ...[
          const SizedBox(height: 2),
          Text(
            'شغّال من ${_mmss(_clock().difference(_started))}',
            key: const Key('build.eta'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: Pui.font,
              fontFamilyFallback: PuiText.fallback,
              fontSize: 13,
              color: muted,
            ),
          ),
        ],
      ],
    );
  }
}

/// Minutes and seconds, the way a wait is read.
String _mmss(Duration d) {
  final s = d.inSeconds;
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
}

enum _StageState { done, running, waiting }

class _Segment extends StatelessWidget {
  const _Segment({
    super.key,
    required this.done,
    required this.running,
    required this.accent,
    required this.line,
    required this.sheen,
  });

  final bool done;
  final bool running;
  final Color accent;
  final Color line;
  final Animation<double> sheen;

  @override
  Widget build(BuildContext context) {
    // Three states, three looks: done is solid, the one running is taller and
    // carries a moving sheen, and the ones not started are a thin grey line.
    final height = running ? 9.0 : 6.0;
    if (running) {
      return SizedBox(
        height: height,
        child: AnimatedBuilder(
          animation: sheen,
          builder: (context, _) {
            final t = sheen.value; // 0..1
            final x = -2.0 + 4.0 * t;
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                gradient: LinearGradient(
                  begin: Alignment(x, 0),
                  end: Alignment(x + 1, 0),
                  colors: [
                    accent.withValues(alpha: 0.45),
                    accent,
                    accent.withValues(alpha: 0.45),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            );
          },
        ),
      );
    }
    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: done ? accent : line,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    super.key,
    required this.name,
    required this.state,
    this.estimate,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.line,
  });

  final String name;
  final _StageState state;

  /// How long this stage usually takes, when the server has measured it.
  final Duration? estimate;
  final Color accent;
  final Color ink;
  final Color muted;
  final Color line;

  @override
  Widget build(BuildContext context) {
    final done = state == _StageState.done;
    final running = state == _StageState.running;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: done
              ? DecoratedBox(
                  decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                  child: const Icon(Icons.check, size: 14, color: Color(0xFFFFFFFF)),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: running ? accent.withValues(alpha: 0.12) : null,
                    border: Border.all(
                      color: running ? accent : line,
                      width: running ? 2 : 1.5,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: Pui.font,
              fontFamilyFallback: PuiText.fallback,
              fontSize: 13.5,
              fontWeight: running ? FontWeight.w800 : FontWeight.w500,
              color: done
                  ? muted
                  : running
                      ? ink
                      : muted.withValues(alpha: 0.7),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Text(
            // No median yet is a dash, not empty space: the row keeps its
            // shape and the eye sees that the time is simply not known.
            estimate == null ? '—' : 'المتوقع ${_mmss(estimate!)}',
            style: TextStyle(
              fontFamily: Pui.font,
              fontFamilyFallback: PuiText.fallback,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: estimate != null && running ? accent : muted,
            ),
          ),
        ),
      ],
    );
  }
}
