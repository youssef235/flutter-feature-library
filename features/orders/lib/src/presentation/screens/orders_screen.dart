import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';

/// The orders screen (design restaurant/r12): جارية / سابقة tabs with
/// order cards. Arabic-first RTL, pure UI (rule 12). The host may wire
/// the card actions ([onTrack], [onReorder], [onRate]) to other features
/// (rule 11); an action without a callback is not drawn.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({
    super.key,
    required this.onOpenOrder,
    this.onTrack,
    this.onReorder,
    this.onRate,
  });

  /// Host navigation to the order detail screen.
  final ValueChanged<Order> onOpenOrder;
  final ValueChanged<Order>? onTrack;
  final ValueChanged<Order>? onReorder;
  final ValueChanged<Order>? onRate;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return MidnightScaffold(
      tint: tint,
      child: BlocBuilder<OrdersCubit, OrdersState>(
        builder: (context, state) {
          Widget body;
          if (state.status == OrdersStatus.loading ||
              state.status == OrdersStatus.initial) {
            body = const Center(child: CircularProgressIndicator());
          } else {
            final orders = _tab == 0 ? state.ongoing : state.past;
            body = orders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'مفيش طلبات هنا لسه',
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _tab == 0
                              ? 'لما تطلب من أي مطعم، الطلب هيظهر هنا.'
                              : 'مفيش طلبات خلصت لحد دلوقتي.',
                          textAlign: TextAlign.center,
                          style: MidnightType.body.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 20),
                    children: [
                      if (_tab == 1)
                        Padding(
                          padding: EdgeInsets.fromLTRB(22, 4, 22, 8),
                          child: Text(
                            'أحدث الطلبات السابقة',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Midnight.label,
                            ),
                          ),
                        ),
                      for (final order in orders)
                        OrderCard(
                          order: order,
                          onTap: () => widget.onOpenOrder(order),
                          onTrack: widget.onTrack == null
                              ? null
                              : () => widget.onTrack!(order),
                          onReorder: widget.onReorder == null
                              ? null
                              : () => widget.onReorder!(order),
                          onRate: widget.onRate == null
                              ? null
                              : () => widget.onRate!(order),
                        ),
                    ],
                  );
          }
          Widget tab(int i, String label) => Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              behavior: HitTestBehavior.opaque,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _tab == i ? Midnight.ink : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  style: MidnightType.bodyStrong.copyWith(
                    color: _tab == i ? Midnight.ink : Midnight.muted,
                  ),
                ),
              ),
            ),
          );
          return Column(
            children: [
              const MidnightAppBar(title: 'طلباتي'),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: Midnight.line)),
                ),
                child: Row(children: [tab(0, 'جارية'), tab(1, 'سابقة')]),
              ),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}
