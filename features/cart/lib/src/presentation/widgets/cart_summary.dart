import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../cart_config.dart';
import '../../domain/entities/cart.dart';
import 'cart_format.dart';

/// The totals card (design r5): subtotal, discount, delivery, service
/// fee, total. Pure UI (rule 12) - every number comes from [Cart].
class CartSummary extends StatelessWidget {
  const CartSummary({super.key, required this.cart, required this.config});

  final Cart cart;
  final CartConfig config;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: GlassCard(
        radius: 18,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Row('المجموع الفرعي', cartPrice(cart.subtotal)),
            if (cart.coupon != null)
              _Row(
                'الخصم (${cart.coupon!.code})',
                '-${cartPrice(cart.discount)}',
                color: SemanticColors.success,
              ),
            _Row('التوصيل', cartPrice(cart.deliveryFee)),
            if (config.serviceFee > 0)
              _Row('رسوم الخدمة', cartPrice(cart.serviceFee)),
            Divider(color: Midnight.line, height: 16),
            _Row('الإجمالي', cartPrice(cart.total), bold: true),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false, this.color});

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: bold ? 17 : 14.5,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: bold ? Midnight.ink : Midnight.label,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 19 : 14.5,
              fontWeight: FontWeight.w900,
              color: color ?? (bold ? MidnightTint.amber.acc : Midnight.ink),
            ),
          ),
        ],
      ),
    );
  }
}
