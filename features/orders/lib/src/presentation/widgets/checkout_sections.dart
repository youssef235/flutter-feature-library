import '../../orders_strings.dart';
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
    this.strings,
  });

  /// Null reads the app's own language.
  final OrdersStrings? strings;

  final DeliverySpeed selected;
  final int? number;
  final bool pickupEnabled;
  final ValueChanged<DeliverySpeed> onSelected;

  @override
  Widget build(BuildContext context) {
    final t = strings ?? OrdersStrings.forAppLanguage;
    final speeds = DeliverySpeed.values
        .where((s) => pickupEnabled || s != DeliverySpeed.pickup)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OrdersHeading(t.deliverySpeed, number: number),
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
  const CheckoutSummary({super.key, required this.draft, this.strings});

  /// Null reads the app's own language.
  final OrdersStrings? strings;

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final t = strings ?? OrdersStrings.forAppLanguage;
    final cart = draft.cart;
    return Column(
      children: [
        _TotalsRow(t.subtotal, ordersPrice(cart.subtotal)),
        if (cart.couponCode != null)
          _TotalsRow(
            t.discount(cart.couponCode ?? ''),
            ordersPrice(cart.discount),
            color: Midnight.action,
          ),
        _TotalsRow(
          t.delivery(draft.speed.label),
          ordersPrice(draft.deliveryFee),
        ),
        // رسوم الخدمة come from the backend; a zero row says nothing to the
        // customer, so it is hidden the same way the cart hides it.
        if (cart.serviceFee > 0)
          _TotalsRow(t.serviceFee, ordersPrice(cart.serviceFee)),
        const SizedBox(height: 8),
        Container(height: 1, color: Midnight.line),
        const SizedBox(height: 10),
        _TotalsRow(t.total, ordersPrice(draft.total), bold: true),
      ],
    );
  }
}

/// The paid-totals card on the order detail (design r11).
class OrderTotalsCard extends StatelessWidget {
  const OrderTotalsCard({super.key, required this.order, this.strings});

  /// Null reads the app's own language.
  final OrdersStrings? strings;

  final Order order;

  @override
  Widget build(BuildContext context) {
    final t = strings ?? OrdersStrings.forAppLanguage;
    return Column(
      children: [
        _TotalsRow(t.subtotal, ordersPrice(order.subtotal)),
        if (order.couponCode != null)
          _TotalsRow(
            t.discount(order.couponCode ?? ''),
            ordersPrice(order.discount),
            color: Midnight.action,
          ),
        _TotalsRow(t.deliveryAndService, ordersPrice(order.deliveryAndService)),
        const SizedBox(height: 6),
        Container(height: 1, color: Midnight.line),
        const SizedBox(height: 6),
        _TotalsRow(t.paidTotal, ordersPrice(order.total), bold: true),
      ],
    );
  }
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
    final t = OrdersStrings.forAppLanguage;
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
                color: accent ? Midnight.action : Midnight.muted,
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
          border: Border.all(color: Midnight.line),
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
                    color: Midnight.ink.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    size: 20,
                    color: Midnight.muted,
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
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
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
                              AppMoney.serverText(order.placedLabel),
                              overflow: TextOverflow.ellipsis,
                              style: MidnightType.body.copyWith(
                                fontSize: 11,
                                color: Midnight.muted,
                              ),
                            ),
                          ),
                          Text(
                            ' · ',
                            style: MidnightType.body.copyWith(
                              fontSize: 11,
                              color: Midnight.muted,
                            ),
                          ),
                          Text(
                            order.orderNumber,
                            textDirection: TextDirection.ltr,
                            style: MidnightType.body.copyWith(
                              fontSize: 11,
                              color: Midnight.muted,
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
                border: Border(top: BorderSide(color: Midnight.line)),
              ),
              child: Text(
                order.itemsSummary,
                style: MidnightType.body.copyWith(
                  fontSize: 11,
                  color: Midnight.muted,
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
                  backgroundColor: Midnight.ink.withValues(alpha: .09),
                  valueColor: AlwaysStoppedAnimation(Midnight.action),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  ordersPrice(order.total),
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.action,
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
                      t.liveTracking,
                      style: MidnightType.label.copyWith(
                        color: Midnight.action,
                      ),
                    ),
                  ),
                if (!ongoing && onReorder != null)
                  GestureDetector(
                    key: Key('orders.card.reorder.${order.id}'),
                    onTap: onReorder,
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      t.reorder,
                      style: MidnightType.label.copyWith(
                        color: Midnight.action,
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
                        t.rate,
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ),
                  ),
                if (onTap != null && ongoing)
                  link(t.details, onTap!, accent: false),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
