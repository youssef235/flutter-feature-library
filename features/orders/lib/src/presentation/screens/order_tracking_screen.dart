import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/orders_format.dart';

/// The live tracking screen (design restaurant/r10) in the Atelier language:
/// a hairline timeline, the courier as a plain type row, and one accent
/// square marking the current step. Arabic-first RTL, pure UI (rule 12).
/// The host may wire [onCall] / [onChat] (rule 11).
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, this.onCall, this.onChat});

  final VoidCallback? onCall;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          final order = state.selected;
          if (order == null) {
            return Center(
              child: Text(
                'اختار طلب من السجل',
                style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
            );
          }
          return _Body(order: order, onCall: onCall, onChat: onChat);
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.order, this.onCall, this.onChat});

  final Order order;
  final VoidCallback? onCall;
  final VoidCallback? onChat;

  Widget _hairline() => Container(height: 1, color: scheme.outlineVariant);

  Widget _action(String label, VoidCallback? onTap, Key key) => Material(
    key: key,
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(
          label,
          style: text.labelLarge?.copyWith(color: scheme.primary),
        ),
      ),
    ),
  );

  Widget _marker(TrackingStepState state) {
    final color = switch (state) {
      TrackingStepState.done => scheme.onSurfaceVariant,
      TrackingStepState.current => scheme.primary,
      TrackingStepState.upcoming => scheme.outlineVariant,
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
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final courier = order.courier;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Row(
          children: [
            Text(
              'تتبع الطلب',
              style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const Spacer(),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '#${ordersDigits('${order.id}')}',
                style: text.bodyMedium?.copyWith(
                  fontFeatures: MidnightType.tabular,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          order.isPickup ? 'طلبك جاهز للاستلام من الفرع' : 'الطيار في الطريق إليك',
          style: MidnightType.displayXl.copyWith(color: scheme.onSurface),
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
                        courier.name,
                        style: text.labelLarge?.copyWith(
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '★ ${ordersDigits('${courier.rating}')} · '
                        '${courier.vehicleLabel}',
                        style: text.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onChat != null)
                  _action('راسل', onChat, const Key('orders.chat')),
                if (onCall != null) ...[
                  const SizedBox(width: 20),
                  _action('اتصل', onCall, const Key('orders.call')),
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
              'مفيش تتبع متاح للطلب ده',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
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
                      step.label,
                      style: text.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: step.state == TrackingStepState.current
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: step.state == TrackingStepState.upcoming
                            ? scheme.onSurfaceVariant
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    step.timeLabel,
                    style: text.bodyMedium?.copyWith(
                      fontFeatures: MidnightType.tabular,
                      fontSize: 12,
                      color: step.state == TrackingStepState.current
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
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
