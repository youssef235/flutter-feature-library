import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../../orders_strings.dart';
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
    this.isRated,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final OrdersStrings? strings;

  /// Host navigation to the order detail screen.
  final ValueChanged<Order> onOpenOrder;
  final ValueChanged<Order>? onTrack;
  final ValueChanged<Order>? onReorder;
  final ValueChanged<Order>? onRate;

  /// Host check: does this order already carry a rating? When it does, the
  /// card drops «قيم» instead of offering to rate the same order again.
  final Future<bool> Function(Order order)? isRated;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  int _tab = 0;

  /// Orders the host reports as already rated, and the ones we have asked
  /// about, so each card is checked once per load.
  final Set<int> _rated = <int>{};
  final Set<int> _asked = <int>{};

  /// One request per delivered order; the answer only ever adds to [_rated],
  /// and a rebuild is skipped when it was already known.
  void _checkRated(List<Order> orders) {
    final check = widget.isRated;
    if (check == null) return;
    for (final order in orders) {
      if (order.status != OrderStatus.delivered) continue;
      if (!_asked.add(order.id)) continue;
      check(order).then((rated) {
        if (!rated || !mounted || _rated.contains(order.id)) return;
        setState(() => _rated.add(order.id));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings ?? OrdersStrings.forAppLanguage;
    final tint = MidnightTint.app;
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
            _checkRated(state.past);
            body = orders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          s.noOrders,
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.ink,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _tab == 0 ? s.noOrdersHint : s.noPastOrders,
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
                            s.latestPast,
                            // A bare TextStyle carries no font family, so this
                            // heading fell back to the default font while the
                            // rest of the app drew in the app's own Arabic
                            // family. The token brings the family with it.
                            style: MidnightType.section.copyWith(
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
                          onRate:
                              widget.onRate == null || _rated.contains(order.id)
                              ? null
                              : () {
                                  // Ask again after the form closes: the
                                  // rating is written on the server, so the
                                  // card must stop offering «قيم».
                                  _asked.remove(order.id);
                                  widget.onRate!(order);
                                },
                        ),
                    ],
                  );
          }
          // r12: two pill tabs, 11.5/800, the active one on the tint's own
          // gradient with the tint's ink on top.
          Widget tab(int i, String label, Key key) {
            final on = _tab == i;
            return Expanded(
              child: GestureDetector(
                key: key,
                onTap: () => setState(() => _tab = i),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    gradient: on ? tint.gradient : null,
                    color: on ? null : Midnight.ink.withValues(alpha: .04),
                    borderRadius: BorderRadius.circular(
                      MidnightAppRadius.image,
                    ),
                    border: on ? null : Border.all(color: Midnight.line),
                  ),
                  child: Text(
                    label,
                    style: MidnightType.bodyStrong.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: on ? tint.ink : Midnight.muted,
                    ),
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              MidnightAppBar(title: s.myOrders),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 11),
                child: Row(
                  children: [
                    tab(0, s.tabOngoing, const Key('orders.tab.ongoing')),
                    const SizedBox(width: 8),
                    tab(1, s.tabPast, const Key('orders.tab.past')),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}
