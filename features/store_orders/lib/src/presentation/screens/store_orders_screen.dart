import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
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
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return '${arabicDigits(grouped)} ج';
}

Color get _violet => MidnightTint.violet.acc;

/// Product thumbnail icon from the catalog id (local, rule 11).
IconData storeOrderProductIcon(String id) {
  if (id.contains('watch')) return Icons.watch_outlined;
  if (id.contains('buds') || id.contains('head')) return Icons.headphones;
  if (id.contains('tee') || id.contains('shirt') || id.contains('hood')) {
    return Icons.checkroom;
  }
  if (id.contains('bag')) return Icons.shopping_bag_outlined;
  return Icons.snowshoeing;
}

Widget _thumb(StoreOrder order, int i, String id) {
  final url = i < order.productImageUrls.length
      ? order.productImageUrls[i]
      : null;
  final icon = Center(
    child: Icon(storeOrderProductIcon(id), size: 22, color: _violet),
  );
  if (url == null || url.isEmpty) return icon;
  return Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (_, _, _) => icon,
    loadingBuilder: (_, child, p) => p == null ? child : icon,
  );
}

/// The s11 orders screen: the طلباتي header, the tab chips
/// (الكل / قيد التوصيل / اتسلمت / ملغية) and the order cards.
/// Pure UI (rule 12).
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
    return BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
      builder: (context, state) {
        final cubit = context.read<StoreOrdersCubit>();
        return MidnightScaffold(
          tint: MidnightTint.violet,
          child: Column(
            children: [
              const MidnightAppBar(title: 'طلباتي'),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: tabs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final tab = tabs[i];
                    final selected = tab == state.tab;
                    return GestureDetector(
                      onTap: () => cubit.selectTab(userId, tab),
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: selected
                              ? MidnightTint.violet.acc.withValues(alpha: 0.180)
                              : Midnight.glass2,
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: selected
                                ? MidnightTint.violet.acc.withValues(
                                    alpha: 0.502,
                                  )
                                : Midnight.line,
                          ),
                        ),
                        child: Text(
                          tab.arabicLabel,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: selected ? Midnight.ink : Midnight.muted,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _AutoLoad(
                  userId: userId,
                  child: _body(context, state, cubit),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _body(
    BuildContext context,
    StoreOrdersState state,
    StoreOrdersCubit cubit,
  ) {
    if (state.status == StoreOrdersStatus.loading ||
        state.status == StoreOrdersStatus.idle) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == StoreOrdersStatus.failure) {
      return ErrorRetry(
        message: state.errorMessage ?? 'حصل خطأ',
        onRetry: context.read<StoreOrdersCubit>().retry,
      );
    }
    if (state.orders.isEmpty) {
      // Capped so the block and its button read like a card on a wide
      // screen instead of a button stretched across 1400px.
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: EmptyState(
            keyName: 'orders.empty',
            icon: Icons.receipt_long_outlined,
            title: 'لسه مفيش طلبات',
            message: 'أول ما تطلب حاجة هتلاقيها هنا ومتابعة توصيلها.',
            hint: 'ارجع للمتجر واختار اللي يعجبك.',
            actionLabel: 'ارجع للمتجر',
            onAction: () => ShellHome.backToHome(context),
            badge: true,
          ),
        ),
      );
    }
    return ListView.separated(
      padding: AppFrameInsets.list(context, top: 0, bottom: 20),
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

/// Asks for the list the first time the screen opens in the idle state.
/// A host that never called `loadFor` (an embedded preview without an app
/// session, a deep link) used to leave the spinner up forever.
class _AutoLoad extends StatefulWidget {
  const _AutoLoad({required this.userId, required this.child});

  final String userId;
  final Widget child;

  @override
  State<_AutoLoad> createState() => _AutoLoadState();
}

class _AutoLoadState extends State<_AutoLoad> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final cubit = context.read<StoreOrdersCubit>();
      if (cubit.state.status == StoreOrdersStatus.idle) {
        cubit.loadFor(widget.userId);
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final StoreOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: onTap,
      radius: 18,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'طلب رقم ${order.number}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Midnight.ink,
                  ),
                ),
              ),
              _StatusBadge(label: order.statusLabel, style: order.badgeStyle),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final entry in order.productIds.take(3).indexed) ...[
                Container(
                  width: 44,
                  height: 44,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1433),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: _thumb(order, entry.$1, entry.$2),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  order.etaLabel,
                  style: TextStyle(fontSize: 10.5, color: Midnight.muted),
                ),
              ),
              Text(
                formatPrice(order.total),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: _violet,
                ),
              ),
            ],
          ),
        ],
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
      'way' => MidnightTint.sky.acc,
      'prep' => MidnightTint.amber.acc,
      _ => SemanticColors.success,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9.5,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
