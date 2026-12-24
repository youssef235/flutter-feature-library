import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_payment.dart';
import '../../store_payment_strings.dart';
import '../cubit/store_payment_cubit.dart';
import '../widgets/payment_status_panel.dart';

/// The app's digits, from its own language setting.
String _digits(String value) => AppMoney.digits(value);

/// A price in the app's own currency. The provider itself is told the
/// currency in the payment request, not here.
String _price(num price) => AppMoney.price(price);

String _monthsLabel(int months, [StorePaymentStrings? strings]) =>
    (strings ?? StorePaymentStrings.forAppLanguage).monthsLabel(
      months,
      _digits('$months'),
    );

/// The s9 payment screen: total header, method radios (saved card, COD,
/// wallet, تقسيط), installment chips, the ادفع button and the security
/// line. Pure UI (rule 12).
class StorePaymentScreen extends StatelessWidget {
  const StorePaymentScreen({
    super.key,
    this.installmentsEnabled = true,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final StorePaymentStrings? strings;

  /// Mirrors StorePaymentConfig.installmentsEnabled (rule 9).
  final bool installmentsEnabled;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StorePaymentStrings.forAppLanguage;
    return BlocBuilder<StorePaymentCubit, StorePaymentState>(
      builder: (context, state) {
        final cubit = context.read<StorePaymentCubit>();
        if (state.status == StorePaymentStatus.loading ||
            state.status == StorePaymentStatus.failure ||
            state.completed) {
          return MidnightScaffold(
            tint: MidnightTint.app,
            child: Center(
              child: state.status == StorePaymentStatus.loading
                  ? const CircularProgressIndicator()
                  : state.status == StorePaymentStatus.failure
                  ? ErrorRetry(
                      message: state.errorMessage ?? s.error,
                      onRetry: cubit.retry,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: Midnight.action),
                          ),
                          child: Icon(
                            Icons.check,
                            size: 30,
                            color: Midnight.action,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          state.choice == StorePaymentChoice.cashOnDelivery
                              ? s.orderConfirmed
                              : s.paid,
                          style: TextStyle(
                            color: Midnight.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          state.selectedLabel,
                          style: TextStyle(color: Midnight.label),
                        ),
                        if (state.choice == StorePaymentChoice.cashOnDelivery)
                          Text(
                            s.cashOnDelivery,
                            style: TextStyle(color: Midnight.label),
                          ),
                        if (state.selectedMonths != null)
                          Text(
                            s.installmentsOn(
                              _monthsLabel(state.selectedMonths!, s),
                            ),
                            style: TextStyle(color: Midnight.label),
                          ),
                      ],
                    ),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          bottom: Container(
            decoration: BoxDecoration(
              color: Midnight.bg,
              border: Border(top: BorderSide(color: Midnight.line)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: SizedBox(
              height: 48,
              child: Material(
                color: state.paying || state.total <= 0
                    ? Midnight.line
                    : Midnight.action,
                child: InkWell(
                  key: const Key('payment.pay'),
                  onTap: state.paying || state.total <= 0
                      ? null
                      : () => cubit.pay(),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          state.paying
                              ? s.paying
                              : state.total <= 0
                              ? s.pay
                              : s.payAmount(_price(state.total)),
                          maxLines: 1,
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.bg,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: Column(
            children: [
              MidnightAppBar(title: s.title),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Midnight.line),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.orderTotal,
                                  style: MidnightType.label.copyWith(
                                    color: Midnight.muted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.total <= 0 ? '—' : _price(state.total),
                                  style: TextStyle(
                                    fontFamily: MidnightType.displayFamily,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: Midnight.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            s.invoiceDetails,
                            style: TextStyle(
                              fontSize: 11,
                              color: Midnight.muted,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (state.phase != PaymentIntentPhase.none ||
                        state.intentError != null) ...[
                      const SizedBox(height: 14),
                      PaymentStatusPanel(
                        phase: state.phase,
                        error: state.intentError,
                        onRetry: cubit.pay,
                      ),
                    ],
                    const SizedBox(height: 14),
                    // Paying by card is the app's own Paymob setup, not
                    // something the customer must own first: a customer with
                    // no card on file pays on Paymob's own page. When the app
                    // has no setup the option is not drawn at all — no dead
                    // control, and nothing about the owner's keys.
                    if (state.cardOnline)
                      _MethodTile(
                        title: s.cardTitle,
                        subtitle: s.cardSubtitle,
                        icon: Icons.credit_card,
                        selected: state.choice == StorePaymentChoice.savedCard,
                        enabled: true,
                        onTap: () => cubit.select(StorePaymentChoice.savedCard),
                      ),
                    _MethodTile(
                      title: s.cashTitle,
                      subtitle: s.cashSubtitle,
                      icon: Icons.more_horiz,
                      selected:
                          state.choice == StorePaymentChoice.cashOnDelivery,
                      onTap: () =>
                          cubit.select(StorePaymentChoice.cashOnDelivery),
                    ),
                    for (final method in state.methods.where(
                      (m) => m.kind != StorePaymentKind.card,
                    ))
                      _MethodTile(
                        title: _digits(method.title),
                        subtitle: s.comingSoon,
                        icon: Icons.account_balance_wallet_outlined,
                        selected: false,
                        enabled: false,
                        onTap: () {},
                      ),
                    _MethodTile(
                      title: s.installmentsTitle,
                      subtitle: s.comingSoon,
                      icon: Icons.schedule,
                      selected: false,
                      enabled: false,
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  /// False for an option that is shown but not built yet: the tile says so and
  /// cannot be picked, so nothing on the screen looks payable when it is not.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Midnight.line)),
        ),
        child: Row(
          children: [
            // A hairline square tile, never a rounded tinted chip.
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? Midnight.action : Midnight.line,
                ),
              ),
              child: Icon(
                icon,
                size: 18,
                color: enabled ? Midnight.ink : Midnight.muted,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: MidnightType.bodyStrong.copyWith(
                      color: enabled ? Midnight.ink : Midnight.muted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: MidnightType.micro.copyWith(
                      color: Midnight.muted,
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
            // The selector is a square, matching the cart and checkout.
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected ? Midnight.action : Midnight.line,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 8,
                        height: 8,
                        color: Midnight.action,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
