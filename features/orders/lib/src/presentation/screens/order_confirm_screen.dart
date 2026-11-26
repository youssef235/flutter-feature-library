import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

/// The confirmation screen (design restaurant/r9): order number, items
/// count, paid total, ETA copy. Arabic-first RTL, pure UI (rule 12).
class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({super.key, required this.onBackHome});

  /// Host navigation back to the app's home.
  final VoidCallback onBackHome;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final order = state.lastPlaced;
              if (order == null) {
                return const Center(child: Text('مفيش طلب حديث'));
              }
              final theme = Theme.of(context).textTheme;
              return Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 48),
                    Text('تم استلام طلبك!',
                        style: theme.headlineSmall,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                        '${order.restaurantName} أكّد طلبك وبدأ التحضير.\nهنبعتلك إشعار أول ما الطيار يتحرك.',
                        style: theme.bodyMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 32),
                    _row(theme, 'رقم الطلب', order.orderNumber),
                    _row(theme, 'عدد الأصناف', '${order.itemCount} أصناف'),
                    _row(theme, 'الإجمالي المدفوع',
                        '${order.total.toStringAsFixed(0)} ج — ${order.paymentLabel}'),
                    _row(theme, 'التوصيل إلى', order.addressLabel),
                    const Spacer(),
                    FilledButton(
                      key: const Key('orders.backHome'),
                      onPressed: onBackHome,
                      child: const Text('العودة للرئيسية'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _row(TextTheme theme, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: theme.bodyMedium),
            Text(value, style: theme.titleSmall),
          ],
        ),
      );
}
