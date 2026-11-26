import 'package:material_ui/material_ui.dart';

import '../../domain/entities/checkout.dart';
import '../../domain/entities/order.dart';

/// The delivery-speed picker (design r6): سريع / عادي / استلام من الفرع.
/// Pure UI (rule 12).
class DeliverySpeedPicker extends StatelessWidget {
  const DeliverySpeedPicker({
    super.key,
    required this.selected,
    required this.pickupEnabled,
    required this.onSelected,
  });

  final DeliverySpeed selected;
  final bool pickupEnabled;
  final ValueChanged<DeliverySpeed> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final speeds = DeliverySpeed.values
        .where((s) => pickupEnabled || s != DeliverySpeed.pickup)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('سرعة التوصيل', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        RadioGroup<DeliverySpeed>(
          groupValue: selected,
          onChanged: (speed) => onSelected(speed!),
          child: Column(
            children: [
              for (final speed in speeds)
                RadioListTile<DeliverySpeed>(
                  key: Key('orders.speed.${speed.name}'),
                  title: Text(speed.label),
                  subtitle: Text(speed.timeLabel),
                  secondary: Text(speed.fee == 0
                      ? 'مجانًا'
                      : '${speed.fee.toStringAsFixed(0)} ج'),
                  value: speed,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The checkout totals card (design r6). Pure UI (rule 12) - every
/// number comes from [CheckoutDraft].
class CheckoutSummary extends StatelessWidget {
  const CheckoutSummary({super.key, required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final cart = draft.cart;
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row(context, 'المجموع الفرعي', cart.subtotal),
            if (cart.couponCode != null)
              _row(context, 'الخصم (${cart.couponCode})', -cart.discount),
            _row(context, 'التوصيل (${draft.speed.label})', draft.speed.fee),
            _row(context, 'رسوم الخدمة', cart.serviceFee),
            const Divider(),
            _row(context, 'الإجمالي', draft.total, bold: true),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, double amount,
      {bool bold = false}) {
    final style = bold
        ? Theme.of(context).textTheme.titleMedium
        : Theme.of(context).textTheme.bodyMedium;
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

/// One order card in the history list (design r12). Pure UI (rule 12).
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('${order.restaurantName} — ${order.orderNumber}',
                      style: theme.textTheme.titleMedium),
                ),
                Text(order.status.arabicLabel,
                    style: theme.textTheme.labelMedium),
              ],
            ),
            const SizedBox(height: 4),
            Text(order.itemsSummary, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text('${order.total.toStringAsFixed(0)} ج',
                style: theme.textTheme.titleSmall),
          ],
        ),
        ),
      ),
    );
  }
}
