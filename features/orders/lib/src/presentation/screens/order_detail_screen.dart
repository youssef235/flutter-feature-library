import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

/// The order detail screen (design restaurant/r11): status, items with
/// customization, the paid-totals card, address and payment. Arabic-first
/// RTL, pure UI (rule 12) - every number and label comes from the domain.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.onTrack});

  /// Host navigation to the tracking screen for an ongoing order.
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الطلب'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final order = state.selected;
              if (order == null) {
                return const Center(child: Text('اختار طلب من السجل'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Header(order: order),
                  const SizedBox(height: 16),
                  _ItemsCard(order: order),
                  _TotalsCard(order: order),
                  _PlaceCard(order: order),
                  if (order.status.isOngoing)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: FilledButton(
                        key: const Key('orders.track'),
                        onPressed: onTrack,
                        child: const Text('تتبع الطلب'),
                      ),
                    ),
                  // Reorder and support land with their own features
                  // (ro4-support and the reorder composition event); the
                  // buttons from the design stay disabled until then.
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: null,
                            child: const Text('إعادة الطلب'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: null,
                            child: const Text('مساعدة'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('طلب ${order.orderNumber}',
                  style: theme.headlineSmall),
            ),
            Text(order.status.arabicLabel, style: theme.labelLarge),
          ],
        ),
        const SizedBox(height: 4),
        Text('${order.restaurantName} — ${order.placedLabel}',
            style: theme.bodyMedium),
      ],
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الأصناف (${order.itemCount})',
                style: theme.titleSmall),
            const SizedBox(height: 8),
            for (final line in order.lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(line.label, style: theme.bodyMedium),
                          if (line.customization != null)
                            Text(line.customization!,
                                style: theme.bodySmall),
                        ],
                      ),
                    ),
                    Text('${line.lineTotal.toStringAsFixed(0)} ج',
                        style: theme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(theme, 'المجموع الفرعي', order.subtotal),
            if (order.couponCode != null)
              _row(theme, 'الخصم (${order.couponCode})', -order.discount),
            _row(theme, 'التوصيل + الخدمة', order.deliveryAndService),
            const Divider(),
            _row(theme, 'الإجمالي المدفوع', order.total, bold: true),
          ],
        ),
      ),
    );
  }

  Widget _row(TextTheme theme, String label, double amount,
      {bool bold = false}) {
    final style = bold ? theme.titleMedium : theme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text('${amount.toStringAsFixed(0)} ج', style: style),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.addressLabel, style: theme.bodyMedium),
            const SizedBox(height: 8),
            Text(order.paymentLabel, style: theme.bodyMedium),
            if (order.status == OrderStatus.delivered)
              Text('تم الدفع بنجاح', style: theme.bodySmall),
            if (order.notes != null) ...[
              const SizedBox(height: 8),
              Text('ملاحظات: ${order.notes}', style: theme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
