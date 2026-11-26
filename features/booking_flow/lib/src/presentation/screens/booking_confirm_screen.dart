import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';

/// The confirmation step (design b6): the booking details card, the
/// deposit-vs-full payment choice (when the mounted config enables
/// deposits), the cancellation note, the totals and the pay CTA.
/// On success the pane flips to the confirmation view.
class BookingConfirmScreen extends StatelessWidget {
  const BookingConfirmScreen({super.key, required this.config, required this.userId});

  final BookingFlowConfig config;

  /// The account confirming the booking; the host passes the
  /// signed-in user's id.
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تأكيد الحجز')),
        body: SafeArea(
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
                padding: const EdgeInsets.all(16),
                children: [
                  _DetailsCard(
                      state: state,
                      dateLabel: dateLabel,
                      timeLabel: timeLabel),
                  if (config.depositOptionEnabled) ...[
                    const SizedBox(height: 12),
                    _PaymentChoice(
                        state: state, deposit: deposit),
                  ],
                  const SizedBox(height: 12),
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'تقدر تلغي أو تعيد الجدولة مجانًا لحد ٣ ساعات قبل الموعد والعربون بيرجع كامل.',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          _TotalLine(
                              label: 'سعر الخدمة',
                              value: flowArabicPrice(state.priceEgp)),
                          if (config.depositOptionEnabled &&
                              state.paymentChoice == 'deposit')
                            _TotalLine(
                                label: 'عربون مقدم (٢٥٪)',
                                value: flowArabicPrice(deposit)),
                          _TotalLine(
                            label: 'هتدفعه دلوقتي',
                            value: flowArabicPrice(payNow),
                            emphasized: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(state.errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ],
                ],
              );
            },
          ),
        ),
        bottomNavigationBar:
            BlocBuilder<BookingFlowCubit, BookingFlowState>(
          builder: (context, state) {
            if (state.status == BookingFlowStatus.confirmed) {
              return const SizedBox.shrink();
            }
            final cubit = context.read<BookingFlowCubit>();
            final payNow = state.paymentChoice == 'full'
                ? state.priceEgp
                : cubit.displayDepositEgp;
            final label = config.depositOptionEnabled &&
                    state.paymentChoice == 'deposit'
                ? 'ادفع العربون وأكد — ${flowArabicPrice(payNow)}'
                : 'ادفع وأكد — ${flowArabicPrice(payNow)}';
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: state.confirming || state.selectedTimeLabel == null
                      ? null
                      : () => cubit.confirm(userId),
                  child: Text(
                      state.confirming ? 'بنأكد الحجز...' : label),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('تفاصيل الحجز',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _DetailLine(label: 'الخدمة', value: state.packageName),
            _DetailLine(
                label: 'الأخصائي',
                value:
                    '${state.specialistName} — ${state.venueName}'),
            _DetailLine(
                label: 'الموعد',
                value: '$dateLabel — $timeLabel م'),
            _DetailLine(
                label: 'المدة',
                value: flowArabicDuration(state.durationMin)),
          ],
        ),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style:
                  const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600)),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الدفع المقدم (٢٥٪)',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 8),
            _PaymentOption(
              selected: state.paymentChoice == 'deposit',
              title:
                  'ادفع عربون ${flowArabicPrice(deposit)} دلوقتي',
              subtitle:
                  'والباقي ${flowArabicPrice(state.priceEgp - deposit)} كاش في الصالون — بيثبت ميعادك',
              amount: flowArabicPrice(deposit),
              onTap: () => cubit.choosePayment('deposit'),
            ),
            const SizedBox(height: 8),
            _PaymentOption(
              selected: state.paymentChoice == 'full',
              title:
                  'ادفع كامل ${flowArabicPrice(state.priceEgp)}',
              subtitle: 'ومش هتدفع حاجة هناك',
              amount: flowArabicPrice(state.priceEgp),
              onTap: () => cubit.choosePayment('full'),
            ),
          ],
        ),
      ),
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
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? const Color(0xFF0F766E)
                : Colors.grey.shade400,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected
                  ? const Color(0xFF0F766E)
                  : Colors.grey,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(amount,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 14)),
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
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: emphasized ? 13 : 12,
                  fontWeight:
                      emphasized ? FontWeight.w800 : FontWeight.w400,
                  color: emphasized ? null : Colors.grey)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontSize: emphasized ? 14 : 12,
                  fontWeight: FontWeight.w800,
                  color: emphasized
                      ? const Color(0xFF0F766E)
                      : null)),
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
            const Icon(Icons.check_circle,
                size: 64, color: Color(0xFF0F766E)),
            const SizedBox(height: 12),
            const Text('تم تأكيد الحجز!',
                style: TextStyle(
                    fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 8),
            Text(
              '${booking.dateLabel} — ${booking.timeLabel}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              'اتدفع ${flowArabicPrice(booking.payNowEgp)}'
              '${booking.remainingEgp > 0 ? ' والباقي ${flowArabicPrice(booking.remainingEgp)} في الصالون' : ''}',
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('تمام'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
