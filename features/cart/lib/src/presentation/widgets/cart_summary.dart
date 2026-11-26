import 'package:material_ui/material_ui.dart';

import '../../cart_config.dart';
import '../../domain/entities/cart.dart';

/// The totals card (design r5): subtotal, discount, delivery, service
/// fee, total. Pure UI (rule 12) - every number comes from [Cart].
class CartSummary extends StatelessWidget {
  const CartSummary({super.key, required this.cart, required this.config});

  final Cart cart;
  final CartConfig config;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Row('المجموع الفرعي', cart.subtotal),
            if (cart.coupon != null)
              _Row('الخصم (${cart.coupon!.code})', -cart.discount),
            _Row('التوصيل', cart.deliveryFee),
            if (config.serviceFee > 0) _Row('رسوم الخدمة', cart.serviceFee),
            const Divider(),
            _Row('الإجمالي', cart.total, bold: true),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.amount, {this.bold = false});

  final String label;
  final double amount;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style =
        bold ? Theme.of(context).textTheme.titleMedium : Theme.of(context).textTheme.bodyMedium;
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
