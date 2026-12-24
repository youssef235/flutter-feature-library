import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/checkout.dart';
import '../../orders_config.dart';
import '../../orders_strings.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';
import '../widgets/orders_format.dart';

/// The checkout in the Atelier language: numbered sections, hairline rows
/// instead of cards, an underlined note field and one filled action.
/// Arabic-first RTL, pure UI (rule 12). The host may supply
/// [onChangeAddress] / [onChangePayment] to show the تغيير links (rule 11:
/// it wires the other features).
class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({
    super.key,
    this.config = const OrdersConfig(),
    this.onChangeAddress,
    this.onChangePayment,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final OrdersStrings? strings;

  final OrdersConfig config;
  final VoidCallback? onChangeAddress;
  final VoidCallback? onChangePayment;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? OrdersStrings.forAppLanguage;
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        final draft = state.draft;
        Widget body;
        if (draft == null) {
          body = Center(
            child: Text(
              s.startFromCart,
              style: MidnightType.body.copyWith(color: Midnight.muted),
            ),
          );
        } else {
          final pickup = draft.speed == DeliverySpeed.pickup;
          final parts = (draft.addressLabel ?? '').split(' — ');
          var section = 0;
          final addressNumber = pickup ? null : ++section;
          final speedNumber = ++section;
          final paymentNumber = ++section;
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              if (!pickup) ...[
                OrdersHeading(s.deliveryAddress, number: addressNumber),
                _InfoRow(
                  title: draft.canConfirm ? parts.first : s.addDeliveryAddress,
                  subtitle: draft.canConfirm
                      ? (parts.length > 1 ? parts.sublist(1).join(' — ') : '')
                      : s.requiredToOrder,
                  onChange: onChangeAddress,
                ),
                const SizedBox(height: 20),
              ],
              DeliverySpeedPicker(
                strings: s,
                number: speedNumber,
                selected: draft.speed,
                pickupEnabled: config.pickupEnabled,
                onSelected: (speed) =>
                    context.read<OrdersCubit>().selectSpeed(speed),
              ),
              const SizedBox(height: 22),
              OrdersHeading(s.paymentMethod, number: paymentNumber),
              _InfoRow(
                title: draft.paymentLabel,
                subtitle:
                    draft.paymentLabel == CheckoutDraft.defaultPaymentLabel
                    ? s.cashOnDelivery
                    : '',
                onChange: onChangePayment,
              ),
              if (config.notesEnabled) ...[
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: Midnight.line)),
                  ),
                  child: TextField(
                    key: const Key('orders.notes'),
                    style: MidnightType.body.copyWith(color: Midnight.ink),
                    decoration: InputDecoration(
                      hintText: s.notesHint,
                      hintStyle: MidnightType.body.copyWith(
                        color: Midnight.muted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (notes) =>
                        context.read<OrdersCubit>().setNotes(notes),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              CheckoutSummary(draft: draft, strings: s),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          bottom: draft == null
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.status == OrdersStatus.failure &&
                          state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(bottom: 8),
                          child: Text(
                            state.errorMessage!,
                            key: const Key('orders.confirm.error'),
                            textAlign: TextAlign.center,
                            style: MidnightType.body.copyWith(
                              color: Midnight.action,
                            ),
                          ),
                        ),
                      Material(
                        key: const Key('orders.confirm'),
                        color:
                            state.status == OrdersStatus.placing ||
                                !draft.canConfirm
                            ? Midnight.action.withValues(alpha: .4)
                            : Midnight.action,
                        borderRadius: BorderRadius.circular(2),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(2),
                          onTap:
                              state.status == OrdersStatus.placing ||
                                  !draft.canConfirm
                              ? null
                              : () => context.read<OrdersCubit>().confirm(),
                          child: SizedBox(
                            height: 48,
                            child: Center(
                              child: Text(
                                s.confirmOrder(ordersPrice(draft.total)),
                                style: MidnightType.bodyStrong.copyWith(
                                  color: Midnight.bg,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          child: Column(
            children: [
              MidnightAppBar(title: s.checkoutTitle),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// A hairline row: a title, a muted second line and an optional accent link.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.subtitle, this.onChange});

  final String title;
  final String subtitle;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Midnight.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: MidnightType.body.copyWith(
                      fontSize: 11,
                      color: Midnight.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onChange != null)
            GestureDetector(
              onTap: onChange,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Text(
                  OrdersStrings.forAppLanguage.change,
                  style: MidnightType.body.copyWith(color: Midnight.action),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
