import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import 'booking_confirm_screen.dart';

Color get _sky => MidnightTint.sky.acc;
Color get _skyInk => MidnightTint.sky.ink;

/// The slot step (design b5): the day strip, the الصبح / بليل slot
/// sections with محجوز slots disabled, the selection summary card and
/// the تأكيد الموعد CTA.
class BookingSlotsScreen extends StatelessWidget {
  const BookingSlotsScreen({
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
          final timeLabel = state.selectedTimeLabel;
          final dateLabel = cubit.selectedDateLabel;
          final error = state.errorMessage;
          final errorText = error == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: SemanticColors.danger,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                );
          if (state.status == BookingFlowStatus.rescheduled) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GlassCard(
                      radius: 17,
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'تم تغيير ميعاد الحجز.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Midnight.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GradientButton(
                      tint: MidnightTint.sky,
                      label: 'تمام',
                      onPressed: cubit.finish,
                    ),
                  ],
                ),
              ),
            );
          }
          if (timeLabel == null || dateLabel == null) {
            return errorText ?? const SizedBox.shrink();
          }
          final day = state.availability?.days
              .where((d) => d.dateId == state.selectedDateId)
              .firstOrNull;
          final period = day?.slots
              .where((s) => s.timeLabel == timeLabel)
              .firstOrNull
              ?.period;
          final periodLabel = period == 'morning' ? 'صباحًا' : 'مساءً';
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (errorText != null) errorText,
                  GlassCard(
                    radius: 17,
                    padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.packageName} — ${state.specialistName}',
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$dateLabel — $timeLabel $periodLabel${state.durationMin > 0 ? ' — ${flowArabicDuration(state.durationMin)}' : ''}',
                                style: TextStyle(
                                  color: Midnight.muted,
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          flowArabicPrice(state.priceEgp),
                          style: TextStyle(
                            color: _sky,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GradientButton(
                    tint: MidnightTint.sky,
                    label: state.isReschedule
                        ? (state.rescheduling
                              ? 'بنأجّل...'
                              : 'تأكيد الموعد الجديد')
                        : 'تأكيد الموعد',
                    onPressed: () {
                      if (state.isReschedule) {
                        if (!state.rescheduling) cubit.reschedule(userId);
                        return;
                      }
                      cubit.confirmSlot();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => BlocProvider.value(
                            value: cubit,
                            child: BookingConfirmScreen(
                              config: config,
                              userId: userId,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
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
                  if (availability == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final day = availability.days
                      .where((d) => d.dateId == state.selectedDateId)
                      .firstOrNull;
                  final allBooked =
                      day != null &&
                      day.slots.isNotEmpty &&
                      day.slots.every((s) => !s.available);
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      _DayStrip(availability: availability, state: state),
                      const SizedBox(height: 18),
                      if (day == null || day.slots.isEmpty || allBooked)
                        _NoSlotsNote(
                          closed: day?.closed ?? false,
                          allBooked: allBooked,
                        ),
                      if (day != null) ...[
                        _SlotSection(
                          title: 'الصبح',
                          period: 'morning',
                          day: day,
                          state: state,
                        ),
                        _SlotSection(
                          title: 'بليل',
                          period: 'night',
                          day: day,
                          state: state,
                        ),
                      ],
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

class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.availability, required this.state});

  final BookingAvailability availability;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    return SizedBox(
      height: 78,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final day in availability.days)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: GestureDetector(
                onTap: day.closed ? null : () => cubit.selectDay(day.dateId),
                child: Container(
                  width: 58,
                  decoration: BoxDecoration(
                    gradient: day.dateId == state.selectedDateId
                        ? MidnightTint.sky.gradient
                        : null,
                    color: day.dateId == state.selectedDateId
                        ? null
                        : Midnight.glass,
                    borderRadius: BorderRadius.circular(15),
                    border: day.dateId == state.selectedDateId
                        ? null
                        : Border.all(color: Midnight.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        day.weekdayLabel,
                        style: TextStyle(
                          fontSize: 11,
                          color: day.dateId == state.selectedDateId
                              ? _skyInk
                              : Midnight.muted,
                          decoration: day.closed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        day.dayNum,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: day.dateId == state.selectedDateId
                              ? _skyInk
                              : day.closed
                              ? const Color(0xFF4A5470)
                              : Midnight.ink,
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
        ],
      ),
    );
  }
}

/// Shown instead of the slot sections when the chosen day has nothing to
/// pick: closed, no slots at all, or every slot already booked.
class _NoSlotsNote extends StatelessWidget {
  const _NoSlotsNote({required this.closed, required this.allBooked});

  final bool closed;
  final bool allBooked;

  @override
  Widget build(BuildContext context) {
    final text = closed
        ? 'الصالون مقفول في اليوم ده. اختار يوم تاني.'
        : allBooked
        ? 'كل المواعيد في اليوم ده محجوزة. جرّب يوم تاني.'
        : 'مفيش مواعيد متاحة في اليوم ده. جرّب يوم تاني.';
    return Container(
      key: const Key('no_slots_state'),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: Midnight.glass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Midnight.line),
      ),
      child: Row(
        children: [
          Icon(Icons.event_busy, size: 20, color: Midnight.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: Midnight.ink,
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w600,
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
    final slots = day.slots.where((s) => s.period == period).toList();
    if (slots.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < slots.length; i += 3) {
      final chunk = slots.skip(i).take(3).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: Row(
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: 9),
                Expanded(
                  child: c < chunk.length
                      ? _SlotTile(
                          slot: chunk[c],
                          selected:
                              chunk[c].timeLabel == state.selectedTimeLabel,
                          onTap: () => cubit.selectSlot(chunk[c].timeLabel),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: Text(
              title,
              style: TextStyle(
                color: Midnight.ink,
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            ),
          ),
          ...rows,
        ],
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    required this.slot,
    required this.selected,
    required this.onTap,
  });

  final BookingSlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final booked = !slot.available;
    return GestureDetector(
      onTap: booked ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 17),
        decoration: BoxDecoration(
          gradient: selected ? MidnightTint.sky.gradient : null,
          color: selected
              ? null
              : booked
              ? const Color(0x0FFFFFFF)
              : Midnight.glass,
          borderRadius: BorderRadius.circular(15),
          border: selected ? null : Border.all(color: Midnight.line),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: MidnightTint.sky.acc.withValues(alpha: 0.349),
                    blurRadius: 14,
                    offset: Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Text(
              slot.timeLabel,
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w900,
                color: selected
                    ? _skyInk
                    : booked
                    ? const Color(0xFF4A5470)
                    : Midnight.ink,
                decoration: booked ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              booked ? 'محجوز' : 'متاح',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: booked ? FontWeight.w700 : FontWeight.w600,
                color: selected
                    ? _skyInk
                    : booked
                    ? const Color(0xFF8A93A8)
                    : Midnight.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
