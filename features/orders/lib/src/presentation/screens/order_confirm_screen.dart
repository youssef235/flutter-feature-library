import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The confirmation screen (design restaurant/r9): green check, recap
/// card, three stat tiles, track and home buttons. Arabic-first RTL, pure
/// UI (rule 12). The host wires [onTrack] (rule 11).
class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({super.key, required this.onBackHome, this.onTrack});

  /// Host navigation back to the app's home.
  final VoidCallback onBackHome;

  /// Host navigation to live tracking; the button is hidden without it.
  final VoidCallback? onTrack;

  Widget _stat(IconData icon, String value, String label) => Expanded(
    child: Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GlassCard(
        radius: 14,
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Icon(icon, size: 20, color: ordersAmber),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: Midnight.ink,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(fontSize: 12.5, color: Midnight.muted),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _row(String label, Widget value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Text(label, style: TextStyle(fontSize: 13.5, color: Midnight.label)),
        const SizedBox(width: 16),
        Expanded(
          child: Align(alignment: AlignmentDirectional.centerEnd, child: value),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.lastPlaced;
        if (order == null) {
          return MidnightScaffold(
            tint: tint,
            child: Center(
              child: Text(
                'مفيش طلب حديث',
                style: TextStyle(color: Midnight.muted),
              ),
            ),
          );
        }
        final valueStyle = TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w800,
          color: Midnight.ink,
        );
        return MidnightScaffold(
          tint: tint,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            children: [
              Center(
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ordersGreen.withValues(alpha: .15),
                    border: Border.all(
                      color: ordersGreen.withValues(alpha: .5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 52,
                    color: ordersGreen,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'تم استلام طلبك!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Midnight.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${order.restaurantName} أكّد طلبك وبدأ التحضير.\nهنبعتلك إشعار أول ما الطيار يتحرك.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.7,
                  color: Midnight.muted,
                ),
              ),
              const SizedBox(height: 22),
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _row(
                      'رقم الطلب',
                      Text(
                        order.orderNumber,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w900,
                          color: ordersAmber,
                        ),
                      ),
                    ),
                    _row(
                      'عدد الأصناف',
                      Text(
                        '${ordersDigits('${order.itemCount}')} أصناف',
                        style: valueStyle,
                      ),
                    ),
                    _row(
                      'الإجمالي المدفوع',
                      Text(
                        '${ordersPrice(order.total)} — ${order.paymentLabel}',
                        style: valueStyle,
                      ),
                    ),
                    _row(
                      'التوصيل إلى',
                      Text(order.addressLabel, style: valueStyle),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat(Icons.soup_kitchen_outlined, '١٥ دقيقة', 'وقت التحضير'),
                  _stat(Icons.schedule, '٣٠ دقيقة', 'الوصول المتوقع'),
                  _stat(Icons.two_wheeler, 'يُخصص قريبًا', 'الطيار'),
                ],
              ),
              const SizedBox(height: 22),
              if (onTrack != null) ...[
                GradientButton(
                  key: const Key('orders.trackLive'),
                  tint: tint,
                  label: 'تتبع الطلب مباشرة',
                  onPressed: onTrack,
                ),
                const SizedBox(height: 10),
              ],
              GestureDetector(
                key: const Key('orders.backHome'),
                onTap: onBackHome,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: Midnight.glass2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Midnight.line),
                  ),
                  child: Text(
                    'العودة للرئيسية',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
