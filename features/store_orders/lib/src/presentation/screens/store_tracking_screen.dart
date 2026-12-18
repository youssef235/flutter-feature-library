import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../cubit/store_orders_cubit.dart';
import 'store_orders_screen.dart' show arabicDigits, formatPrice;

/// The order tracking screen in the Atelier language: the courier as a hairline
/// row, the timeline as square marks on a hairline rail, the lines and the
/// totals as hairline rows. Pure UI (rule 12).
class StoreTrackingScreen extends StatelessWidget {
  const StoreTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
      builder: (context, state) {
        final order = state.detail;
        final title = order == null ? 'تتبع الطلب' : 'طلب رقم ${order.number}';
        Widget body;
        if (state.detailStatus == StoreOrdersStatus.loading ||
            state.detailStatus == StoreOrdersStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.detailStatus == StoreOrdersStatus.failure ||
            order == null) {
          body = ErrorRetry(
            message: state.errorMessage ?? 'حصل خطأ',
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
                    border: Border(
                      bottom: BorderSide(color: Midnight.line),
                    ),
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
                              'شحنتك ${order.statusLabel}',
                              style: MidnightType.bodyStrong.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'رقم التتبع ${order.trackingNumber}',
                              style: MidnightType.label.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        order.etaLabel,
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
                  'حالة الشحنة',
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
                for (final line in order.lines) _LineTile(line: line),
                _Totals(order: order),
              ],
              if (context.read<StoreOrdersCubit>().canUploadPrescription)
                _PrescriptionBlock(order: order, state: state),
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
                  Expanded(
                    child: Container(width: 1, color: Midnight.line),
                  ),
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
                    step.title,
                    style: MidnightType.body.copyWith(
                      color: pending ? Midnight.muted : Midnight.ink,
                      fontWeight: current ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (step.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      step.subtitle,
                      style: MidnightType.label.copyWith(
                        color: Midnight.muted,
                      ),
                    ),
                  ],
                  if (step.atLabel.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      step.atLabel,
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

/// The prescription photo row: attach it, or say the pharmacy already has it.
/// The bytes never come back to this screen as an address; only whether the
/// order carries a photo.
class _PrescriptionBlock extends StatelessWidget {
  const _PrescriptionBlock({required this.order, required this.state});

  final StoreOrderDetail order;
  final StoreOrdersState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreOrdersCubit>();
    final uploading = state.prescriptionStatus == StoreOrdersStatus.loading;
    final failed = state.prescriptionStatus == StoreOrdersStatus.failure;
    final attached = order.hasPrescription;
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Midnight.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            attached ? 'الروشتة مرفوعة' : 'ارفع صورة الروشتة',
            style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
          ),
          const SizedBox(height: 6),
          Text(
            attached
                ? 'الصيدلية شايفاها على الطلب. تقدر تستبدلها بصورة أوضح.'
                : 'صوّر الروشتة، والصيدلية هتقراها من الطلب نفسه.',
            style: MidnightType.label.copyWith(color: Midnight.muted),
          ),
          if (failed && state.prescriptionError != null) ...[
            const SizedBox(height: 6),
            Text(
              state.prescriptionError!,
              style: MidnightType.label.copyWith(color: Midnight.action),
            ),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: uploading ? null : cubit.uploadPrescription,
            child: Text(
              uploading
                  ? 'بنرفع الصورة...'
                  : attached
                  ? 'استبدال الصورة'
                  : 'اختيار صورة',
            ),
          ),
        ],
      ),
    );
  }
}

class _LineTile extends StatelessWidget {
  const _LineTile({required this.line});

  final StoreOrderLine line;

  @override
  Widget build(BuildContext context) {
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
                  line.name,
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  // The price beside the line is the line total, so the unit
                  // price is spelled out when the quantity is above one.
                  [
                    if (line.optionsLabel.isNotEmpty) line.optionsLabel,
                    '${arabicDigits('${line.quantity}')} قطع',
                    if (line.quantity > 1)
                      '${formatPrice(line.unitPrice)} للقطعة',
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
  const _Totals({required this.order});

  final StoreOrderDetail order;

  @override
  Widget build(BuildContext context) {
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
          row('المجموع الفرعي', formatPrice(order.subtotal)),
          row('خصم التخفيضات', '${formatPrice(order.seasonDiscount)}'),
          row('الشحن', formatPrice(order.shippingCost)),
          const SizedBox(height: 4),
          Divider(height: 1, thickness: 1, color: Midnight.line),
          const SizedBox(height: 4),
          row('الإجمالي', formatPrice(order.total), bold: true),
        ],
      ),
    );
  }
}
