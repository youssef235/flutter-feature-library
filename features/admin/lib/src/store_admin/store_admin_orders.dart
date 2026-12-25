import 'package:app_core/app_core.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_layout.dart';
import 'store_admin_strings.dart';
import 'store_admin_summary.dart';
import 'store_admin_tables.dart';

/// "05/12 · 12:30 م" from the server's ISO timestamp; the raw string when it
/// cannot be parsed, so a surprise format never blanks the row.
String placedLabel(String raw, StoreAdminStrings s) {
  final t = DateTime.tryParse(raw);
  if (t == null) return raw;
  final local = t.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final mo = local.month.toString().padLeft(2, '0');
  final h = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final mi = local.minute.toString().padLeft(2, '0');
  final sfx = local.hour < 12 ? s.am : s.pm;
  return '$d/$mo · $h:$mi $sfx';
}

/// The order status as a tinted chip with a dot, so a shop owner reads the
/// state at a glance instead of parsing a grey word.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});

  final StoreOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      StoreOrderStatus.preparing => (
        const Color(0xFFB45309),
        const Color(0xFFFEF3C7),
      ),
      StoreOrderStatus.onTheWay => (
        const Color(0xFF1D4ED8),
        const Color(0xFFDBEAFE),
      ),
      StoreOrderStatus.delivered => (
        const Color(0xFF047857),
        const Color(0xFFD1FAE5),
      ),
      StoreOrderStatus.canceled => (
        const Color(0xFFB91C1C),
        const Color(0xFFFEE2E2),
      ),
    };
    return Container(
      key: Key('order-status-${status.wire}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              status.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The orders tab: a short sales summary over the orders already loaded, then
/// the table itself.
class OrdersTab extends StatelessWidget {
  const OrdersTab({super.key, required this.state});

  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    if (state.orders.isEmpty) {
      return EmptyStatePanel(
        key: const Key('empty-orders'),
        icon: Icons.receipt_long_outlined,
        title: s.noOrders,
        hint: s.noOrdersHint,
      );
    }
    final cubit = context.read<StoreAdminCubit>();
    return Column(
      children: [
        SalesSummary(orders: state.orders),
        Expanded(
          child: TablePage(
            header: [
              Expanded(child: HeaderCell(s.orderHeader)),
              HeaderCell(s.totalHeader(AppMoney.currency.symbol), width: 110),
              HeaderCell(s.statusHeader, width: 130),
              HeaderCell('', width: 56),
            ],
            rowCount: state.orders.length,
            searchHint: s.searchOrders,
            searchKey: const Key('search-orders'),
            searchText: (i) {
              final o = state.orders[i];
              return '${o.number} ${o.status.label} ${o.total}';
            },
            rowBuilder: (context, i) {
              final o = state.orders[i];
              final details = <String>[
                s.itemsCount(o.itemCount),
                if (o.placedOn.isNotEmpty) placedLabel(o.placedOn, s),
                if (o.etaLabel.isNotEmpty) o.etaLabel,
                if (o.couponCode != null && o.couponCode!.isNotEmpty)
                  s.coupon(o.couponCode!),
              ].join(' · ');
              return PanelRow(
                key: Key('order-${o.orderId}'),
                last: i == state.orders.length - 1,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NameCell(s.orderNumber(o.number)),
                        Text(
                          details,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8A93A8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  BodyCell(moneyLabel(o.total), width: 110),
                  SizedBox(
                    width: 130,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OrderStatusChip(status: o.status),
                    ),
                  ),
                  SizedBox(
                    width: 56,
                    child: o.status.next.isEmpty
                        ? const SizedBox.shrink()
                        : PopupMenuButton<StoreOrderStatus>(
                            key: Key('status-${o.orderId}'),
                            tooltip: s.changeOrderStatus,
                            onSelected: (s) =>
                                cubit.setOrderStatus(o.orderId, s),
                            itemBuilder: (_) => [
                              for (final s in o.status.next)
                                PopupMenuItem(value: s, child: Text(s.label)),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
