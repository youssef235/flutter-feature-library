import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'store_orders_screen.dart' show arabicDigits, formatPrice;

Color get _violet => MidnightTint.violet.acc;

/// The s10 success screen ("طلبك اتأكد!"): recap card, a track-shipment
/// row and the two actions. Pure UI (rule 12): the host supplies the
/// order facts and wires the callbacks (rule 11).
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
  final String courier;
  final VoidCallback? onTrack;
  final VoidCallback? onContinueShopping;

  @override
  Widget build(BuildContext context) {
    Widget row(String k, String v, {bool accent = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(k, style: TextStyle(fontSize: 11, color: Midnight.label)),
          const Spacer(),
          Text(
            v,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: accent ? _violet : Midnight.ink,
            ),
          ),
        ],
      ),
    );
    return MidnightScaffold(
      tint: MidnightTint.violet,
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GradientButton(
              tint: MidnightTint.violet,
              label: 'تتبع الطلب',
              onPressed: onTrack,
            ),
            const SizedBox(height: 10),
            GradientButton(
              tint: MidnightTint.violet,
              ghost: true,
              label: 'متابعة التسوق',
              onPressed: onContinueShopping,
            ),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x268B5CF6),
                border: Border.all(
                  color: MidnightTint.violet.acc.withValues(alpha: 0.400),
                ),
              ),
              child: Icon(Icons.check, size: 34, color: _violet),
            ),
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              'طلبك اتأكد!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Midnight.ink,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'شكرًا يا $customerName، هنجهز طلبك ونشحنه في أقرب وقت، وهيوصلك إشعار أول ما يتحرك.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              height: 1.7,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(height: 24),
          GlassCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Column(
              children: [
                row('رقم الطلب', '#$orderNumber', accent: true),
                row(
                  'عدد المنتجات',
                  '${arabicDigits('$itemCount')} ${itemCount == 1 ? 'منتج' : 'منتجات'}',
                ),
                row('الإجمالي المدفوع', formatPrice(total)),
                row('التوصيل المتوقع', etaLabel),
                row('شركة الشحن', courier),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GlassCard(
            radius: 18,
            onTap: onTrack,
            child: Row(
              children: [
                Icon(Icons.chevron_left, color: _violet, size: 20),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'تتبع شحنتك لحظة بلحظة',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Midnight.ink,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'من التجهيز لحد باب البيت',
                      style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Icon(Icons.local_shipping_outlined, color: _violet, size: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
