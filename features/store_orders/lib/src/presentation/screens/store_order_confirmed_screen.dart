import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'store_orders_screen.dart' show arabicDigits, formatPrice;

/// The order confirmation in the Atelier language: a square accent mark, type
/// that carries the news, the recap as hairline rows, one accent action and a
/// quiet link. Pure UI (rule 12): the host supplies the order facts and wires
/// the callbacks (rule 11).
class StoreOrderConfirmedScreen extends StatelessWidget {
  const StoreOrderConfirmedScreen({
    super.key,
    required this.customerName,
    required this.orderNumber,
    required this.itemCount,
    required this.total,
    required this.etaLabel,
    required this.courier,
    this.onTrack,
    this.onContinueShopping,
  });

  final String customerName;
  final String orderNumber;
  final int itemCount;
  final double total;
  final String etaLabel;

  /// Kept for the hosts that pass it, never shown: the courier company is
  /// not a step the customer chose, so the recap leaves it out.
  final String courier;
  final VoidCallback? onTrack;
  final VoidCallback? onContinueShopping;

  @override
  Widget build(BuildContext context) {
    Widget row(String k, String v, {bool accent = false, bool last = false}) =>
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Text(
                    k,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                  const Spacer(),
                  Text(
                    v,
                    style: MidnightType.bodyStrong.copyWith(
                      color: accent ? Midnight.accent : Midnight.ink,
                    ),
                  ),
                ],
              ),
            ),
            if (!last) Divider(height: 1, thickness: 1, color: Midnight.line),
          ],
        );

    return MidnightScaffold(
      tint: MidnightTint.violet,
      bottom: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Midnight.line)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: Midnight.accent,
              child: InkWell(
                onTap: onTrack,
                child: SizedBox(
                  height: 48,
                  child: Center(
                    child: Text(
                      'تتبع الطلب',
                      style: MidnightType.bodyStrong.copyWith(
                        color: Midnight.bg,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: onContinueShopping,
              child: Text(
                'متابعة التسوق',
                style: MidnightType.link.copyWith(color: Midnight.ink),
              ),
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
        children: [
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Midnight.accent),
              ),
              child: Icon(Icons.check, size: 30, color: Midnight.accent),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              'طلبك اتأكد!',
              style: MidnightType.displayXl.copyWith(color: Midnight.ink),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            customerName.trim().isEmpty
                ? 'شكرًا! هنجهز طلبك ونشحنه في أقرب وقت، وهيوصلك إشعار أول ما يتحرك.'
                : 'شكرًا يا $customerName، هنجهز طلبك ونشحنه في أقرب وقت، وهيوصلك إشعار أول ما يتحرك.',
            textAlign: TextAlign.center,
            style: MidnightType.body.copyWith(
              color: Midnight.muted,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 26),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          row('رقم الطلب', orderNumber, accent: true),
          // The host passes pieces, not lines: say pieces so the count never
          // contradicts the product rows above it.
          row('عدد القطع', arabicDigits('$itemCount')),
          row('الإجمالي المدفوع', formatPrice(total)),
          row('التوصيل المتوقع', etaLabel, last: true),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          const SizedBox(height: 18),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTrack,
            child: Row(
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  color: Midnight.muted,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'تتبع شحنتك لحظة بلحظة',
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'من التجهيز لحد باب البيت',
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Transform.flip(
                  flipX: true,
                  child: Icon(
                    Icons.chevron_left,
                    color: Midnight.muted,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
