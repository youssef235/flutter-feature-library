import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../../orders_strings.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The live tracking screen (design restaurant/r10) in the Atelier language:
/// a hairline timeline, the courier as a plain type row, and one accent
/// square marking the current step. Arabic-first RTL, pure UI (rule 12).
/// The host may wire [onCall] / [onChat] (rule 11).
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({
    super.key,
    this.onCall,
    this.onChat,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final OrdersStrings? strings;

  final VoidCallback? onCall;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? OrdersStrings.forAppLanguage;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final order = state.selected;
          if (order == null) {
            return Center(
              child: Text(
                s.pickOrder,
                style: MidnightType.body.copyWith(color: Midnight.muted),
              ),
            );
          }
          return _Body(order: order, onCall: onCall, onChat: onChat, s: s);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order, this.onCall, this.onChat, this.s});

  /// Null reads the app's own language.
  final OrdersStrings? s;

  final Order order;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  Widget _hairline() => Container(height: 1, color: Midnight.line);

  Widget _action(String label, VoidCallback? onTap, Key key) => Material(
    key: key,
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          label,
          style: MidnightType.bodyStrong.copyWith(color: Midnight.action),
        ),
      ),
    ),
  );

  Widget _marker(TrackingStepState state) {
    final color = switch (state) {
      TrackingStepState.done => Midnight.muted,
      TrackingStepState.current => Midnight.action,
      TrackingStepState.upcoming => Midnight.line,
    };
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(top: 6),
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = s ?? OrdersStrings.forAppLanguage;
    final courier = order.courier;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Text(
              t.trackOrder,
              style: MidnightType.label.copyWith(color: Midnight.muted),
            ),
            const Spacer(),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '#${ordersDigits('${order.id}')}',
                style: MidnightType.body.copyWith(
                  fontFeatures: MidnightType.tabular,
                  color: Midnight.muted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          order.isPickup ? t.readyPickupBranch : t.courierOnWay,
          style: MidnightType.displayXl.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 18),
        _hairline(),
        if (courier != null && !order.isPickup)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppMoney.serverText(courier.name),
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '★ ${ordersDigits('${courier.rating}')} · '
                        '${courier.vehicleLabel}',
                        style: MidnightType.body.copyWith(
                          fontSize: 12,
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onChat != null)
                  _action(t.chat, onChat, const Key('orders.chat')),
                if (onCall != null) ...[
                  const SizedBox(width: 20),
                  _action(t.call, onCall, const Key('orders.call')),
                ],
              ],
            ),
          ),
        _hairline(),
        const SizedBox(height: 6),
        if (order.visibleSteps.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              t.noTracking,
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          )
        else
          for (final step in order.visibleSteps) ...[
            Padding(
              key: Key('orders.step.${step.label}'),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _marker(step.state),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      AppMoney.serverText(step.label),
                      style: MidnightType.body.copyWith(
                        fontSize: 14,
                        fontWeight: step.state == TrackingStepState.current
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: step.state == TrackingStepState.upcoming
                            ? Midnight.muted
                            : Midnight.ink,
                      ),
                    ),
                  ),
                  Text(
                    AppMoney.serverText(step.timeLabel),
                    style: MidnightType.body.copyWith(
                      fontFeatures: MidnightType.tabular,
                      fontSize: 12,
                      color: step.state == TrackingStepState.current
                          ? Midnight.action
                          : Midnight.muted,
                    ),
                  ),
                ],
              ),
            ),
            if (step != order.visibleSteps.last) _hairline(),
          ],
      ],
    );
  }
}
