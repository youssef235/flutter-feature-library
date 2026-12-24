import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_payment_strings.dart';
import '../cubit/booking_payment_cubit.dart';

/// The deposit step: the booking it belongs to, one figure, the rest on
/// arrival, and one action - all in one card, so a money screen reads as a
/// summary and not as two lines on an empty page.
///
/// The figure is the server's own deposit for the confirmed booking. The
/// screen never computes it and never says paid before the server does.
class BookingPaymentScreen extends StatelessWidget {
  const BookingPaymentScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final BookingPaymentStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? BookingPaymentStrings.forAppLanguage;
    return BlocBuilder<BookingPaymentCubit, BookingPaymentState>(
      builder: (context, state) {
        final cubit = context.read<BookingPaymentCubit>();
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: AppFrame(
            child: SafeArea(
              child: Column(
                children: [
                  // A money screen still has to let the customer change
                  // their mind: the bar carries the way back.
                  MidnightAppBar(title: s.title),
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: MidnightSpace.x4,
                          vertical: MidnightSpace.x4,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                s.bookingNumber(
                                  arabicDigits(state.bookingNumber),
                                ),
                                style: MidnightType.meta.copyWith(
                                  color: Midnight.muted,
                                ),
                              ),
                              const SizedBox(height: MidnightSpace.x4),
                              _Card(state: state, cubit: cubit, s: s),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// «30» in the app's own digits.
String arabicDigits(String value) {
  const western = '0123456789';
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final out = StringBuffer();
  for (final rune in value.runes) {
    final ch = String.fromCharCode(rune);
    final i = western.indexOf(ch);
    out.write(i == -1 ? ch : eastern[i]);
  }
  return out.toString();
}

String egp(int minor) {
  final whole = minor ~/ 100;
  final cents = minor % 100;
  return arabicDigits(
    cents == 0 ? '$whole' : '$whole.${cents.toString().padLeft(2, '0')}',
  );
}

final class _Card extends StatelessWidget {
  const _Card({required this.state, required this.cubit, this.s});

  final BookingPaymentState state;
  final BookingPaymentCubit cubit;

  /// Null reads the app's own language.
  final BookingPaymentStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? BookingPaymentStrings.forAppLanguage;
    final when = [
      state.dateLabel,
      state.timeLabel,
    ].where((v) => v.isNotEmpty).join(' — ');
    final rows = <(String, String)>[
      if (state.serviceName.isNotEmpty) (t.service, state.serviceName),
      if (state.specialistName.isNotEmpty) (t.specialist, state.specialistName),
      if (state.venueName.isNotEmpty) (t.venue, state.venueName),
      if (when.isNotEmpty) (t.slot, when),
    ];
    return Container(
      padding: const EdgeInsets.all(MidnightSpace.x4),
      decoration: BoxDecoration(
        color: Midnight.surface,
        border: Border.all(color: Midnight.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows) ...[
            _Row(label: label, value: value, muted: true),
            const SizedBox(height: MidnightSpace.x2),
          ],
          if (rows.isNotEmpty) ...[
            const SizedBox(height: MidnightSpace.x2),
            Divider(color: Midnight.line, height: 1),
            const SizedBox(height: MidnightSpace.x4),
          ],
          _Row(
            label: t.depositDueNow,
            value: '${egp(state.payNowEgp * 100)} ج.م',
            strong: true,
          ),
          if (state.remainingEgp > 0) ...[
            const SizedBox(height: MidnightSpace.x3),
            _Row(
              label: t.restOnArrival,
              value: '${egp(state.remainingEgp * 100)} ج.م',
              muted: true,
            ),
          ],
          const SizedBox(height: MidnightSpace.x4),
          _Status(state: state, s: s),
          const SizedBox(height: MidnightSpace.x4),
          _Action(state: state, cubit: cubit, s: s),
        ],
      ),
    );
  }
}

final class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.strong = false,
    this.muted = false,
  });

  final String label;
  final String value;
  final bool strong;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? MidnightType.price.copyWith(color: Midnight.action)
        : MidnightType.body.copyWith(
            color: muted ? Midnight.muted : Midnight.ink,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: MidnightType.meta.copyWith(color: Midnight.muted),
          ),
        ),
        const SizedBox(width: MidnightSpace.x3),
        Flexible(
          child: Text(value, textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}

final class _Action extends StatelessWidget {
  const _Action({required this.state, required this.cubit, this.s});

  final BookingPaymentState state;
  final BookingPaymentCubit cubit;

  /// Null reads the app's own language.
  final BookingPaymentStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? BookingPaymentStrings.forAppLanguage;
    if (state.status == BookingPaymentStatus.nothingToPay) {
      return PrimaryButton(
        label: t.ok,
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }
    if (state.paid) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: t.ok,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: MidnightSpace.x2),
          TextButton(
            onPressed: cubit.done,
            child: Text(
              t.myBookings,
              style: MidnightType.meta.copyWith(color: Midnight.action),
            ),
          ),
          TextButton(
            onPressed: cubit.reminders,
            child: Text(
              t.setReminder,
              style: MidnightType.meta.copyWith(color: Midnight.action),
            ),
          ),
        ],
      );
    }
    return PrimaryButton(
      label: state.paying ? t.paying : t.payOnline,
      loading: state.paying,
      onPressed: state.paying ? null : cubit.pay,
    );
  }
}

final class _Status extends StatelessWidget {
  const _Status({required this.state, this.s});

  /// Null reads the app's own language.
  final BookingPaymentStrings? s;

  final BookingPaymentState state;

  @override
  Widget build(BuildContext context) {
    final t = s ?? BookingPaymentStrings.forAppLanguage;
    final (title, message) = switch (state.status) {
      BookingPaymentStatus.paid => (t.paidTitle, t.paidBody),
      BookingPaymentStatus.creating => (t.creatingTitle, t.creatingBody),
      BookingPaymentStatus.waiting => (t.waitingTitle, t.waitingBody),
      BookingPaymentStatus.timedOut => (t.timedOutTitle, t.timedOutBody),
      BookingPaymentStatus.failed => (t.failedTitle, t.failedBody),
      BookingPaymentStatus.amountMismatch => (t.mismatchTitle, t.mismatchBody),
      BookingPaymentStatus.failure => (
        t.startFailedTitle,
        state.errorMessage ?? t.tryAgain,
      ),
      BookingPaymentStatus.nothingToPay => (t.nothingTitle, t.nothingBody),
      BookingPaymentStatus.ready => ('', ''),
    };
    if (title.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: MidnightType.body.copyWith(color: Midnight.ink)),
        const SizedBox(height: MidnightSpace.x1),
        Text(message, style: MidnightType.meta.copyWith(color: Midnight.muted)),
      ],
    );
  }
}
