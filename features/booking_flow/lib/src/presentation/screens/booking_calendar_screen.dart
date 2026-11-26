import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import 'booking_slots_screen.dart';

/// The calendar step (design b4): the month grid with the open days
/// marked, the اليوم المختار info card and the اختار الفترة CTA.
/// Arabic-first RTL, pure UI (rule 12).
class BookingCalendarScreen extends StatelessWidget {
  const BookingCalendarScreen(
      {super.key, required this.config, required this.userId});

  final BookingFlowConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('اختار اليوم')),
        body: SafeArea(
          child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
            builder: (context, state) {
              final availability = state.availability;
              if (state.status != BookingFlowStatus.ready ||
                  availability == null) {
                if (state.status == BookingFlowStatus.failure) {
                  return Center(
                      child: Text(state.errorMessage ?? 'حصل خطأ'));
                }
                return const Center(child: CircularProgressIndicator());
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _MonthGrid(availability: availability, state: state),
                  const SizedBox(height: 12),
                  _SelectedDayCard(
                      availability: availability, state: state),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.event_busy, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(availability.closedNote,
                                  style:
                                      const TextStyle(fontSize: 12))),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar:
            BlocBuilder<BookingFlowCubit, BookingFlowState>(
          builder: (context, state) {
            final cubit = context.read<BookingFlowCubit>();
            final label = cubit.selectedDateLabel;
            if (state.status != BookingFlowStatus.ready || label == null) {
              return const SizedBox.shrink();
            }
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: BookingSlotsScreen(config: config, userId: userId)),
                  )),
                  child: Text('اختار الفترة — $label'),
                ),
              ),
            );
          },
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(availability.monthLabel,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (final w in availability.weekdays)
                  Expanded(
                    child: Center(
                      child: Text(w,
                          style: const TextStyle(
                              fontSize: 10, color: Colors.grey)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: cells,
            ),
          ],
        ),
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
    return AspectRatio(
      aspectRatio: 1,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF0F766E)
                : enabled
                    ? const Color(0xFF0F766E).withValues(alpha: 0.08)
                    : null,
            borderRadius: BorderRadius.circular(10),
            border: enabled
                ? Border.all(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.35))
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight:
                    selected ? FontWeight.w900 : FontWeight.w600,
                color: selected ? Colors.white : null,
                decoration: closed ? TextDecoration.lineThrough : null,
              ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('اليوم المختار',
                style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 4),
            Text('${selected.weekdayLabel} ${selected.dayNum}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _InfoTile(
                    title: 'الفترات المتاحة',
                    value:
                        '${flowArabicDigits('${selected.availableCount}')} فترات',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _InfoTile(
                    title: 'أقرب موعد تاني',
                    value: next == null
                        ? '—'
                        : '${next.weekdayLabel} ${next.dayNum}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F766E).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(title,
              style:
                  const TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 14)),
        ],
      ),
    );
  }
}
