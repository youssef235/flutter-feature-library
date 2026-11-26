import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import 'booking_confirm_screen.dart';

/// The slot step (design b5): the day strip, the الصبح / بليل slot
/// sections with محجوز slots disabled, the selection summary card and
/// the تأكيد الموعد CTA.
class BookingSlotsScreen extends StatelessWidget {
  const BookingSlotsScreen(
      {super.key, required this.config, required this.userId});

  final BookingFlowConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('اختار الموعد')),
        body: SafeArea(
          child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
            builder: (context, state) {
              final availability = state.availability;
              if (availability == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final day = availability.days
                  .where((d) => d.dateId == state.selectedDateId)
                  .firstOrNull;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _DayStrip(
                      availability: availability, state: state),
                  const SizedBox(height: 12),
                  if (day != null) ...[
                    _SlotSection(
                        title: 'الصبح',
                        period: 'morning',
                        day: day,
                        state: state),
                    const SizedBox(height: 12),
                    _SlotSection(
                        title: 'بليل',
                        period: 'night',
                        day: day,
                        state: state),
                  ],
                ],
              );
            },
          ),
        ),
        bottomNavigationBar:
            BlocBuilder<BookingFlowCubit, BookingFlowState>(
          builder: (context, state) {
            final cubit = context.read<BookingFlowCubit>();
            final timeLabel = state.selectedTimeLabel;
            final dateLabel = cubit.selectedDateLabel;
            if (timeLabel == null || dateLabel == null) {
              return const SizedBox.shrink();
            }
            final day = state.availability?.days
                .where((d) => d.dateId == state.selectedDateId)
                .firstOrNull;
            final period = day?.slots
                .where((s) => s.timeLabel == timeLabel)
                .firstOrNull
                ?.period;
            final periodLabel =
                period == 'morning' ? 'صباحًا' : 'مساءً';
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                '${state.packageName} — ${state.specialistName}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14)),
                            const SizedBox(height: 4),
                            Text(
                                '$dateLabel — $timeLabel $periodLabel — ${flowArabicDuration(state.durationMin)}',
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(flowArabicPrice(state.priceEgp),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: Color(0xFF0F766E))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          cubit.confirmSlot();
                          Navigator.of(context)
                              .push(MaterialPageRoute<void>(
                            builder: (_) => BlocProvider.value(
                                value: cubit,
                                child: BookingConfirmScreen(config: config, userId: userId)),
                          ));
                        },
                        child: const Text('تأكيد الموعد'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    return SizedBox(
      height: 64,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final day in availability.days)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: InkWell(
                onTap: day.closed
                    ? null
                    : () => cubit.selectDay(day.dateId),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 56,
                  decoration: BoxDecoration(
                    color: day.dateId == state.selectedDateId
                        ? const Color(0xFF0F766E)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF0F766E)
                            .withValues(alpha: 0.35)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(day.weekdayLabel,
                          style: TextStyle(
                              fontSize: 10,
                              color: day.dateId ==
                                      state.selectedDateId
                                  ? Colors.white70
                                  : Colors.grey,
                              decoration: day.closed
                                  ? TextDecoration.lineThrough
                                  : null)),
                      const SizedBox(height: 2),
                      Text(day.dayNum,
                          style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 16,
                              color: day.dateId ==
                                      state.selectedDateId
                                  ? Colors.white
                                  : null,
                              decoration: day.closed
                                  ? TextDecoration.lineThrough
                                  : null)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlotSection extends StatelessWidget {
  const _SlotSection({
    required this.title,
    required this.period,
    required this.day,
    required this.state,
  });

  final String title;
  final String period;
  final BookingDay day;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    final slots =
        day.slots.where((s) => s.period == period).toList();
    if (slots.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            for (final slot in slots)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                onTap: slot.available
                    ? () => cubit.selectSlot(slot.timeLabel)
                    : null,
                leading: Icon(
                  slot.timeLabel == state.selectedTimeLabel
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: slot.available
                      ? const Color(0xFF0F766E)
                      : Colors.grey,
                ),
                title: Text(slot.timeLabel,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: slot.available ? null : Colors.grey)),
                trailing: Text(
                  slot.available ? 'متاح' : 'محجوز',
                  style: TextStyle(
                      fontSize: 12,
                      color:
                          slot.available ? Colors.green : Colors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
