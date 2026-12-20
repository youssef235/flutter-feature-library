import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/booking_payment_cubit.dart';

/// The deposit step: the booking it belongs to, one figure, the rest on
/// arrival, and one action - all in one card, so a money screen reads as a
/// summary and not as two lines on an empty page.
///
/// The figure is the server's own deposit for the confirmed booking. The
/// screen never computes it and never says paid before the server does.
class BookingPaymentScreen extends StatelessWidget {
  const BookingPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  const MidnightAppBar(title: 'دفع العربون'),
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
                                'حجز رقم ${arabicDigits(state.bookingNumber)}',
                                style: MidnightType.meta.copyWith(
                                  color: Midnight.muted,
                                ),
                              ),
                              const SizedBox(height: MidnightSpace.x4),
                              _Card(state: state, cubit: cubit),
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
  const _Card({required this.state, required this.cubit});

  final BookingPaymentState state;
  final BookingPaymentCubit cubit;

  @override
  Widget build(BuildContext context) {
    final when = [
      state.dateLabel,
      state.timeLabel,
    ].where((v) => v.isNotEmpty).join(' — ');
    final rows = <(String, String)>[
      if (state.serviceName.isNotEmpty) ('الخدمة', state.serviceName),
      if (state.specialistName.isNotEmpty) ('الأخصائي', state.specialistName),
      if (state.venueName.isNotEmpty) ('المكان', state.venueName),
      if (when.isNotEmpty) ('الموعد', when),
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
            label: 'العربون المطلوب دلوقتي',
            value: '${egp(state.payNowEgp * 100)} ج.م',
            strong: true,
          ),
          if (state.remainingEgp > 0) ...[
            const SizedBox(height: MidnightSpace.x3),
            _Row(
              label: 'الباقي عند الوصول',
              value: '${egp(state.remainingEgp * 100)} ج.م',
              muted: true,
            ),
          ],
          const SizedBox(height: MidnightSpace.x4),
          _Status(state: state),
          const SizedBox(height: MidnightSpace.x4),
          _Action(state: state, cubit: cubit),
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
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: style,
          ),
        ),
      ],
    );
  }
}

final class _Action extends StatelessWidget {
  const _Action({required this.state, required this.cubit});

  final BookingPaymentState state;
  final BookingPaymentCubit cubit;

  @override
  Widget build(BuildContext context) {
    if (state.status == BookingPaymentStatus.nothingToPay) {
      return PrimaryButton(
        label: 'تمام',
        onPressed: () => Navigator.of(context).maybePop(),
      );
    }
    if (state.paid) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryButton(
            label: 'تمام',
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: MidnightSpace.x2),
          TextButton(
            onPressed: cubit.done,
            child: Text(
              'شوف حجوزاتي',
              style: MidnightType.meta.copyWith(color: Midnight.action),
            ),
          ),
          TextButton(
            onPressed: cubit.reminders,
            child: Text(
              'ضبط التذكير',
              style: MidnightType.meta.copyWith(color: Midnight.action),
            ),
          ),
        ],
      );
    }
    return PrimaryButton(
      label: state.paying ? 'بندفع…' : 'ادفع العربون أونلاين',
      loading: state.paying,
      onPressed: state.paying ? null : cubit.pay,
    );
  }
}

final class _Status extends StatelessWidget {
  const _Status({required this.state});

  final BookingPaymentState state;

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (state.status) {
      BookingPaymentStatus.paid => ('تم دفع العربون', 'الحجز مؤكد والعربون اتسجل.'),
      BookingPaymentStatus.creating => ('بنجهّز الدفع…', 'لحظة واحدة.'),
      BookingPaymentStatus.waiting => (
        'مستنيين تأكيد الدفع',
        'لو صفحة الدفع اتقفلت قبل ما تخلص، اضغط ادفع تاني.',
      ),
      BookingPaymentStatus.timedOut => (
        'لسه مفيش تأكيد',
        'الدفع ما وصلناش. لو اتخصم منك، هيتأكد لوحده بعد شوية.',
      ),
      BookingPaymentStatus.failed => ('الدفع مكتملش', 'تحاول تاني؟'),
      BookingPaymentStatus.amountMismatch => (
        'مبلغ العربون مش مطابق',
        'السيرفر رجّع مبلغ مختلف عن الحجز. مش هنسحب أي مبلغ قبل ما يتراضوا.',
      ),
      BookingPaymentStatus.failure => (
        'مش قادرين نبدأ الدفع',
        state.errorMessage ?? 'جرّب تاني.',
      ),
      BookingPaymentStatus.nothingToPay => (
        'مفيش عربون مطلوب',
        'الحجز ده مش محتاج دفع دلوقتي.',
      ),
      BookingPaymentStatus.ready => ('', ''),
    };
    if (title.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: MidnightType.body.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: MidnightSpace.x1),
        Text(
          message,
          style: MidnightType.meta.copyWith(color: Midnight.muted),
        ),
      ],
    );
  }
}
