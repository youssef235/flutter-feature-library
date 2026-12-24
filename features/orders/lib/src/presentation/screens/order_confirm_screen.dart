import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../orders_strings.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The confirmation screen in the Atelier language: kicker with the order
/// number, one display line, a three-dot status strip, hairline recap rows
/// and one filled action. Arabic-first RTL, pure UI (rule 12). The host
/// wires [onTrack] (rule 11).
class OrderConfirmScreen extends StatelessWidget {
  const OrderConfirmScreen({
    super.key,
    required this.onBackHome,
    this.onTrack,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final OrdersStrings? strings;

  /// Host navigation back to the app's home.
  final VoidCallback onBackHome;

  /// Host navigation to live tracking; the button is hidden without it.
  final VoidCallback? onTrack;

  Widget _step(String label, {required bool done}) => Expanded(
    child: Column(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: done ? Midnight.action : Midnight.line,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          label,
          style: MidnightType.label.copyWith(
            color: done ? Midnight.ink : Midnight.muted,
          ),
        ),
      ],
    ),
  );

  Widget _stat(String value, String label) => Expanded(
    child: Column(
      children: [
        Text(
          value,
          style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 4),
        Text(label, style: MidnightType.label.copyWith(color: Midnight.muted)),
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Text(
          label,
          style: MidnightType.body.copyWith(
            fontSize: 11,
            color: Midnight.muted,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: MidnightType.bodyStrong.copyWith(
                color: Midnight.ink,
                fontFeatures: MidnightType.tabular,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = strings ?? OrdersStrings.forAppLanguage;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final order = state.lastPlaced;
        if (order == null) {
          return MidnightScaffold(
            child: Center(
              child: Text(
                s.noRecentOrder,
                style: MidnightType.body.copyWith(color: Midnight.muted),
              ),
            ),
          );
        }
        return MidnightScaffold(
          bottom: Column(
            children: [
              if (onTrack != null)
                Material(
                  key: const Key('orders.trackLive'),
                  color: Midnight.action,
                  borderRadius: BorderRadius.circular(2),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(2),
                    onTap: onTrack,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          s.trackNow,
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.bg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              GestureDetector(
                key: const Key('orders.backHome'),
                behavior: HitTestBehavior.opaque,
                onTap: onBackHome,
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    s.backHome,
                    style: MidnightType.body.copyWith(color: Midnight.muted),
                  ),
                ),
              ),
            ],
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            children: [
              Row(
                children: [
                  Text(
                    order.orderNumber,
                    textDirection: TextDirection.ltr,
                    style: MidnightType.label.copyWith(
                      color: Midnight.action,
                      fontFeatures: MidnightType.tabular,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      order.restaurantName,
                      style: MidnightType.label.copyWith(color: Midnight.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s.orderReceived,
                style: MidnightType.displayXl.copyWith(color: Midnight.ink),
              ),
              const SizedBox(height: 10),
              Text(
                order.isPickup ? s.confirmPickupBody : s.confirmDeliveryBody,
                style: MidnightType.body.copyWith(
                  color: Midnight.muted,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: order.isPickup
                    ? [
                        _step(s.stepOrdered, done: true),
                        _step(s.stepReadyPickup, done: false),
                      ]
                    : [
                        _step(s.stepOrdered, done: true),
                        _step(s.stepPreparing, done: true),
                        _step(s.stepDelivering, done: false),
                      ],
              ),
              const SizedBox(height: 24),
              _row(
                s.itemsCount,
                s.itemsCountValue(ordersDigits('${order.itemCount}')),
              ),
              _row(
                s.paidTotal,
                '${ordersPrice(order.total)} — ${order.paymentLabel}',
              ),
              if (order.isPickup)
                _row(s.pickupFrom, s.branch)
              else
                _row(s.deliverTo, order.addressLabel),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Midnight.line),
                    bottom: BorderSide(color: Midnight.line),
                  ),
                ),
                child: Row(
                  children: [
                    _stat(s.fifteenMin, s.prepTime),
                    if (!order.isPickup) ...[
                      _stat(s.thirtyMin, s.expectedArrival),
                      _stat(s.courierSoon, s.courier),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
