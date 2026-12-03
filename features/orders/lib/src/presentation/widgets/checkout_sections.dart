import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/checkout.dart';
import '../../domain/entities/order.dart';
import 'orders_format.dart';

/// The delivery-speed picker (design r6): سريع / عادي / استلام من الفرع
/// as three side-by-side tiles. Pure UI (rule 12).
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
    final speeds = DeliverySpeed.values
        .where((s) => pickupEnabled || s != DeliverySpeed.pickup)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const OrdersHeading('سرعة التوصيل'),
        Row(
          children: [
            for (final speed in speeds)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    key: Key('orders.speed.${speed.name}'),
                    onTap: () => onSelected(speed),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 4,
                      ),
                      decoration: BoxDecoration(
                        color: speed == selected
                            ? MidnightTint.amber.acc.withValues(alpha: 0.122)
                            : Midnight.glass,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: speed == selected
                              ? MidnightTint.amber.acc.withValues(alpha: 0.600)
                              : Midnight.line,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            speed.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            speed.timeLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Midnight.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            speed.fee == 0 ? 'مجانًا' : ordersPrice(speed.fee),
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                              color: speed.fee == 0 ? ordersGreen : ordersAmber,
                            ),
                          ),
                        ],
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
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow(this.label, this.value, {this.bold = false, this.color});

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 14 : 12,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              color: bold ? Midnight.ink : Midnight.label,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 12,
            fontWeight: FontWeight.w900,
            color: color ?? (bold ? ordersAmber : Midnight.ink),
          ),
        ),
      ],
    ),
  );
}

/// The checkout totals card (design r6). Pure UI (rule 12) - every
/// number comes from [CheckoutDraft].
class CheckoutSummary extends StatelessWidget {
  const CheckoutSummary({super.key, required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final cart = draft.cart;
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _TotalsRow('المجموع الفرعي', ordersPrice(cart.subtotal)),
          if (cart.couponCode != null)
            _TotalsRow(
              'الخصم (${cart.couponCode})',
              '-${ordersPrice(cart.discount)}',
              color: ordersGreen,
            ),
          _TotalsRow(
            'التوصيل (${draft.speed.label})',
            ordersPrice(draft.speed.fee),
          ),
          _TotalsRow('رسوم الخدمة', ordersPrice(cart.serviceFee)),
          Divider(color: Midnight.line, height: 16),
          _TotalsRow('الإجمالي', ordersPrice(draft.total), bold: true),
        ],
      ),
    );
  }
}

/// The paid-totals card on the order detail (design r11).
class OrderTotalsCard extends StatelessWidget {
  const OrderTotalsCard({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) => GlassCard(
    radius: 18,
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        _TotalsRow('المجموع الفرعي', ordersPrice(order.subtotal)),
        if (order.couponCode != null)
          _TotalsRow(
            'الخصم (${order.couponCode})',
            '-${ordersPrice(order.discount)}',
            color: ordersGreen,
          ),
        _TotalsRow('التوصيل + الخدمة', ordersPrice(order.deliveryAndService)),
        Divider(color: Midnight.line, height: 16),
        _TotalsRow('الإجمالي المدفوع', ordersPrice(order.total), bold: true),
      ],
    ),
  );
}

/// One order card in the history list (design r12): glyph, title, time,
/// status, item summary, progress for ongoing orders, and the actions.
/// The host supplies the optional action callbacks (rule 11); an action
/// without a callback is not drawn. Pure UI (rule 12).
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.onTrack,
    this.onReorder,
    this.onRate,
  });

  final Order order;
  final VoidCallback? onTap;
  final VoidCallback? onTrack;
  final VoidCallback? onReorder;
  final VoidCallback? onRate;

  Widget _small(
    String label,
    VoidCallback onTap, {
    bool primary = false,
    Key? key,
  }) {
    final tint = MidnightTint.amber;
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          gradient: primary ? tint.gradient : null,
          color: primary ? null : Midnight.glass2,
          borderRadius: BorderRadius.circular(11),
          border: primary ? null : Border.all(color: Midnight.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: primary ? tint.ink : Midnight.ink,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ongoing = order.status.isOngoing;
    final icon = order.lines.isEmpty
        ? Icons.restaurant
        : orderLineIcon(order.lines.first.itemName);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: GlassCard(
        onTap: onTap,
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                OrderGlyph(icon: icon, size: 58),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${order.restaurantName} — ${order.orderNumber}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.placedLabel,
                        style: TextStyle(fontSize: 12, color: Midnight.muted),
                      ),
                    ],
                  ),
                ),
                StatusPill(status: order.status),
              ],
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(color: Midnight.line, height: 1),
            ),
            Text(
              order.itemsSummary,
              style: TextStyle(fontSize: 13, color: Midnight.label),
            ),
            if (ongoing) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: order.status == OrderStatus.onTheWay ? .7 : .35,
                  minHeight: 5,
                  backgroundColor: Midnight.glass2,
                  valueColor: const AlwaysStoppedAnimation(ordersAmber),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  ordersPrice(order.total),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: ordersAmber,
                  ),
                ),
                const Spacer(),
                if (ongoing && onTrack != null)
                  _small(
                    'تتبع مباشر',
                    onTrack!,
                    primary: true,
                    key: Key('orders.card.track.${order.id}'),
                  ),
                if (!ongoing && onReorder != null)
                  _small(
                    'إعادة الطلب',
                    onReorder!,
                    primary: true,
                    key: Key('orders.card.reorder.${order.id}'),
                  ),
                if (!ongoing &&
                    order.status == OrderStatus.delivered &&
                    onRate != null) ...[
                  const SizedBox(width: 8),
                  _small(
                    'قيم',
                    onRate!,
                    key: Key('orders.card.rate.${order.id}'),
                  ),
                ],
                if (onTap != null) ...[
                  const SizedBox(width: 8),
                  if (ongoing) _small('التفاصيل', onTap!),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
