import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_payment.dart';
import '../cubit/store_payment_cubit.dart';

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
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}٬');
  return '${_digits(grouped)} ج';
}

String _monthsLabel(int months) => switch (months) {
      2 => 'شهرين',
      > 2 && <= 10 => '${_digits('$months')} شهور',
      _ => '${_digits('$months')} شهر',
    };

/// The s9 payment screen: total header, method radios (saved card, COD,
/// wallet, تقسيط), installment chips, the ادفع button and the security
/// line.
class StorePaymentScreen extends StatelessWidget {
  const StorePaymentScreen({super.key, this.installmentsEnabled = true});

  /// Mirrors StorePaymentConfig.installmentsEnabled (rule 9).
  final bool installmentsEnabled;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('الدفع')),
        body: BlocBuilder<StorePaymentCubit, StorePaymentState>(
          builder: (context, state) {
            if (state.status == StorePaymentStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StorePaymentStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cubit = context.read<StorePaymentCubit>();
            if (state.completed) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle_outline, size: 56),
                    const SizedBox(height: 12),
                    const Text('تم الدفع بنجاح',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text(state.selectedLabel),
                    if (state.selectedMonths != null)
                      Text('تقسيط على ${_monthsLabel(state.selectedMonths!)}'),
                  ],
                ),
              );
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: ListTile(
                    title: const Text('إجمالي الطلب',
                        style: TextStyle(fontSize: 10, color: Colors.grey)),
                    subtitle: Text(_price(state.total),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w900)),
                    trailing: TextButton(
                      onPressed: () {},
                      child: const Text('تفاصيل الفاتورة',
                          style: TextStyle(fontSize: 10)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                for (final method in state.methods)
                  _MethodTile(
                    title: method.title,
                    subtitle: method.subtitle,
                    icon: method.kind == StorePaymentKind.card
                        ? Icons.credit_card
                        : Icons.account_balance_wallet_outlined,
                    selected: state.choice == StorePaymentChoice.savedCard &&
                        method == state.methods.first,
                    onTap: () =>
                        cubit.select(StorePaymentChoice.savedCard),
                  ),
                _MethodTile(
                  title: 'الدفع عند الاستلام',
                  subtitle: 'كاش أو بطاقة للمندوب',
                  icon: Icons.payments_outlined,
                  selected:
                      state.choice == StorePaymentChoice.cashOnDelivery,
                  onTap: () =>
                      cubit.select(StorePaymentChoice.cashOnDelivery),
                ),
                if (installmentsEnabled) ...[
                  _MethodTile(
                    title: 'تقسيط',
                    subtitle: 'valU / سهولة — بدون مقدم',
                    icon: Icons.calendar_month_outlined,
                    selected:
                        state.choice == StorePaymentChoice.installments,
                    onTap: () =>
                        cubit.select(StorePaymentChoice.installments),
                  ),
                  if (state.choice == StorePaymentChoice.installments &&
                      state.plans.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Row(
                        children: [
                          for (final plan in state.plans)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 7),
                                child: ChoiceChip(
                                  selected:
                                      state.selectedMonths == plan.months,
                                  onSelected: (_) => cubit
                                      .selectInstallment(plan.months),
                                  label: Column(
                                    children: [
                                      Text(_monthsLabel(plan.months),
                                          style: const TextStyle(
                                              fontSize: 9.5)),
                                      Text(_price(plan.monthlyAmount),
                                          style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight:
                                                  FontWeight.w800)),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: state.paying ? null : () => cubit.pay(),
                  child: Text(
                      state.paying ? 'جارٍ الدفع…' : 'ادفع ${_price(state.total)}'),
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock_outline, size: 13, color: Colors.grey),
                    SizedBox(width: 6),
                    Text('الدفع مشفر وآمن بالكامل',
                        style: TextStyle(fontSize: 9.5, color: Colors.grey)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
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
    return Card(
      color: selected
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(title,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 9.5)),
        trailing: Icon(selected
            ? Icons.radio_button_checked
            : Icons.radio_button_off),
      ),
    );
  }
}
