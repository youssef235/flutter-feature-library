import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_payment.dart';
import '../cubit/store_payment_cubit.dart';
import '../widgets/payment_status_panel.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
/// Local copy: features never import each other (rule 11).
String _digits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

String _price(num price) {
  final grouped = price.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return '${_digits(grouped)} ج';
}

String _monthsLabel(int months) => switch (months) {
  2 => 'شهرين',
  > 2 && <= 10 => '${_digits('$months')} شهور',
  _ => '${_digits('$months')} شهر',
};

Color get _violet => MidnightTint.violet.acc;

/// The s9 payment screen: total header, method radios (saved card, COD,
/// wallet, تقسيط), installment chips, the ادفع button and the security
/// line. Pure UI (rule 12).
class StorePaymentScreen extends StatelessWidget {
  const StorePaymentScreen({super.key, this.installmentsEnabled = true});

  /// Mirrors StorePaymentConfig.installmentsEnabled (rule 9).
  final bool installmentsEnabled;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StorePaymentCubit, StorePaymentState>(
      builder: (context, state) {
        final cubit = context.read<StorePaymentCubit>();
        if (state.status == StorePaymentStatus.loading ||
            state.status == StorePaymentStatus.failure ||
            state.completed) {
          return MidnightScaffold(
            tint: MidnightTint.violet,
            child: Center(
              child: state.status == StorePaymentStatus.loading
                  ? const CircularProgressIndicator()
                  : state.status == StorePaymentStatus.failure
                  ? ErrorRetry(
                      message: state.errorMessage ?? 'حصل خطأ',
                      onRetry: cubit.retry,
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 56,
                          color: _violet,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'تم الدفع بنجاح',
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
                        if (state.selectedMonths != null)
                          Text(
                            'تقسيط على ${_monthsLabel(state.selectedMonths!)}',
                            style: TextStyle(color: Midnight.label),
                          ),
                      ],
                    ),
            ),
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          bottom: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GradientButton(
                  tint: MidnightTint.violet,
                  label: state.paying
                      ? 'جارٍ الدفع…'
                      : state.total <= 0
                      ? 'ادفع'
                      : 'ادفع ${_price(state.total)}',
                  onPressed: state.paying || state.total <= 0
                      ? null
                      : () => cubit.pay(),
                ),
              ],
            ),
          ),
          child: Column(
            children: [
              const MidnightAppBar(title: 'الدفع'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  children: [
                    GlassCard(
                      radius: 20,
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'إجمالي الطلب',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Midnight.muted,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.total <= 0 ? '—' : _price(state.total),
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    color: _violet,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'تفاصيل الفاتورة',
                            style: TextStyle(
                              fontSize: 10,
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
                        onRetry: () => cubit.startCheckout(
                          amountMinor: (state.total * 100).round(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    for (final method in state.methods.where(
                      (m) => m.kind == StorePaymentKind.card,
                    ))
                      _MethodTile(
                        title: _digits(method.title),
                        subtitle: _digits(method.subtitle),
                        icon: method.kind == StorePaymentKind.card
                            ? Icons.credit_card
                            : Icons.account_balance_wallet_outlined,
                        selected:
                            state.choice == StorePaymentChoice.savedCard &&
                            method == state.methods.first,
                        onTap: () => cubit.select(StorePaymentChoice.savedCard),
                      ),
                    _MethodTile(
                      title: 'الدفع عند الاستلام',
                      subtitle: 'كاش أو بطاقة للمندوب',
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
                        subtitle: _digits(method.subtitle),
                        icon: method.kind == StorePaymentKind.card
                            ? Icons.credit_card
                            : Icons.account_balance_wallet_outlined,
                        selected:
                            state.choice == StorePaymentChoice.savedCard &&
                            method == state.methods.first,
                        onTap: () => cubit.select(StorePaymentChoice.savedCard),
                      ),
                    if (installmentsEnabled) ...[
                      _MethodTile(
                        title: 'تقسيط',
                        subtitle: 'خطط تقسيط',
                        icon: Icons.schedule,
                        selected:
                            state.choice == StorePaymentChoice.installments,
                        onTap: () =>
                            cubit.select(StorePaymentChoice.installments),
                      ),
                      if (state.choice == StorePaymentChoice.installments &&
                          state.plans.isNotEmpty)
                        Row(
                          children: [
                            for (final plan in state.plans)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 8,
                                  ),
                                  child: GestureDetector(
                                    onTap: () =>
                                        cubit.selectInstallment(plan.months),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            state.selectedMonths == plan.months
                                            ? MidnightTint.violet.acc
                                                  .withValues(alpha: 0.122)
                                            : Midnight.glass,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color:
                                              state.selectedMonths ==
                                                  plan.months
                                              ? _violet
                                              : Midnight.line,
                                        ),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            _monthsLabel(plan.months),
                                            style: TextStyle(
                                              fontSize: 9.5,
                                              color: Midnight.label,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            _price(plan.monthlyAmount),
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w900,
                                              color: _violet,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                    ],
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
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        radius: 18,
        onTap: onTap,
        color: selected
            ? MidnightTint.violet.acc.withValues(alpha: 0.122)
            : null,
        borderColor: selected ? _violet : null,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected
                    ? MidnightTint.violet.acc.withValues(alpha: 0.180)
                    : Midnight.glass2,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                size: 19,
                color: selected ? _violet : Midnight.label,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? _violet : Midnight.muted,
                  width: 1.6,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: _violet,
                          shape: BoxShape.circle,
                        ),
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
