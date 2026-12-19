import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/booking_payment_cubit.dart';

/// The deposit step: one figure, the rest on arrival, and one action.
///
/// The figure is the server's own deposit for the confirmed booking. The
/// screen never computes it and never says paid before the server does.
class BookingPaymentScreen extends StatelessWidget {
  const BookingPaymentScreen({super.key});

  static String _egp(int minor) {
    final whole = minor ~/ 100;
    final cents = minor % 100;
    return cents == 0
        ? '$whole ج.م'
        : '$whole.${cents.toString().padLeft(2, '0')} ج.م';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingPaymentCubit, BookingPaymentState>(
      builder: (context, state) {
        final cubit = context.read<BookingPaymentCubit>();
        return MidnightScaffold(
          tint: MidnightTint.app,
          bottom: _Bar(state: state, cubit: cubit),
          child: AppFrame(
            child: ListView(
              padding: const EdgeInsets.all(MidnightSpace.x4),
              children: [
                const SizedBox(height: MidnightSpace.x4),
                Text('دفع العربون', style: MidnightType.sectionTitle),
                const SizedBox(height: MidnightSpace.x2),
                Text(
                  'حجز رقم ${state.bookingNumber}',
                  style: MidnightType.meta.copyWith(color: Midnight.muted),
                ),
                const SizedBox(height: MidnightSpace.x6),
                _Figure(
                  label: 'العربون المطلوب دلوقتي',
                  value: _egp(state.payNowEgp * 100),
                  strong: true,
                ),
                if (state.remainingEgp > 0) ...[
                  const SizedBox(height: MidnightSpace.x3),
                  _Figure(
                    label: 'الباقي عند الوصول',
                    value: _egp(state.remainingEgp * 100),
                    strong: false,
                  ),
                ],
                const SizedBox(height: MidnightSpace.x6),
                _Status(state: state),
              ],
            ),
          ),
        );
      },
    );
  }
}

final class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.strong,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(MidnightSpace.x4),
      decoration: BoxDecoration(
        color: Midnight.surface,
        border: Border.all(color: Midnight.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: MidnightType.meta.copyWith(color: Midnight.muted),
            ),
          ),
          Text(
            value,
            style: strong
                ? MidnightType.price.copyWith(color: Midnight.action)
                : MidnightType.meta.copyWith(color: Midnight.ink),
          ),
        ],
      ),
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
    return Text(
      '$title\n$message',
      style: MidnightType.body.copyWith(color: Midnight.ink),
    );
  }
}

final class _Bar extends StatelessWidget {
  const _Bar({required this.state, required this.cubit});

  final BookingPaymentState state;
  final BookingPaymentCubit cubit;

  @override
  Widget build(BuildContext context) {
    if (state.paid) {
      return Padding(
        padding: const EdgeInsets.all(MidnightSpace.x4),
        child: PrimaryButton(
          label: 'تمام',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      );
    }
    if (state.status == BookingPaymentStatus.nothingToPay) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.all(MidnightSpace.x4),
      child: PrimaryButton(
        label: state.paying ? 'بندفع…' : 'ادفع العربون أونلاين',
        loading: state.paying,
        onPressed: state.paying ? null : cubit.pay,
      ),
    );
  }
}
