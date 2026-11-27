import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';

Color get _sky => MidnightTint.sky.acc;

/// The confirmation step (design b6): the booking details card, the
/// deposit-vs-full payment choice (when the mounted config enables
/// deposits), the cancellation note, the totals and the pay CTA.
/// On success the pane flips to the confirmation view.
class BookingConfirmScreen extends StatelessWidget {
  const BookingConfirmScreen({
    super.key,
    required this.config,
    required this.userId,
  });

  final BookingFlowConfig config;

  /// The account confirming the booking; the host passes the
  /// signed-in user's id.
  final String userId;

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      bottom: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          if (state.status == BookingFlowStatus.confirmed) {
            return const SizedBox.shrink();
          }
          final cubit = context.read<BookingFlowCubit>();
          final payNow = state.paymentChoice == 'full'
              ? state.priceEgp
              : cubit.displayDepositEgp;
          final label =
              config.depositOptionEnabled && state.paymentChoice == 'deposit'
              ? 'ادفع العربون وأكد — ${flowArabicPrice(payNow)}'
              : 'ادفع وأكد — ${flowArabicPrice(payNow)}';
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: GradientButton(
                tint: MidnightTint.sky,
                label: state.confirming ? 'بنأكد الحجز...' : label,
                onPressed: state.confirming || state.selectedTimeLabel == null
                    ? null
                    : () => cubit.confirm(userId),
              ),
            ),
          );
        },
      ),
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'تأكيد الحجز'),
            Expanded(
              child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
                builder: (context, state) {
                  if (state.status == BookingFlowStatus.confirmed &&
                      state.confirmed != null) {
                    return _ConfirmedPane(state: state);
                  }
                  final cubit = context.read<BookingFlowCubit>();
                  final dateLabel = cubit.selectedDateLabel;
                  final timeLabel = state.selectedTimeLabel;
                  if (dateLabel == null || timeLabel == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final deposit = cubit.displayDepositEgp;
                  final payNow = state.paymentChoice == 'full'
                      ? state.priceEgp
                      : deposit;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      _DetailsCard(
                        state: state,
                        dateLabel: dateLabel,
                        timeLabel: timeLabel,
                      ),
                      if (config.depositOptionEnabled) ...[
                        const SizedBox(height: 18),
                        _PaymentChoice(state: state, deposit: deposit),
                      ],
                      const SizedBox(height: 12),
                      GlassCard(
                        radius: 15,
                        padding: const EdgeInsets.all(13),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                'تقدر تلغي أو تعيد الجدولة مجانًا لحد ٣ ساعات قبل الموعد والعربون بيرجع كامل.',
                                style: TextStyle(
                                  color: Midnight.label,
                                  fontSize: 11,
                                  height: 1.7,
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.info_outline, size: 16, color: _sky),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        radius: 17,
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          children: [
                            _TotalLine(
                              label: 'سعر الخدمة',
                              value: flowArabicPrice(state.priceEgp),
                            ),
                            if (config.depositOptionEnabled &&
                                state.paymentChoice == 'deposit')
                              _TotalLine(
                                label: 'عربون مقدم (٢٥٪)',
                                value: flowArabicPrice(deposit),
                              ),
                            _TotalLine(
                              label: 'هتدفعه دلوقتي',
                              value: flowArabicPrice(payNow),
                              emphasized: true,
                            ),
                          ],
                        ),
                      ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: Color(0xFFF87171)),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: Text(
      title,
      style: TextStyle(
        color: Midnight.ink,
        fontWeight: FontWeight.w800,
        fontSize: 14,
      ),
    ),
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.state,
    required this.dateLabel,
    required this.timeLabel,
  });

  final BookingFlowState state;
  final String dateLabel;
  final String timeLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('تفاصيل الحجز'),
        GlassCard(
          radius: 17,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            children: [
              _DetailLine(label: 'الخدمة', value: state.packageName),
              _DetailLine(
                label: 'الأخصائي',
                value: '${state.specialistName} — ${state.venueName}',
              ),
              _DetailLine(
                label: 'الموعد',
                value: '$dateLabel — $timeLabel م',
                accent: true,
              ),
              _DetailLine(
                label: 'المدة',
                value: flowArabicDuration(state.durationMin),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 11.5, color: Midnight.muted)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: accent ? _sky : Midnight.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({required this.state, required this.deposit});

  final BookingFlowState state;
  final int deposit;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('الدفع المقدم (٢٥٪)'),
        _PaymentOption(
          selected: state.paymentChoice == 'deposit',
          title: 'ادفع عربون ${flowArabicPrice(deposit)} دلوقتي',
          subtitle:
              'والباقي ${flowArabicPrice(state.priceEgp - deposit)} كاش في الصالون — بيثبت ميعادك',
          amount: flowArabicPrice(deposit),
          onTap: () => cubit.choosePayment('deposit'),
        ),
        const SizedBox(height: 10),
        _PaymentOption(
          selected: state.paymentChoice == 'full',
          title: 'ادفع كامل ${flowArabicPrice(state.priceEgp)}',
          subtitle: 'ومش هتدفع حاجة هناك',
          amount: flowArabicPrice(state.priceEgp),
          onTap: () => cubit.choosePayment('full'),
        ),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          color: selected
              ? MidnightTint.sky.acc.withValues(alpha: 0.122)
              : Midnight.glass,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? _sky : Midnight.line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? _sky : Midnight.muted,
                  width: 2,
                ),
              ),
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _sky,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Midnight.ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amount,
              style: TextStyle(
                color: _sky,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalLine extends StatelessWidget {
  const _TotalLine({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: emphasized ? 13.5 : 11.5,
              fontWeight: emphasized ? FontWeight.w900 : FontWeight.w400,
              color: emphasized ? Midnight.ink : Midnight.muted,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: emphasized ? 14 : 11.5,
              fontWeight: FontWeight.w900,
              color: emphasized ? _sky : Midnight.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmedPane extends StatelessWidget {
  const _ConfirmedPane({required this.state});

  final BookingFlowState state;

  @override
  Widget build(BuildContext context) {
    final booking = state.confirmed!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: MidnightTint.sky.gradient,
                boxShadow: [
                  BoxShadow(
                    color: MidnightTint.sky.acc.withValues(alpha: 0.349),
                    blurRadius: 30,
                  ),
                ],
              ),
              child: Icon(
                Icons.check_rounded,
                size: 44,
                color: MidnightTint.sky.ink,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'تم تأكيد الحجز!',
              style: TextStyle(
                color: Midnight.ink,
                fontWeight: FontWeight.w900,
                fontSize: 21,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${booking.dateLabel} — ${booking.timeLabel}',
              style: TextStyle(color: Midnight.ink, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'اتدفع ${flowArabicPrice(booking.payNowEgp)}'
              '${booking.remainingEgp > 0 ? ' والباقي ${flowArabicPrice(booking.remainingEgp)} في الصالون' : ''}',
              style: TextStyle(fontSize: 12.5, color: Midnight.muted),
            ),
            const SizedBox(height: 22),
            GradientButton(
              tint: MidnightTint.sky,
              label: 'تمام',
              onPressed: () => context.read<BookingFlowCubit>().finish(),
            ),
          ],
        ),
      ),
    );
  }
}
