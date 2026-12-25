import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../../orders_strings.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The order detail screen (design restaurant/r11): header, items,
/// paid totals, address and payment, actions. Arabic-first RTL, pure UI
/// (rule 12). The host wires [onTrack], [onReorder] and [onHelp]
/// (rule 11); an action without a callback is not drawn.
/// The order step the payments side adds once Paymob settles an order. The
/// detail screen trusts it, and only it, for the paid status.
const String paidOnlineStep = 'اتدفع أونلاين';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({
    super.key,
    required this.onTrack,
    this.onReorder,
    this.onHelp,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final OrdersStrings? strings;

  /// Host navigation to the tracking screen for an ongoing order.
  final VoidCallback onTrack;
  final ValueChanged<Order>? onReorder;
  final ValueChanged<Order>? onHelp;

  Widget _fact(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text(
          label,
          style: MidnightType.body.copyWith(
            fontSize: 11,
            color: Midnight.muted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
        ),
      ],
    ),
  );

  Widget _bar({
    required String label,
    required VoidCallback onTap,
    Key? key,
    bool filled = false,
  }) => Material(
    key: key,
    color: filled ? Midnight.action : null,
    borderRadius: BorderRadius.circular(2),
    child: InkWell(
      borderRadius: BorderRadius.circular(2),
      onTap: onTap,
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: filled
            ? null
            : BoxDecoration(border: Border.all(color: Midnight.line)),
        child: Text(
          label,
          style: MidnightType.bodyStrong.copyWith(
            color: filled ? Midnight.bg : Midnight.ink,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = strings ?? OrdersStrings.forAppLanguage;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.selected;
        Widget body;
        if (order == null) {
          body = Center(
            child: Text(
              s.pickOrder,
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Row(
                children: [
                  Text(
                    s.orderWord,
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    order.orderNumber,
                    textDirection: TextDirection.ltr,
                    style: MidnightType.label.copyWith(
                      color: Midnight.action,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const Spacer(),
                  StatusPill(status: order.status),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                order.restaurantName,
                style: MidnightType.displayXl.copyWith(color: Midnight.ink),
              ),
              const SizedBox(height: 6),
              Text(
                AppMoney.serverText(order.placedLabel),
                style: MidnightType.body.copyWith(color: Midnight.muted),
              ),
              const SizedBox(height: 18),
              OrdersHeading(s.itemsHeading(ordersDigits('${order.itemCount}'))),
              Column(
                children: [
                  for (final line in order.lines)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Midnight.line),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppMoney.serverText(line.label),
                                  style: MidnightType.bodyStrong.copyWith(
                                    color: Midnight.ink,
                                  ),
                                ),
                                if (line.customization != null)
                                  Text(
                                    line.customization!,
                                    style: MidnightType.label.copyWith(
                                      color: Midnight.muted,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            ordersPrice(line.lineTotal),
                            style: MidnightType.bodyStrong.copyWith(
                              color: Midnight.ink,
                              fontFeatures: MidnightType.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              OrderTotalsCard(order: order),
              const SizedBox(height: 14),
              _fact(s.addressFact, order.addressLabel),
              _fact(s.paymentFact, order.paymentLabel),
              // Only the gateway's own paid step makes an order paid; a
              // delivered order on cash on delivery says nothing here.
              if (order.steps.any(
                (s) =>
                    s.label == paidOnlineStep &&
                    s.state == TrackingStepState.done,
              ))
                _fact(s.paymentStatusFact, s.paidOk),
              if (order.notes != null) _fact(s.notesFact, order.notes!),
              const SizedBox(height: 16),
              if (order.status.isOngoing) ...[
                _bar(
                  key: const Key('orders.track'),
                  label: s.trackOrder,
                  filled: true,
                  onTap: onTrack,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  if (onReorder != null)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: _bar(
                          key: const Key('orders.reorder'),
                          label: s.reorder,
                          onTap: () => onReorder!(order),
                        ),
                      ),
                    ),
                  if (onHelp != null)
                    Expanded(
                      child: _bar(
                        key: const Key('orders.help'),
                        label: s.help,
                        onTap: () => onHelp!(order),
                      ),
                    ),
                ],
              ),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              MidnightAppBar(title: s.orderDetailTitle),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}
