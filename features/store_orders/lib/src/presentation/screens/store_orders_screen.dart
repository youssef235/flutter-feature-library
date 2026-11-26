import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../cubit/store_orders_cubit.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
/// Local copy: features never import each other (rule 11).
String arabicDigits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// 4292 -> "٤٬٢٩٢ ج" — the designs' price format.
String formatPrice(num price) {
  final grouped = price.round().toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}٬');
  return '${arabicDigits(grouped)} ج';
}


/// The s11 orders screen: the طلباتي header, the tab chips
/// (الكل / قيد التوصيل / اتسلمت / ملغية) and the order cards.
class StoreOrdersScreen extends StatelessWidget {
  const StoreOrdersScreen({
    super.key,
    required this.userId,
    this.showCanceledTab = true,
    this.onOrderTap,
  });

  final String userId;

  /// Mirrors StoreOrdersConfig.showCanceledTab (rule 9).
  final bool showCanceledTab;

  /// Host hook for the card tap (defaults to opening the tracking
  /// timeline inside this feature).
  final void Function(String orderNumber)? onOrderTap;

  @override
  Widget build(BuildContext context) {
    final tabs = StoreOrdersTab.values
        .where((t) => showCanceledTab || t != StoreOrdersTab.canceled)
        .toList(growable: false);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('طلباتي')),
        body: BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
          builder: (context, state) {
            final cubit = context.read<StoreOrdersCubit>();
            return Column(
              children: [
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: tabs.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final tab = tabs[i];
                      final selected = tab == state.tab;
                      return ChoiceChip(
                        label: Text(tab.arabicLabel),
                        selected: selected,
                        onSelected: (_) =>
                            cubit.selectTab(userId, tab),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(child: _body(context, state, cubit)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StoreOrdersState state,
      StoreOrdersCubit cubit) {
    if (state.status == StoreOrdersStatus.loading ||
        state.status == StoreOrdersStatus.idle) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == StoreOrdersStatus.failure) {
      return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
    }
    if (state.orders.isEmpty) {
      return const Center(child: Text('لسه مفيش طلبات هنا'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final order = state.orders[i];
        return _OrderCard(
          order: order,
          onTap: () => onOrderTap != null
              ? onOrderTap!(order.number)
              : cubit.openTracking(userId, order.number),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final StoreOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('طلب #${order.number}',
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w800)),
                  ),
                  _StatusBadge(
                      label: order.statusLabel,
                      style: order.badgeStyle),
                ],
              ),
              const SizedBox(height: 6),
              Text(order.etaLabel,
                  style:
                      const TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(order.itemsSummary,
                        style: const TextStyle(fontSize: 11)),
                  ),
                  Text(formatPrice(order.total),
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w900)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.style});

  final String label;
  final String style;

  @override
  Widget build(BuildContext context) {
    final color = switch (style) {
      'way' => Colors.orange,
      'prep' => Colors.blueGrey,
      _ => Colors.green,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }
}
