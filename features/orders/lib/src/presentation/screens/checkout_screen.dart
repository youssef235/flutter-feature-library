import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../orders_config.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';

/// The checkout screen (design restaurant/r6): address, delivery speed,
/// payment, notes, totals, confirm bar. Arabic-first RTL, pure UI
/// (rule 12).
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({super.key, this.config = const OrdersConfig()});

  final OrdersConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('إتمام الطلب'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final draft = state.draft;
              if (draft == null) {
                return const Center(child: Text('ابدأ الطلب من السلة'));
              }
              final theme = Theme.of(context);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('عنوان التوصيل', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text(draft.addressLabel,
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  DeliverySpeedPicker(
                    selected: draft.speed,
                    pickupEnabled: config.pickupEnabled,
                    onSelected: (speed) =>
                        context.read<OrdersCubit>().selectSpeed(speed),
                  ),
                  const SizedBox(height: 8),
                  Text('طريقة الدفع', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 4),
                  Text('البطاقة المنتهية بـ ${draft.paymentLabel}',
                      style: theme.textTheme.bodyMedium),
                  if (config.notesEnabled) ...[
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('orders.notes'),
                      decoration: const InputDecoration(
                          hintText: 'ملاحظات للمطعم أو الطيار (اختياري)...'),
                      onChanged: (notes) =>
                          context.read<OrdersCubit>().setNotes(notes),
                    ),
                  ],
                  CheckoutSummary(draft: draft),
                  const SizedBox(height: 72),
                ],
              );
            },
          ),
        ),
        bottomNavigationBar: BlocBuilder<OrdersCubit, OrdersState>(
          builder: (context, state) {
            final draft = state.draft;
            if (draft == null) return const SizedBox.shrink();
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  key: const Key('orders.confirm'),
                  onPressed: state.status == OrdersStatus.placing
                      ? null
                      : () => context.read<OrdersCubit>().confirm(),
                  child: Text(
                      'تأكيد الطلب — ${draft.total.toStringAsFixed(0)} ج'),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
