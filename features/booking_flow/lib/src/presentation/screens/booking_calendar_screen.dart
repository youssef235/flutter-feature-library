import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import 'booking_slots_screen.dart';

/// The calendar step in the Atelier language: a hairline date strip, the
/// selected day's facts as hairline rows and one filled action. Arabic-first
/// RTL, pure UI (rule 12).
class BookingCalendarScreen extends StatelessWidget {
  const BookingCalendarScreen({
    super.key,
    required this.config,
    required this.userId,
  });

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
              child: Material(
                key: const Key('booking_flow.toSlots'),
                color: Midnight.accent,
                borderRadius: BorderRadius.circular(2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(2),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: BookingSlotsScreen(
                          config: config,
                          userId: userId,
                        ),
                      ),
                    ),
                  ),
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: Text(
                        'اختار الفترة — $label',
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.bg,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'اختار الموعد'),
            Expanded(
              child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
                builder: (context, state) {
                  final availability = state.availability;
                  if (state.status != BookingFlowStatus.ready ||
                      availability == null) {
                    if (state.status == BookingFlowStatus.failure) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.errorMessage ?? 'حصل خطأ',
                              style: MidnightType.body.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () =>
                                  context.read<BookingFlowCubit>().retry(),
                              child: Text(
                                'حاول تاني',
                                style: MidnightType.bodyStrong.copyWith(
                                  color: Midnight.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        child: Row(
                          children: [
                            Text(
                              availability.monthLabel,
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'الخطوة ٢ من ٣',
                              style: MidnightType.label.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _DateStrip(availability: availability, state: state),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            _SelectedDayFacts(
                              availability: availability,
                              state: state,
                            ),
                            if (_closedNote(availability).isNotEmpty) ...[
                              const SizedBox(height: 14),
                              Text(
                                _closedNote(availability),
                                style: MidnightType.body.copyWith(
                                  fontSize: 10.5,
                                  color: Midnight.muted,
                                  height: 1.6,
                                ),
                              ),
                            ],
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

/// The weekly closed-day note, derived from the same days the strip draws so
/// the two can never disagree.
String _closedNote(BookingAvailability availability) {
  final closed = availability.days.where((d) => d.closed).toList();
  if (closed.isEmpty) return '';
  final first = closed.first;
  return 'يوم ${first.weekdayLabel} ${first.dayNum} الصالون مقفول — إجازة أسبوعية';
}

/// The date strip: seven hairline cells, the chosen one filled with ink.
class _DateStrip extends StatelessWidget {
  const _DateStrip({required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    final cells = <Widget>[];
    for (final day in availability.days.take(7)) {
      if (cells.isNotEmpty) cells.add(const SizedBox(width: 6));
      final selected = day.dateId == state.selectedDateId;
      final open = !day.closed && day.availableCount > 0;
      cells.add(
        Expanded(
          child: GestureDetector(
            key: Key('booking_flow.day.${day.dateId}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => cubit.selectDay(day.dateId),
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
                    day.weekdayLabel,
                    style: MidnightType.label.copyWith(
                      height: 1.2,
                      color: selected
                          ? Midnight.bg
                          : open
                          ? Midnight.muted
                          : Midnight.label,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    day.dayNum,
                    style: MidnightType.bodyStrong.copyWith(
                      height: 1.2,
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
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: cells),
    );
  }
}

class _SelectedDayFacts extends StatelessWidget {
  const _SelectedDayFacts({required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final days = availability.days;
    final selected = days
        .where((d) => d.dateId == state.selectedDateId)
        .firstOrNull;
    if (selected == null) return const SizedBox.shrink();
    final selectedIndex = days.indexOf(selected);
    final next = days
        .skip(selectedIndex + 1)
        .where((d) => !d.closed && d.availableCount > 0)
        .firstOrNull;
    return Column(
      children: [
        _FactRow(
          'اليوم المختار',
          '${selected.weekdayLabel} ${selected.dayNum}',
        ),
        _FactRow(
          'الفترات المتاحة',
          '${flowArabicDigits('${selected.availableCount}')} فترات',
        ),
        _FactRow(
          'أقرب موعد تاني',
          next == null ? '—' : '${next.weekdayLabel} ${next.dayNum}',
        ),
      ],
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Text(
          label,
          style: MidnightType.body.copyWith(
            fontSize: 11,
            color: Midnight.muted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: MidnightType.bodyStrong.copyWith(
            color: Midnight.ink,
            fontFeatures: MidnightType.tabular,
          ),
        ),
      ],
    ),
  );
}
