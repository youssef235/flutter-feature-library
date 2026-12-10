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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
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
                        color: speed == selected ? scheme.onSurface : null,
                        border: Border.all(
                          color: speed == selected
                              ? scheme.onSurface
                              : scheme.outlineVariant,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            speed.label,
                            style: text.labelLarge?.copyWith(
                              height: 1.2,
                              color: speed == selected
                                  ? scheme.surface
                                  : scheme.onSurface,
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
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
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
                ? text.titleMedium?.copyWith(color: scheme.onSurface)
                : text.bodyMedium?.copyWith(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
          ),
        ),
        Text(
          value,
          style: bold
              ? text.labelLarge?.copyWith(
                  fontSize: 15,
                  color: scheme.onSurface,
                  fontFeatures: MidnightType.tabular,
                )
              : text.bodyMedium?.copyWith(
                  color: color ?? scheme.onSurface,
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
    final scheme = Theme.of(context).colorScheme;
    final cart = draft.cart;
    return Column(
      children: [
        _TotalsRow('المجموع الفرعي', ordersPrice(cart.subtotal)),
        if (cart.couponCode != null)
          _TotalsRow(
            'الخصم (${cart.couponCode})',
            ordersPrice(cart.discount),
            color: scheme.primary,
          ),
        _TotalsRow(
          'التوصيل (${draft.speed.label})',
          ordersPrice(draft.deliveryFee),
        ),
        // رسوم الخدمة come from the backend; a zero row says nothing to the
        // customer, so it is hidden the same way the cart hides it.
        if (cart.serviceFee > 0)
          _TotalsRow('رسوم الخدمة', ordersPrice(cart.serviceFee)),
        const SizedBox(height: 8),
        Container(height: 1, color: scheme.outlineVariant),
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
  Widget build(BuildContext context) => Column(
    children: [
      _TotalsRow('المجموع الفرعي', ordersPrice(order.subtotal)),
      if (order.couponCode != null)
        _TotalsRow(
          'الخصم (${order.couponCode})',
          ordersPrice(order.discount),
          color: scheme.primary,
        ),
      _TotalsRow('التوصيل + الخدمة', ordersPrice(order.deliveryAndService)),
      const SizedBox(height: 6),
      Container(height: 1, color: scheme.outlineVariant),
      const SizedBox(height: 6),
      _TotalsRow('الإجمالي المدفوع', ordersPrice(order.total), bold: true),
    ],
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final ongoing = order.status.isOngoing;
    Widget link(String label, VoidCallback onTap, {bool accent = true}) =>
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 14),
            child: Text(
              label,
              style: text.labelMedium?.copyWith(
                color: accent ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ),
        );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // r12: a 14-radius card with a hairline, 20 from the sides, 8 apart.
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(MidnightAppRadius.card),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  key: Key('orders.card.tile.${order.id}'),
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.onSurface.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.restaurantName,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      // The number stays its own Text: it is an id, drawn
                      // LTR and tabular, and a screen reader reads it alone.
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              order.placedLabel,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium?.copyWith(
                                fontSize: 11,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            ' · ',
                            style: text.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            order.orderNumber,
                            textDirection: TextDirection.ltr,
                            style: text.bodyMedium?.copyWith(
                              fontSize: 11,
                              color: scheme.onSurfaceVariant,
                              fontFeatures: MidnightType.tabular,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusPill(status: order.status),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Text(
                order.itemsSummary,
                style: text.bodyMedium?.copyWith(
                  fontSize: 11,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            if (ongoing) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: order.status == OrderStatus.onTheWay ? .72 : .35,
                  minHeight: 5,
                  backgroundColor: scheme.onSurface.withValues(alpha: .09),
                  valueColor: AlwaysStoppedAnimation(scheme.primary),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  ordersPrice(order.total),
                  style: text.labelLarge?.copyWith(
                    color: scheme.primary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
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
                      style: text.labelMedium?.copyWith(
                        color: scheme.primary,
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
                      style: text.labelMedium?.copyWith(
                        color: scheme.primary,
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
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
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
