import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../cart_config.dart';
import '../../domain/entities/cart.dart';
import 'cart_format.dart';
import '../../cart_strings.dart';

/// The totals in the Atelier language: hairline rows, the total set apart by
/// a rule and a heavier face. Every number comes from [Cart].
class CartSummary extends StatelessWidget {
  const CartSummary({
    super.key,
    required this.cart,
    required this.config,
    this.s,
  });

  final Cart cart;
  final CartConfig config;

  /// Null reads the app's own language.
  final CartStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? CartStrings.forAppLanguage;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Column(
        children: [
          _Row(t.subtotal, cartPrice(cart.subtotal)),
          if (cart.coupon != null)
            _Row(
              t.discount(cart.coupon!.code),
              '${cartPrice(cart.discount)}',
              color: Midnight.action,
            ),
          _Row(t.delivery, cartPrice(cart.shownDeliveryFee)),
          if (cart.shownServiceFee > 0)
            _Row(t.serviceFee, cartPrice(cart.shownServiceFee)),
          const SizedBox(height: 8),
          Container(height: 1, color: Midnight.line),
          const SizedBox(height: 10),
          _Row(t.total, cartPrice(cart.total), bold: true),
        ],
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold
                  ? MidnightType.section.copyWith(color: Midnight.ink)
                  : MidnightType.body.copyWith(
                      fontSize: 11,
                      color: Midnight.muted,
                    ),
            ),
          ),
          Text(
            value,
            style: bold
                ? MidnightType.bodyStrong.copyWith(
                    fontSize: 15,
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  )
                : MidnightType.body.copyWith(
                    color: color ?? Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  ),
          ),
        ],
      ),
    );
  }
}
