import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/checkout.dart';
import '../../domain/entities/order.dart';
import 'orders_format.dart';

/// The delivery-speed picker in the Atelier language: three equal cells with
/// hairlines, the chosen one filled with ink, and the chosen window written
/// under them. Pure UI (rule 12).
class DeliverySpeedPicker extends StatelessWidget {
  const DeliverySpeedPicker({
    super.key,
    required this.selected,
    required this.pickupEnabled,
    required this.onSelected,
    this.number,
  });

  final DeliverySpeed selected;
  final int? number;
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
        OrdersHeading('سرعة التوصيل', number: number),
        Row(
          children: [
            for (final speed in speeds)
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: GestureDetector(
                    key: Key('orders.speed.${speed.name}'),
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelected(speed),
                    child: Container(
                      height: 54,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: speed == selected ? Midnight.ink : null,
                        border: Border.all(
                          color: speed == selected
                              ? Midnight.ink
                              : Midnight.line,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            speed.label,
                            style: MidnightType.bodyStrong.copyWith(
                              height: 1.2,
                              color: speed == selected
                                  ? Midnight.bg
                                  : Midnight.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            speed.fee == 0 ? 'مجانًا' : ordersPrice(speed.fee),
                            style: MidnightType.label.copyWith(
                              height: 1.2,
                              color: speed == selected
                                  ? Midnight.bg
                                  : Midnight.muted,
                              fontFeatures: MidnightType.tabular,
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
        const SizedBox(height: 8),
        Text(
          selected.timeLabel,
          style: MidnightType.label.copyWith(color: Midnight.muted),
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

/// The checkout totals in the Atelier language: hairline rows and a rule
/// before the total. Every number comes from [CheckoutDraft].
class CheckoutSummary extends StatelessWidget {
  const CheckoutSummary({super.key, required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final cart = draft.cart;
    return Column(
      children: [
        _TotalsRow('المجموع الفرعي', ordersPrice(cart.subtotal)),
        if (cart.couponCode != null)
          _TotalsRow(
            'الخصم (${cart.couponCode})',
            ordersPrice(cart.discount),
            color: Midnight.accent,
          ),
        _TotalsRow(
          'التوصيل (${draft.speed.label})',
          ordersPrice(draft.speed.fee),
        ),
        _TotalsRow('رسوم الخدمة', ordersPrice(cart.serviceFee)),
        const SizedBox(height: 8),
        Container(height: 1, color: Midnight.line),
        const SizedBox(height: 10),
        _TotalsRow('الإجمالي', ordersPrice(draft.total), bold: true),
      ],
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

  @override
  Widget build(BuildContext context) {
    final ongoing = order.status.isOngoing;
    Widget link(String label, VoidCallback onTap, {bool accent = true}) =>
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: Text(
              label,
              style: MidnightType.label.copyWith(
                color: accent ? Midnight.accent : Midnight.muted,
              ),
            ),
          ),
        );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Midnight.line)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              order.restaurantName,
                              overflow: TextOverflow.ellipsis,
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                          ),
                          Text(
                            ' — ',
                            style: MidnightType.bodyStrong.copyWith(
                              color: Midnight.muted,
                            ),
                          ),
                          Text(
                            order.orderNumber,
                            textDirection: TextDirection.ltr,
                            style: MidnightType.bodyStrong.copyWith(
                              color: Midnight.muted,
                              fontFeatures: MidnightType.tabular,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.placedLabel,
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                StatusPill(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              order.itemsSummary,
              style: MidnightType.body.copyWith(
                fontSize: 11,
                color: Midnight.muted,
              ),
            ),
            if (ongoing) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: order.status == OrderStatus.onTheWay ? .7 : .35,
                minHeight: 2,
                backgroundColor: Midnight.line,
                valueColor: AlwaysStoppedAnimation(Midnight.accent),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  ordersPrice(order.total),
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.ink,
                    fontFeatures: MidnightType.tabular,
                  ),
                ),
                const Spacer(),
                if (ongoing && onTrack != null)
                  GestureDetector(
                    key: Key('orders.card.track.${order.id}'),
                    onTap: onTrack,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      'تتبع مباشر',
                      style: MidnightType.label.copyWith(
                        color: Midnight.accent,
                      ),
                    ),
                  ),
                if (!ongoing && onReorder != null)
                  GestureDetector(
                    key: Key('orders.card.reorder.${order.id}'),
                    onTap: onReorder,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      'إعادة الطلب',
                      style: MidnightType.label.copyWith(
                        color: Midnight.accent,
                      ),
                    ),
                  ),
                if (!ongoing &&
                    order.status == OrderStatus.delivered &&
                    onRate != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: GestureDetector(
                      key: Key('orders.card.rate.${order.id}'),
                      onTap: onRate,
                      behavior: HitTestBehavior.opaque,
                      child: Text(
                        'قيم',
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ),
                  ),
                if (onTap != null && ongoing) link('التفاصيل', onTap!, accent: false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
