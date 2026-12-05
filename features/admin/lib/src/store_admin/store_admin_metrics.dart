import 'package:material_ui/material_ui.dart';

import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_layout.dart';

/// The four numbers an owner looks at first, above every dashboard tab.
class MetricsStrip extends StatelessWidget {
  const MetricsStrip({required this.state});

  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    final revenue = activeRevenue(state.orders);
    final cards = <_Metric>[
      _Metric(
        'منتجات',
        '${state.products.length}',
        'في الكتالوج',
        Icons.inventory_2_outlined,
      ),
      _Metric(
        'أقسام',
        '${state.categories.length}',
        'قسم',
        Icons.category_outlined,
      ),
      _Metric(
        'طلبات',
        '${state.orders.length}',
        'طلب',
        Icons.receipt_long_outlined,
      ),
      _Metric(
        'إجمالي المبيعات',
        moneyLabel(revenue),
        'جنيه من الطلبات، بدون الملغي',
        Icons.payments_outlined,
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: panelWrap(
        LayoutBuilder(
          builder: (context, box) {
            final perRow = box.maxWidth >= 720 ? 4 : 2;
            final width = (box.maxWidth - 12 * (perRow - 1)) / perRow;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in cards)
                  SizedBox(
                    width: width,
                    child: _MetricCard(metric: c),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Metric {
  const _Metric(this.label, this.value, this.hint, this.icon);
  final String label;
  final String value;
  final String hint;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE7E7EF)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(metric.icon, size: 15, color: const Color(0xFF8B5CF6)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                metric.label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B7280),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          metric.value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF111827),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          metric.hint,
          style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
        ),
      ],
    ),
  );
}
