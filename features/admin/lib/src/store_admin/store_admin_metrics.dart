import 'package:material_ui/material_ui.dart';

import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_layout.dart';
import 'store_admin_strings.dart';

/// The four numbers an owner looks at first, above every dashboard tab.
class MetricsStrip extends StatelessWidget {
  const MetricsStrip({required this.state});

  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    final s = StoreAdminStrings.forAppLanguage;
    final revenue = activeRevenue(state.orders);
    final cards = <_Metric>[
      _Metric(
        s.products,
        '${state.products.length}',
        s.inCatalog,
        Icons.inventory_2_outlined,
      ),
      _Metric(
        s.sections,
        '${state.categories.length}',
        s.sectionUnit,
        Icons.category_outlined,
      ),
      _Metric(
        s.orders,
        '${state.orders.length}',
        s.orderUnit,
        Icons.receipt_long_outlined,
      ),
      _Metric(
        s.totalSales,
        moneyLabel(revenue),
        s.revenueHint,
        Icons.payments_outlined,
        highlight: true,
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
                    child: _MetricCard(metric: c, highlight: c.highlight),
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
  const _Metric(
    this.label,
    this.value,
    this.hint,
    this.icon, {
    this.highlight = false,
  });
  final String label;
  final bool highlight;
  final String value;
  final String hint;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric, this.highlight = false});

  final _Metric metric;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFF2F6FF) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDFE7F6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x142457E6),
            blurRadius: 12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(metric.icon, size: 16, color: scheme.primary),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  metric.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF5A647C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            metric.value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              height: 1.1,
              color: highlight ? scheme.primary : const Color(0xFF0E1220),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metric.hint,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: Color(0xFF8A93A8)),
          ),
        ],
      ),
    );
  }
}
