import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import 'booking_slots_screen.dart';

const Color _sky = Color(0xFF38BDF8);

/// The calendar step (design b4): the month grid with the open days
/// marked, the اليوم المختار info cards and the اختار الفترة CTA.
/// Arabic-first RTL, pure UI (rule 12).
class BookingCalendarScreen extends StatelessWidget {
  const BookingCalendarScreen(
      {super.key, required this.config, required this.userId});

  final BookingFlowConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      bottom: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final cubit = context.read<BookingFlowCubit>();
          final label = cubit.selectedDateLabel;
          if (state.status != BookingFlowStatus.ready || label == null) {
            return const SizedBox.shrink();
          }
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: GradientButton(
                tint: MidnightTint.sky,
                label: 'اختار الفترة — $label',
                onPressed: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => BlocProvider.value(
                      value: cubit,
                      child:
                          BookingSlotsScreen(config: config, userId: userId)),
                )),
              ),
            ),
          );
        },
      ),
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'اختار اليوم'),
            Expanded(
              child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
                builder: (context, state) {
                  final availability = state.availability;
                  if (state.status != BookingFlowStatus.ready ||
                      availability == null) {
                    if (state.status == BookingFlowStatus.failure) {
                      return Center(
                          child: Text(state.errorMessage ?? 'حصل خطأ',
                              style: const TextStyle(color: Midnight.muted)));
                    }
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      _MonthGrid(availability: availability, state: state),
                      const SizedBox(height: 12),
                      _SelectedDayCard(
                          availability: availability, state: state),
                      const SizedBox(height: 12),
                      GlassCard(
                        radius: 15,
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          children: [
                            Expanded(
                                child: Text(availability.closedNote,
                                    style: const TextStyle(
                                        color: Midnight.label,
                                        fontSize: 11))),
                            const SizedBox(width: 8),
                            const Icon(Icons.schedule,
                                size: 16, color: _sky),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    final byDayNum = <int, BookingDay>{
      for (final d in availability.days)
        int.parse(_westernDigits(d.dayNum)): d,
    };
    // نوفمبر ٢٠٢٦ starts on أحد and has ٣٠ days (design b4).
    final cells = <Widget>[
      for (var d = 1; d <= 30; d++)
        _DayCell(
          dayNum: d,
          day: byDayNum[d],
          past: d < 26,
          selected: byDayNum[d]?.dateId == state.selectedDateId,
          onTap: () => cubit.selectDay(byDayNum[d]!.dateId),
        ),
    ];
    Widget navBtn(IconData icon) => Container(
          width: 28,
          height: 28,
          margin: const EdgeInsetsDirectional.only(start: 6),
          decoration: BoxDecoration(
              color: Midnight.glass2,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: Midnight.line)),
          child: Icon(icon, size: 15, color: Midnight.ink),
        );
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(availability.monthLabel,
                  style: const TextStyle(
                      color: Midnight.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w900)),
              const Spacer(),
              navBtn(Icons.chevron_right),
              navBtn(Icons.chevron_left),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final w in availability.weekdays)
                Expanded(
                  child: Center(
                    child: Text(w,
                        style: const TextStyle(
                            fontSize: 9.5, color: Midnight.muted)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: cells,
          ),
        ],
      ),
    );
  }

  static String _westernDigits(String value) {
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    return value.split('').map((c) {
      final i = eastern.indexOf(c);
      return i < 0 ? c : '$i';
    }).join();
  }
}


class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.dayNum,
    required this.day,
    required this.past,
    required this.selected,
    required this.onTap,
  });

  final int dayNum;
  final BookingDay? day;
  final bool past;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final closed = day?.closed ?? false;
    final enabled = !past && day != null && !closed;
    final label = flowArabicDigits('$dayNum');
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        decoration: BoxDecoration(
          gradient: selected ? MidnightTint.sky.gradient : null,
          color: selected
              ? null
              : enabled
                  ? Midnight.glass2
                  : null,
          borderRadius: BorderRadius.circular(12),
          border: enabled && !selected
              ? Border.all(color: Midnight.line)
              : null,
          boxShadow: selected
              ? const [
                  BoxShadow(
                      color: Color(0x6638BDF8),
                      blurRadius: 14,
                      offset: Offset(0, 4))
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
              color: selected
                  ? const Color(0xFF082F49)
                  : enabled
                      ? Midnight.ink
                      : const Color(0xFF4A5470),
              decoration: closed ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedDayCard extends StatelessWidget {
  const _SelectedDayCard(
      {required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final days = availability.days;
    final selected = days
        .where((d) => d.dateId == state.selectedDateId)
        .firstOrNull;
    if (selected == null) return const SizedBox.shrink();
    // أقرب موعد تاني: the first open day after the selected one.
    final selectedIndex = days.indexOf(selected);
    final next = days
        .skip(selectedIndex + 1)
        .where((d) => !d.closed && d.availableCount > 0)
        .firstOrNull;
    return Row(
      children: [
        Expanded(
          child: _InfoTile(
              title: 'اليوم المختار',
              value: '${selected.weekdayLabel} ${selected.dayNum}'),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _InfoTile(
            title: 'الفترات المتاحة',
            value: '${flowArabicDigits('${selected.availableCount}')} فترات',
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _InfoTile(
            title: 'أقرب موعد تاني',
            value: next == null ? '—' : '${next.weekdayLabel} ${next.dayNum}',
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 15,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      child: Column(
        children: [
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Midnight.muted, fontSize: 9)),
          const SizedBox(height: 6),
          Text(value,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: _sky, fontSize: 13, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}
