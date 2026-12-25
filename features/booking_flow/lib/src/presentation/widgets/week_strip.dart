import 'package:app_core/app_core.dart';

import '../../booking_flow_strings.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/booking_availability.dart';
import 'flow_format.dart';

/// Seven hairline day cells with a hairline chevron on each side that moves
/// a week at a time, so any day of the month stays reachable.
///
/// The chevrons are painted shapes, never font glyphs: the app's Arabic font
/// has no arrow characters and a missing glyph draws an empty box.
class WeekStrip extends StatefulWidget {
  const WeekStrip({
    super.key,
    required this.availability,
    required this.selectedDateId,
    required this.onSelect,
  });

  final BookingAvailability availability;
  final String? selectedDateId;
  final ValueChanged<String> onSelect;

  @override
  State<WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<WeekStrip> {
  late int _start = _startForSelection();

  int _startForSelection() {
    final days = widget.availability.days;
    final index = days.indexWhere((d) => d.dateId == widget.selectedDateId);
    if (index < 0) return 0;
    return (index ~/ 7) * 7;
  }

  @override
  void didUpdateWidget(WeekStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.availability != widget.availability) {
      _start = _startForSelection();
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.availability.days;
    final week = days.skip(_start).take(7).toList();
    final canPrev = _start > 0;
    final canNext = _start + 7 < days.length;
    final cells = <Widget>[];
    for (final day in week) {
      if (cells.isNotEmpty) cells.add(const SizedBox(width: 5));
      final selected = day.dateId == widget.selectedDateId;
      final open = !day.closed && day.availableCount > 0;
      cells.add(
        Expanded(
          child: GestureDetector(
            key: Key('booking_flow.day.${day.dateId}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => widget.onSelect(day.dateId),
            child: Container(
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? Midnight.ink : null,
                border: Border.all(
                  color: selected ? Midnight.ink : Midnight.line,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    flowWeekday(day.weekdayLabel),
                    maxLines: 1,
                    style: MidnightType.label.copyWith(
                      fontSize: 11,
                      height: 1.15,
                      color: selected
                          ? Midnight.bg
                          : open
                          ? Midnight.muted
                          : Midnight.label,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    AppMoney.normalizeDigits(day.dayNum),
                    style: MidnightType.bodyStrong.copyWith(
                      height: 1.15,
                      color: selected
                          ? Midnight.bg
                          : open
                          ? Midnight.ink
                          : Midnight.label,
                      decoration: day.closed
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _WeekArrow(
            key: const Key('booking_flow.week.prev'),
            tipRight: true,
            enabled: canPrev,
            onTap: () => setState(() => _start -= 7),
          ),
          const SizedBox(width: 4),
          Expanded(child: Row(children: cells)),
          const SizedBox(width: 4),
          _WeekArrow(
            key: const Key('booking_flow.week.next'),
            tipRight: false,
            enabled: canNext,
            onTap: () => setState(() => _start += 7),
          ),
        ],
      ),
    );
  }
}

class _WeekArrow extends StatelessWidget {
  const _WeekArrow({
    super.key,
    required this.tipRight,
    required this.enabled,
    required this.onTap,
  });

  final bool tipRight;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: tipRight
        ? BookingFlowStrings.forAppLanguage.lastWeek
        : BookingFlowStrings.forAppLanguage.nextWeek,
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        width: 26,
        height: 52,
        decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
        child: CustomPaint(
          painter: _ChevronPainter(
            tipRight: tipRight,
            color: enabled ? Midnight.ink : Midnight.label,
          ),
        ),
      ),
    ),
  );
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter({required this.tipRight, required this.color});

  final bool tipRight;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    const half = 3.5;
    final tip = tipRight ? cx + half : cx - half;
    final back = tipRight ? cx - half : cx + half;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(back, cy - half - 1)
      ..lineTo(tip, cy)
      ..lineTo(back, cy + half + 1);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.tipRight != tipRight || old.color != color;
}
