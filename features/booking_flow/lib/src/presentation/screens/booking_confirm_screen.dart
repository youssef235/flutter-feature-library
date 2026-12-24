import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';

/// The confirmation step in the Atelier language: hairline detail rows, the
/// deposit-vs-full choice as hairline cells, the totals as hairline rows and
/// one filled action. On success the pane flips to the confirmation view.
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
      tint: MidnightTint.app,
      bottom: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          if (state.status == BookingFlowStatus.confirmed) {
            return const SizedBox.shrink();
          }
          final cubit = context.read<BookingFlowCubit>();
          final depositAllowed =
              config.depositOptionEnabled && state.settings.depositEnabled;
          final payNow = switch (state.paymentChoice) {
            'full' => state.priceEgp,
            'onsite' => 0,
            _ => cubit.displayDepositEgp,
          };
          final label = switch (state.paymentChoice) {
            'onsite' => 'أكّد الحجز — الدفع في المكان',
            // Without the payment feature there is no way to pay online, so
            // the button says where the deposit is actually paid instead of
            // leaving the customer to guess.
            'deposit' when depositAllowed =>
              'أكّد الحجز — العربون المطلوب ${flowArabicPrice(payNow)}'
                  '${config.payOnlineEnabled ? '' : ' (يتدفع في المكان)'}',
            _ => 'أكّد الحجز — المطلوب ${flowArabicPrice(payNow)}',
          };
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: _FilledAction(
                label: state.confirming ? 'بنأكد الحجز...' : label,
                onTap: state.confirming || state.selectedTimeLabel == null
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
                    return _ConfirmedPane(
                      state: state,
                      payOnline: config.payOnlineEnabled,
                    );
                  }
                  final cubit = context.read<BookingFlowCubit>();
                  final dateLabel = cubit.selectedDateLabel;
                  final timeLabel = state.selectedTimeLabel;
                  if (dateLabel == null || timeLabel == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final depositAllowed =
                      config.depositOptionEnabled &&
                      state.settings.depositEnabled;
                  final deposit = cubit.displayDepositEgp;
                  final payNow = switch (state.paymentChoice) {
                    'full' => state.priceEgp,
                    'onsite' => 0,
                    _ => deposit,
                  };
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      _DetailsCard(
                        state: state,
                        dateLabel: dateLabel,
                        timeLabel: timeLabel,
                        period: state.selectedPeriod ?? '',
                        periodLabel: state.selectedPeriodLabel ?? '',
                      ),
                      const SizedBox(height: 20),
                      _PaymentChoice(
                        state: state,
                        deposit: deposit,
                        depositAllowed: depositAllowed,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'تقدر تلغي حجزك من «حجوزاتي» قبل الموعد.',
                        style: MidnightType.body.copyWith(
                          fontSize: 11,
                          color: Midnight.muted,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _TotalLine(
                        label: 'سعر الخدمة',
                        value: flowArabicPrice(state.priceEgp),
                      ),
                      if (depositAllowed &&
                          state.paymentChoice == 'deposit')
                        _TotalLine(
                          label:
                              'عربون مقدم (${_arabicNumber(state.settings.depositPercent)}٪)',
                          value: flowArabicPrice(deposit),
                        ),
                      const SizedBox(height: 6),
                      Container(height: 1, color: Midnight.line),
                      const SizedBox(height: 6),
                      _TotalLine(
                        label: 'المطلوب',
                        value: flowArabicPrice(payNow),
                        emphasized: true,
                      ),
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: MidnightType.body.copyWith(
                            color: SemanticColors.danger,
                          ),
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

/// One filled action bar in the Atelier language; dimmed when [onTap] is
/// null.
class _FilledAction extends StatelessWidget {
  const _FilledAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: onTap == null
        ? Midnight.action.withValues(alpha: .4)
        : Midnight.action,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: MidnightType.section.copyWith(color: Midnight.ink),
    ),
  );
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({
    required this.state,
    required this.dateLabel,
    required this.timeLabel,
    required this.period,
    required this.periodLabel,
  });

  final BookingFlowState state;
  final String dateLabel;
  final String timeLabel;

  /// "morning" or "night" from the slot the customer picked.
  final String period;

  /// The server's own word for the half of the day, when it sends one.
  final String periodLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('تفاصيل الحجز'),
        _DetailLine(label: 'الخدمة', value: state.packageName),
        _DetailLine(
          label: 'الأخصائي',
          value: '${state.specialistName} — ${state.venueName}',
        ),
        _DetailLine(
          label: 'الموعد',
          value: flowArabicSlot(
            dateLabel,
            timeLabel,
            period,
            periodLabel: periodLabel,
          ),
          accent: true,
        ),
        _DetailLine(label: 'المدة', value: flowArabicDuration(state.durationMin)),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: MidnightType.body.copyWith(
              fontSize: 11,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: MidnightType.bodyStrong.copyWith(
                color: accent ? Midnight.action : Midnight.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Arabic-Indic digits for a small number, e.g. 25 → ٢٥.
String _arabicNumber(int n) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n.toString().split('').map((c) => d[int.parse(c)]).join();
}

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.state,
    required this.deposit,
    required this.depositAllowed,
  });

  final BookingFlowState state;
  final int deposit;

  /// The owner allows a deposit (build config and server settings both).
  final bool depositAllowed;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('طريقة الدفع'),
        if (depositAllowed) ...[
          _PaymentOption(
            selected: state.paymentChoice == 'deposit',
            title: 'عربون ${flowArabicPrice(deposit)}',
            subtitle:
                'والباقي ${flowArabicPrice(state.priceEgp - deposit)} كاش في المكان — بيثبت ميعادك',
            amount: '',
            onTap: () => cubit.choosePayment('deposit'),
          ),
          const SizedBox(height: 8),
          _PaymentOption(
            selected: state.paymentChoice == 'full',
            title: 'المبلغ كامل ${flowArabicPrice(state.priceEgp)}',
            subtitle: 'ومفيش حاجة مطلوبة في المكان',
            amount: '',
            onTap: () => cubit.choosePayment('full'),
          ),
          const SizedBox(height: 8),
        ],
        _PaymentOption(
          selected: state.paymentChoice == 'onsite',
          title: 'ادفع في المكان',
          subtitle: 'الحجز بيتأكد من غير دفع — بتدفع في المكان',
          amount: '',
          onTap: () => cubit.choosePayment('onsite'),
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
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
        decoration: BoxDecoration(
          border: Border.all(
            color: selected ? Midnight.ink : Midnight.line,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? Midnight.ink : Midnight.line,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(width: 8, height: 8, color: Midnight.ink),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                ],
              ),
            ),
            if (amount.isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                amount,
                style: MidnightType.bodyStrong.copyWith(
                  color: Midnight.ink,
                  fontFeatures: MidnightType.tabular,
                ),
              ),
            ],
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
            style: emphasized
                ? MidnightType.section.copyWith(color: Midnight.ink)
                : MidnightType.body.copyWith(
                    fontSize: 11,
                    color: Midnight.muted,
                  ),
          ),
          const Spacer(),
          Text(
            value,
            style: emphasized
                ? MidnightType.bodyStrong.copyWith(
                    fontSize: 15,
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  )
                : MidnightType.body.copyWith(
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmedPane extends StatelessWidget {
  const _ConfirmedPane({required this.state, required this.payOnline});

  final BookingFlowState state;

  /// Whether this app can take money online, so the deposit line says where
  /// the money is actually paid.
  final bool payOnline;

  @override
  Widget build(BuildContext context) {
    final booking = state.confirmed!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      children: [
        Text(
          'تم تأكيد الحجز!',
          style: MidnightType.displayXl.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 12),
        Text(
          flowArabicSlot(
            booking.dateLabel,
            booking.timeLabel,
            booking.period,
            periodLabel: booking.periodLabel,
          ),
          style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 6),
        Text(
          'العربون المطلوب ${flowArabicPrice(booking.payNowEgp)}'
          '${booking.remainingEgp > 0 ? ' والباقي ${flowArabicPrice(booking.remainingEgp)} في المكان' : ''}',
          style: MidnightType.body.copyWith(color: Midnight.muted),
        ),
        if (!payOnline) ...[
          const SizedBox(height: 6),
          Text(
            'العربون بيتدفع في المكان وقت الحضور — التطبيق ده مفيهوش دفع أونلاين.',
            key: const Key('booking.confirm.deposit_onsite'),
            style: MidnightType.body.copyWith(color: Midnight.muted),
          ),
        ],
        const SizedBox(height: 26),
        _FilledAction(
          label: 'تمام',
          onTap: () => context.read<BookingFlowCubit>().finish(),
        ),
      ],
    );
  }
}
