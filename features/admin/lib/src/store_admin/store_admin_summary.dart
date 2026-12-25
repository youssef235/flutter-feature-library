import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';

import 'store_admin.dart';
import 'store_admin_layout.dart';
import 'store_admin_strings.dart';

/// A small read on the orders already loaded: average order, biggest order and
/// how many were canceled. It only reads [orders]; no extra request.
class SalesSummary extends StatelessWidget {
  const SalesSummary({super.key, required this.orders});

  final List<StoreAdminOrder> orders;

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    final active = orders
        .where((o) => o.status != StoreOrderStatus.canceled)
        .toList();
    final canceled = orders.length - active.length;
    final revenue = activeRevenue(active);
    final average = active.isEmpty ? 0.0 : revenue / active.length;
    final biggest = active.isEmpty
        ? 0.0
        : active.map((o) => o.total).reduce((a, b) => a > b ? a : b);

    final items = <(String, String, IconData)>[
      (s.averageOrder, AppMoney.price(average), Icons.trending_up_rounded),
      (s.biggestOrder, AppMoney.price(biggest), Icons.bolt_rounded),
      (s.canceledOrders, '$canceled', Icons.block_outlined),
    ];

    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: panelWrap(
        Container(
          key: const Key('sales-summary'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDFE7F6)),
          ),
          child: Wrap(
            spacing: 32,
            runSpacing: 10,
            children: [
              for (final (label, value, icon) in items)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 15, color: scheme.primary),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF8A93A8),
                          ),
                        ),
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0E1220),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
