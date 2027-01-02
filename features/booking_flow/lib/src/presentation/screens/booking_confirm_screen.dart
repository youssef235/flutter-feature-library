import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_flow_config.dart';
import '../../booking_flow_strings.dart';
import '../cubit/booking_flow_cubit.dart';
import '../widgets/flow_format.dart';

/// The confirmation step in the Atelier language: hairline detail rows, the
/// deposit-vs-full choice as hairline cells, the totals as hairline rows and
/// one filled action. On success the pane flips to the confirmation view.
class BookingConfirmScreen extends StatefulWidget {
  const BookingConfirmScreen({
    super.key,
    required this.config,
    required this.userId,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final BookingFlowStrings? strings;

  final BookingFlowConfig config;

  /// The account confirming the booking; the host passes the
  /// signed-in user's id.
  final String userId;

  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  late final TextEditingController _phoneController;
  late final BookingFlowCubit _cubit;
  late final StreamSubscription<BookingFlowState> _phoneSub;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<BookingFlowCubit>();
    _phoneController = TextEditingController(text: _cubit.state.customerPhone);
    _phoneSub = _cubit.stream.listen((_) => _syncPhone());
    // The number the account already holds fills the field; a customer who
    // never added one types it here, because a booking with no number is one
    // the venue cannot use.
    _cubit.loadCustomerPhone(widget.userId);
  }

  /// The profile answer lands after the first frame; the field follows it
  /// without fighting what the customer is already typing.
  void _syncPhone() {
    final phone = _cubit.state.customerPhone;
    if (!mounted || phone == _phoneController.text) return;
    _phoneController.value = TextEditingValue(
      text: phone,
      selection: TextSelection.collapsed(offset: phone.length),
    );
  }

  @override
  void dispose() {
    _phoneSub.cancel();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? BookingFlowStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      bottom: BlocBuilder<BookingFlowCubit, BookingFlowState>(
        builder: (context, state) {
          if (state.status == BookingFlowStatus.confirmed) {
            return const SizedBox.shrink();
          }
          final cubit = context.read<BookingFlowCubit>();
          final depositAllowed =
              widget.config.depositOptionEnabled && state.settings.depositEnabled;
          final payNow = switch (state.paymentChoice) {
            'full' => state.priceEgp,
            'onsite' => 0,
            _ => cubit.displayDepositEgp,
          };
          final label = switch (state.paymentChoice) {
            'onsite' => s.confirmOnsite,
            'deposit' when depositAllowed => s.confirmDeposit(
              flowArabicPrice(payNow),
            ),
            _ => s.confirmPay(flowArabicPrice(payNow)),
          };
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: _FilledAction(
                label: state.confirming ? s.confirming : label,
                onTap: state.confirming || state.selectedTimeLabel == null
                    ? null
                    : () => cubit.confirm(widget.userId),
              ),
            ),
          );
        },
      ),
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: s.confirmTitle),
            Expanded(
              child: BlocBuilder<BookingFlowCubit, BookingFlowState>(
                builder: (context, state) {
                  if (state.status == BookingFlowStatus.confirmed &&
                      state.confirmed != null) {
                    return _ConfirmedPane(state: state, s: s);
                  }
                  final cubit = context.read<BookingFlowCubit>();
                  final dateLabel = cubit.selectedDateLabel;
                  final timeLabel = state.selectedTimeLabel;
                  if (dateLabel == null || timeLabel == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final depositAllowed =
                      widget.config.depositOptionEnabled &&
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
                        s: s,
                        state: state,
                        dateLabel: dateLabel,
                        timeLabel: timeLabel,
                        period: state.selectedPeriod ?? '',
                        periodLabel: state.selectedPeriodLabel ?? '',
                      ),
                      const SizedBox(height: 20),
                      _PhoneField(
                        s: s,
                        controller: _phoneController,
                        onChanged: cubit.setCustomerPhone,
                      ),
                      const SizedBox(height: 20),
                      _PaymentChoice(
                        s: s,
                        state: state,
                        deposit: deposit,
                        depositAllowed: depositAllowed,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        s.cancelFromMyBookings,
                        style: MidnightType.body.copyWith(
                          fontSize: 11,
                          color: Midnight.muted,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _TotalLine(
                        label: s.servicePrice,
                        value: flowArabicPrice(state.priceEgp),
                      ),
                      if (depositAllowed && state.paymentChoice == 'deposit')
                        _TotalLine(
                          label: s.depositPercent(
                            AppMoney.count(state.settings.depositPercent),
                          ),
                          value: flowArabicPrice(deposit),
                        ),
                      const SizedBox(height: 6),
                      Container(height: 1, color: Midnight.line),
                      const SizedBox(height: 6),
                      _TotalLine(
                        label: s.dueNow,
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

/// The one field this screen asks for: the number the venue will call.
class _PhoneField extends StatelessWidget {
  const _PhoneField({
    required this.s,
    required this.controller,
    required this.onChanged,
  });

  final BookingFlowStrings s;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(s.phoneLabel),
      TextField(
        key: const Key('booking.customer-phone'),
        controller: controller,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.done,
        onChanged: onChanged,
        decoration: InputDecoration(hintText: s.phoneHint),
      ),
      const SizedBox(height: 6),
      Text(
        s.phoneSavedNote,
        style: MidnightType.body.copyWith(
          fontSize: 11,
          color: Midnight.muted,
          height: 1.7,
        ),
      ),
    ],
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
    this.s,
    required this.dateLabel,
    required this.timeLabel,
    required this.period,
    required this.periodLabel,
  });

  final BookingFlowState state;

  /// Null reads the app's own language.
  final BookingFlowStrings? s;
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
        _SectionTitle((s ?? BookingFlowStrings.forAppLanguage).bookingDetails),
        _DetailLine(
          label: (s ?? BookingFlowStrings.forAppLanguage).service,
          value: state.packageName,
        ),
        _DetailLine(
          label: (s ?? BookingFlowStrings.forAppLanguage).specialist,
          value: '${state.specialistName} — ${state.venueName}',
        ),
        _DetailLine(
          label: (s ?? BookingFlowStrings.forAppLanguage).slot,
          value: flowArabicSlot(
            dateLabel,
            timeLabel,
            period,
            periodLabel: periodLabel,
          ),
          accent: true,
        ),
        _DetailLine(
          label: (s ?? BookingFlowStrings.forAppLanguage).duration,
          value: flowArabicDuration(state.durationMin),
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

class _PaymentChoice extends StatelessWidget {
  const _PaymentChoice({
    required this.state,
    this.s,
    required this.deposit,
    required this.depositAllowed,
  });

  final BookingFlowState state;

  /// Null reads the app's own language.
  final BookingFlowStrings? s;
  final int deposit;

  /// The owner allows a deposit (build config and server settings both).
  final bool depositAllowed;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BookingFlowCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle((s ?? BookingFlowStrings.forAppLanguage).paymentMethod),
        if (depositAllowed) ...[
          _PaymentOption(
            selected: state.paymentChoice == 'deposit',
            title: (s ?? BookingFlowStrings.forAppLanguage).depositTitle(
              flowArabicPrice(deposit),
            ),
            subtitle: (s ?? BookingFlowStrings.forAppLanguage).depositRest(
              flowArabicPrice(state.priceEgp - deposit),
            ),
            amount: '',
            onTap: () => cubit.choosePayment('deposit'),
          ),
          const SizedBox(height: 8),
          _PaymentOption(
            selected: state.paymentChoice == 'full',
            title: (s ?? BookingFlowStrings.forAppLanguage).fullTitle(
              flowArabicPrice(state.priceEgp),
            ),
            subtitle: (s ?? BookingFlowStrings.forAppLanguage).nothingAtVenue,
            amount: '',
            onTap: () => cubit.choosePayment('full'),
          ),
          const SizedBox(height: 8),
        ],
        _PaymentOption(
          selected: state.paymentChoice == 'onsite',
          title: (s ?? BookingFlowStrings.forAppLanguage).payAtVenue,
          subtitle: (s ?? BookingFlowStrings.forAppLanguage).noPaymentNow,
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
          border: Border.all(color: selected ? Midnight.ink : Midnight.line),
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
                      child: Container(
                        width: 8,
                        height: 8,
                        color: Midnight.ink,
                      ),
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
  const _ConfirmedPane({required this.state, this.s});

  final BookingFlowState state;

  /// Null reads the app's own language.
  final BookingFlowStrings? s;

  @override
  Widget build(BuildContext context) {
    final booking = state.confirmed!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      children: [
        Text(
          (s ?? BookingFlowStrings.forAppLanguage).bookingConfirmed,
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
          (s ?? BookingFlowStrings.forAppLanguage).depositDue(
                flowArabicPrice(booking.payNowEgp),
              ) +
              (booking.remainingEgp > 0
                  ? (s ?? BookingFlowStrings.forAppLanguage).restAtVenue(
                      flowArabicPrice(booking.remainingEgp),
                    )
                  : ''),
          style: MidnightType.body.copyWith(color: Midnight.muted),
        ),
        const SizedBox(height: 26),
        _FilledAction(
          label: (s ?? BookingFlowStrings.forAppLanguage).ok,
          onTap: () => context.read<BookingFlowCubit>().finish(),
        ),
      ],
    );
  }
}
