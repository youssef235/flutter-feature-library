import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The order detail screen (design restaurant/r11): header, items,
/// paid totals, address and payment, actions. Arabic-first RTL, pure UI
/// (rule 12). The host wires [onTrack], [onReorder] and [onHelp]
/// (rule 11); an action without a callback is not drawn.
class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.onTrack,
    this.onReorder,
    this.onHelp,
  });

  /// Host navigation to the tracking screen for an ongoing order.
  final VoidCallback onTrack;
  final ValueChanged<Order>? onReorder;
  final ValueChanged<Order>? onHelp;

  Widget _place(IconData icon, String title, String? sub) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: GlassCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Icon(icon, color: ordersAmber),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
                if (sub != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    style: TextStyle(fontSize: 12.5, color: Midnight.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.selected;
        Widget body;
        if (order == null) {
          body = Center(
            child: Text(
              'اختار طلب من السجل',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'طلب ${order.orderNumber}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${order.restaurantName} — ${order.placedLabel}',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: Midnight.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusPill(status: order.status),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              OrdersHeading('الأصناف (${ordersDigits('${order.itemCount}')})'),
              GlassCard(
                radius: 18,
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (final line in order.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            OrderGlyph(
                              icon: orderLineIcon(line.itemName),
                              size: 42,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.label,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: Midnight.ink,
                                    ),
                                  ),
                                  if (line.customization != null)
                                    Text(
                                      line.customization!,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: Midnight.muted,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Text(
                              ordersPrice(line.lineTotal),
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w900,
                                color: Midnight.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OrderTotalsCard(order: order),
              const SizedBox(height: 12),
              _place(Icons.location_on, order.addressLabel, null),
              _place(
                Icons.credit_card,
                order.paymentLabel,
                order.status == OrderStatus.delivered ? 'تم الدفع بنجاح' : null,
              ),
              if (order.notes != null)
                _place(Icons.notes, 'ملاحظات: ${order.notes}', null),
              const SizedBox(height: 6),
              if (order.status.isOngoing) ...[
                GradientButton(
                  key: const Key('orders.track'),
                  tint: tint,
                  label: 'تتبع الطلب',
                  onPressed: onTrack,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  if (onReorder != null)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: GradientButton(
                          key: const Key('orders.reorder'),
                          tint: tint,
                          label: 'إعادة الطلب',
                          onPressed: () => onReorder!(order),
                        ),
                      ),
                    ),
                  if (onHelp != null)
                    Expanded(
                      child: GestureDetector(
                        key: const Key('orders.help'),
                        onTap: () => onHelp!(order),
                        child: Container(
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: Midnight.glass2,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: Text(
                            'مساعدة',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: Midnight.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        }
        return MidnightScaffold(
          tint: tint,
          child: Column(
            children: [
              const MidnightAppBar(title: 'تفاصيل الطلب'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
