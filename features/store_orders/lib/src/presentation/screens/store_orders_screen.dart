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

/// 4292 -> "٤٬٢٩٢ ج.م" — one currency format on every screen.
String formatPrice(num price) {
  final grouped = price.round().toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (m) => '${m[1]}٬',
  );
  return '${arabicDigits(grouped)} ج.م';
}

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
    child: Icon(storeOrderProductIcon(id), size: 20, color: Midnight.muted),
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
              // Every tab stays on screen at phone width: a scrolled row hid
              // the delivered tab, so an order the shop had already delivered
              // could not be reached without discovering a sideways swipe.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _TabBox(
                          label: tabs[i].arabicLabel,
                          selected: tabs[i] == state.tab,
                          onTap: () => cubit.selectTab(userId, tabs[i]),
                        ),
                      ),
                    ],
                  ],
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
      separatorBuilder: (_, __) => const SizedBox.shrink(),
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
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Midnight.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'طلب رقم ${order.number}',
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                ),
                _StatusBadge(label: order.statusLabel, style: order.badgeStyle),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final entry in order.productIds.take(3).indexed) ...[
                  Container(
                    width: 44,
                    height: 44,
                    color: Midnight.placeholder,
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
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                ),
                Text(
                  formatPrice(order.total),
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
              ],
            ),
          ],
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
    final moving = style == 'way' || style == 'prep';
    return Text(
      label,
      style: MidnightType.label.copyWith(
        color: moving ? Midnight.accent : Midnight.muted,
        fontWeight: moving ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

/// One orders tab: a hairline square that fills its share of the row, the
/// label scaled down rather than clipped when the phone is narrow.
class _TabBox extends StatelessWidget {
  const _TabBox({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? Midnight.accent : Midnight.line),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: MidnightType.label.copyWith(
              fontSize: 12,
              color: selected ? Midnight.accent : Midnight.muted,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
