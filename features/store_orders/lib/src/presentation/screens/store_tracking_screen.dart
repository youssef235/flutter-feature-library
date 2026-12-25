import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../../store_orders_strings.dart';
import '../cubit/store_orders_cubit.dart';
import 'store_orders_screen.dart' show arabicDigits, formatPrice;

/// The order tracking screen in the Atelier language: the courier as a hairline
/// row, the timeline as square marks on a hairline rail, the lines and the
/// totals as hairline rows. Pure UI (rule 12).
class StoreTrackingScreen extends StatelessWidget {
  const StoreTrackingScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreOrdersStrings? strings;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreOrdersStrings.forAppLanguage;
    return BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
      builder: (context, state) {
        final order = state.detail;
        final title = order == null
            ? s.trackOrder
            : s.orderNumber(order.number);
        Widget body;
        if (state.detailStatus == StoreOrdersStatus.loading ||
            state.detailStatus == StoreOrdersStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.detailStatus == StoreOrdersStatus.failure ||
            order == null) {
          body = ErrorRetry(
            message: state.errorMessage ?? s.error,
            onRetry: context.read<StoreOrdersCubit>().retry,
          );
        } else {
          body = ListView(
            padding: AppFrameInsets.list(context),
            children: [
              if (order.courier.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Midnight.line)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.local_shipping_outlined,
                        color: Midnight.muted,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.shipmentStatus(
                                PlatformStatus.of(order.statusLabel),
                              ),
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.trackingNumber(
                                AppMoney.code(order.trackingNumber),
                              ),
                              style: MidnightType.label.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppMoney.serverText(order.etaLabel),
                        style: MidnightType.label.copyWith(
                          color: Midnight.action,
                        ),
                      ),
                    ],
                  ),
                ),
              if (order.steps.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  s.shipmentStatusTitle,
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < order.steps.length; i++)
                  _StepTile(
                    step: order.steps[i],
                    last: i == order.steps.length - 1,
                  ),
              ],
              if (order.lines.isNotEmpty) ...[
                const SizedBox(height: 8),
                Divider(height: 1, thickness: 1, color: Midnight.line),
                for (final line in order.lines) _LineTile(line: line, s: s),
                _Totals(order: order, s: s),
              ],
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              MidnightAppBar(title: title),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.last});

  final StoreOrderStep step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final done = step.state == StoreOrderStepState.done;
    final current = step.state == StoreOrderStepState.current;
    final pending = step.state == StoreOrderStepState.pending;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 16,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 3),
                  decoration: BoxDecoration(
                    color: done ? Midnight.action : null,
                    border: Border.all(
                      color: done
                          ? Midnight.action
                          : current
                          ? Midnight.action
                          : Midnight.line,
                      width: current ? 1.5 : 1,
                    ),
                  ),
                ),
                if (!last)
                  Expanded(child: Container(width: 1, color: Midnight.line)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // A step is the platform's word, like the status above it.
                    PlatformStatus.of(step.title),
                    style: MidnightType.body.copyWith(
                      color: pending ? Midnight.muted : Midnight.ink,
                      fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (step.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      AppMoney.serverText(step.subtitle),
                      style: MidnightType.label.copyWith(color: Midnight.muted),
                    ),
                  ],
                  if (step.atLabel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      AppMoney.serverText(step.atLabel),
                      style: MidnightType.micro.copyWith(
                        color: Midnight.muted,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line, this.s});

  final StoreOrderLine line;

  /// Null reads the app's own language.
  final StoreOrdersStrings? s;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreOrdersStrings.forAppLanguage;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            color: Midnight.placeholder,
            child: ContentImage(
              imageUrl: line.imageUrl,
              iconKey: line.iconKey,
              iconSize: 20,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppMoney.serverText(line.name),
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  // The price beside the line is the line total, so the unit
                  // price is spelled out when the quantity is above one.
                  [
                    if (line.optionsLabel.isNotEmpty)
                      AppMoney.serverText(line.optionsLabel),
                    t.pieces(arabicDigits('${line.quantity}')),
                    if (line.quantity > 1) t.each(formatPrice(line.unitPrice)),
                  ].join(' — '),
                  style: MidnightType.label.copyWith(color: Midnight.muted),
                ),
              ],
            ),
          ),
          Text(
            formatPrice(line.lineTotal),
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
        ],
      ),
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals({required this.order, this.s});

  /// Null reads the app's own language.
  final StoreOrdersStrings? s;

  final StoreOrderDetail order;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreOrdersStrings.forAppLanguage;
    Widget row(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold
                  ? MidnightType.bodyStrong.copyWith(color: Midnight.ink)
                  : MidnightType.label.copyWith(color: Midnight.muted),
            ),
          ),
          Text(
            value,
            style: bold
                ? MidnightType.bodyStrong.copyWith(color: Midnight.ink)
                : MidnightType.body.copyWith(color: Midnight.ink),
          ),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Midnight.line)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Column(
        children: [
          row(t.subtotal, formatPrice(order.subtotal)),
          row(t.seasonDiscount, '${formatPrice(order.seasonDiscount)}'),
          row(t.shipping, formatPrice(order.shippingCost)),
          const SizedBox(height: 4),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          const SizedBox(height: 4),
          row(t.total, formatPrice(order.total), bold: true),
        ],
      ),
    );
  }
}
