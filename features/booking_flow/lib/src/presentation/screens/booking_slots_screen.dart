import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../domain/entities/booking_availability.dart';
import '../../booking_flow_strings.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';
import '../widgets/week_strip.dart';
import 'booking_confirm_screen.dart';

/// The slot step in the Atelier language: the seven-day hairline strip, the
/// الصبح / بليل slot cells with محجوز ones disabled, the picked slot as
/// hairline rows and one filled action.
class BookingSlotsScreen extends StatelessWidget {
  const BookingSlotsScreen({
    super.key,
    required this.config,
    required this.userId,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final BookingFlowStrings? strings;

  final BookingFlowConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingFlowStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      bottom: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          final cubit = context.read<BookingFlowCubit>();
          final timeLabel = state.selectedTimeLabel;
          final dateLabel = cubit.selectedDateLabel;
          final error = state.errorMessage;
          if (state.status == BookingFlowStatus.rescheduled) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      s.slotChanged,
                      textAlign: TextAlign.center,
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _FilledAction(label: s.ok, onTap: cubit.finish),
                  ],
                ),
              ),
            );
          }
          if (timeLabel == null || dateLabel == null) {
            return error == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    child: Text(
                      error,
                      textAlign: TextAlign.center,
                      style: MidnightType.body.copyWith(
                        color: SemanticColors.danger,
                      ),
                    ),
                  );
          }
          final day = state.availability?.days
              .where((d) => d.dateId == state.selectedDateId)
              .firstOrNull;
          final slot = day?.slots
              .where((s) => s.timeLabel == timeLabel)
              .firstOrNull;
          // The server's own word for the half of the day wins; the app only
          // words it when the server sent none.
          final when = flowArabicSlot(
            dateLabel,
            timeLabel,
            slot?.period ?? '',
            periodLabel: slot?.periodLabel ?? '',
          );
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        error,
                        textAlign: TextAlign.center,
                        style: MidnightType.body.copyWith(
                          color: SemanticColors.danger,
                        ),
                      ),
                    ),
                  _SummaryRow(
                    '${state.packageName} — ${state.specialistName}',
                    flowArabicPrice(state.priceEgp),
                  ),
                  _SummaryRow(
                    when,
                    state.durationMin > 0
                        ? flowArabicDuration(state.durationMin)
                        : '',
                  ),
                  const SizedBox(height: 10),
                  _FilledAction(
                    label: state.isReschedule
                        ? (state.rescheduling
                              ? s.rescheduling
                              : s.confirmNewSlot)
                        : s.confirmSlot,
                    onTap: () {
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
            MidnightAppBar(title: s.chooseSlot),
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
                    padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                        child: Row(
                          children: [
                            Text(
                              AppMoney.normalizeDigits(
                                availability.monthLabel,
                              ),
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              s.step2of3,
                              style: MidnightType.label.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      WeekStrip(
                        availability: availability,
                        selectedDateId: state.selectedDateId,
                        onSelect: (dateId) =>
                            context.read<BookingFlowCubit>().selectDay(dateId),
                      ),
                      if (_closedNote(availability, s).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                          child: Text(
                            _closedNote(availability, s),
                            style: MidnightType.body.copyWith(
                              fontSize: 11,
                              color: Midnight.muted,
                              height: 1.6,
                            ),
                          ),
                        ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // A closed day is closed even when the payload
                            // still carries its usual slots: measured live on
                            // the clinic preview, Saturday read «المكان مقفول
                            // — إجازة أسبوعية» and still offered ١٠:٠٠, ١١:٠٠…
                            if (day == null ||
                                (day.closed) ||
                                day.slots.isEmpty ||
                                allBooked)
                              _NoSlotsNote(
                                s: s,
                                closed: day?.closed ?? false,
                                allBooked: allBooked,
                              ),
                            if (day != null && !day.closed) ...[
                              _SlotSection(
                                s: s,
                                title: s.morning,
                                period: 'morning',
                                day: day,
                                state: state,
                              ),
                              _SlotSection(
                                s: s,
                                title: s.evening,
                                period: 'night',
                                day: day,
                                state: state,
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
String _closedNote(
  BookingAvailability availability, [
  BookingFlowStrings? strings,
]) {
  final closed = availability.days.where((d) => d.closed).toList();
  if (closed.isEmpty) return '';
  final first = closed.first;
  return (strings ?? BookingFlowStrings.forAppLanguage).closedWeek(
    flowWeekday(first.weekdayLabel),
    AppMoney.normalizeDigits(first.dayNum),
  );
}

/// A slot label ("١٠:٣٠") as minutes from midnight, so the cells read in
/// clock order from right to left.
int _slotMinutes(String label) {
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final western = label.split('').map((c) {
    final i = eastern.indexOf(c);
    return i < 0 ? c : '$i';
  }).join();
  final parts = western.split(':');
  final hour = int.tryParse(parts.first.trim()) ?? 0;
  final minute = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;
  return hour * 60 + minute;
}

/// One filled action bar in the Atelier language.
class _FilledAction extends StatelessWidget {
  const _FilledAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Midnight.action,
    borderRadius: BorderRadius.circular(2),
    child: InkWell(
      borderRadius: BorderRadius.circular(2),
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Center(
          child: Text(
            label,
            style: MidnightType.bodyStrong.copyWith(color: Midnight.bg),
          ),
        ),
      ),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: MidnightType.body.copyWith(color: Midnight.ink),
          ),
        ),
        if (value.isNotEmpty)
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

/// Shown instead of the slot sections when the chosen day has nothing to
/// pick: closed, no slots at all, or every slot already booked.
class _NoSlotsNote extends StatelessWidget {
  const _NoSlotsNote({required this.closed, required this.allBooked, this.s});

  final bool closed;
  final bool allBooked;

  /// Null reads the app's own language.
  final BookingFlowStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? BookingFlowStrings.forAppLanguage;
    final title = closed
        ? t.closedThatDay
        : allBooked
        ? t.allBooked
        : t.noSlots;
    return Container(
      key: const Key('no_slots_state'),
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
          const SizedBox(height: 8),
          Text(
            (s ?? BookingFlowStrings.forAppLanguage).pickAnotherDay,
            textAlign: TextAlign.center,
            style: MidnightType.body.copyWith(color: Midnight.muted),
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
    this.s,
  });

  /// Null reads the app's own language.
  final BookingFlowStrings? s;

  final String title;
  final String period;
  final BookingDay day;
  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    final slots = day.slots.where((s) => s.period == period).toList()
      ..sort(
        (a, b) =>
            _slotMinutes(a.timeLabel).compareTo(_slotMinutes(b.timeLabel)),
      );
    if (slots.isEmpty) return const SizedBox.shrink();
    final rows = <Widget>[];
    for (var i = 0; i < slots.length; i += 3) {
      final chunk = slots.skip(i).take(3).toList();
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              for (var c = 0; c < 3; c++) ...[
                if (c > 0) const SizedBox(width: 8),
                Expanded(
                  child: c < chunk.length
                      ? _SlotTile(
                          s: s,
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
            padding: const EdgeInsets.only(bottom: 10, top: 4),
            child: Text(
              title,
              style: MidnightType.section.copyWith(color: Midnight.ink),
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
    this.s,
  });

  /// Null reads the app's own language.
  final BookingFlowStrings? s;

  final BookingSlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final booked = !slot.available;
    return GestureDetector(
      // The time is the server's own label, so a walk can name the slot it
      // pressed instead of guessing an index.
      key: Key('booking_flow.slot.${slot.timeLabel}'),
      onTap: booked ? null : onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? Midnight.ink : null,
          border: Border.all(color: selected ? Midnight.ink : Midnight.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              // The server writes the clock in Arabic digits; a time follows
              // the app's language.
              AppMoney.normalizeDigits(slot.timeLabel),
              style: MidnightType.bodyStrong.copyWith(
                height: 1.2,
                color: selected
                    ? Midnight.bg
                    : booked
                    ? Midnight.label
                    : Midnight.ink,
                decoration: booked ? TextDecoration.lineThrough : null,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              booked
                  ? (s ?? BookingFlowStrings.forAppLanguage).booked
                  : (s ?? BookingFlowStrings.forAppLanguage).available,
              style: MidnightType.label.copyWith(
                height: 1.2,
                color: selected
                    ? Midnight.bg
                    : booked
                    ? Midnight.label
                    : Midnight.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
