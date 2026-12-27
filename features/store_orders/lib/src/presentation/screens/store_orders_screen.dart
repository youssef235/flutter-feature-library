import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_order.dart';
import '../../store_orders_strings.dart';
import '../cubit/store_orders_cubit.dart';

/// The app's digits, from its own language setting.
String arabicDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String formatPrice(num price) => AppMoney.price(price);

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
  return ContentImage(
    imageUrl: url,
    iconKey: 'catalog',
    color: Midnight.muted,
    iconSize: 20,
    fallback: icon,
  );
}

/// The s11 orders screen: the طلباتي header, the tab chips
/// (الكل / قيد التوصيل / تم التسليم / ملغية) and the order cards.
/// Pure UI (rule 12).
class StoreOrdersScreen extends StatelessWidget {
  const StoreOrdersScreen({
    super.key,
    required this.userId,
    this.showCanceledTab = true,
    this.onOrderTap,
    this.onPrescriptionTap,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final StoreOrdersStrings? strings;

  final String userId;

  /// Mirrors StoreOrdersConfig.showCanceledTab (rule 9).
  final bool showCanceledTab;

  /// Host hook for the card tap (defaults to opening the tracking
  /// timeline inside this feature).
  final void Function(String orderNumber)? onOrderTap;

  /// Host hook for the «ارفع صورة الروشتة» button. The host owns the
  /// prescription route (another feature), so the card only says which
  /// order asked; no hook means no button, and an app without the
  /// prescription feature never shows one.
  final void Function(StoreOrder order)? onPrescriptionTap;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreOrdersStrings.forAppLanguage;
    final tabs = StoreOrdersTab.values
        .where((t) => showCanceledTab || t != StoreOrdersTab.canceled)
        .toList(growable: false);
    return BlocBuilder<StoreOrdersCubit, StoreOrdersState>(
      builder: (context, state) {
        final cubit = context.read<StoreOrdersCubit>();
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              MidnightAppBar(title: s.myOrders),
              // Every tab stays on screen at phone width: a scrolled row hid
              // the delivered tab, so an order the shop had already delivered
              // could not be reached without discovering a sideways swipe.
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Six English tabs in one row on a narrow phone shrank
                    // each label to a few pixels. When the labels do not fit
                    // at full size, the row becomes two rows that do.
                    if (_needsWrap(context, s, tabs, constraints.maxWidth)) {
                      return Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final tab in tabs)
                            _TabBox(
                              label: s.tabLabel(tab),
                              selected: tab == state.tab,
                              onTap: () => cubit.selectTab(userId, tab),
                              autoWidth: true,
                            ),
                        ],
                      );
                    }
                    return Row(
                      children: [
                        for (var i = 0; i < tabs.length; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: _TabBox(
                              label: s.tabLabel(tabs[i]),
                              selected: tabs[i] == state.tab,
                              onTap: () => cubit.selectTab(userId, tabs[i]),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _AutoLoad(
                  userId: userId,
                  child: _body(context, state, cubit, s),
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
    StoreOrdersStrings s,
  ) {
    if (state.status == StoreOrdersStatus.loading ||
        state.status == StoreOrdersStatus.idle) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == StoreOrdersStatus.failure) {
      return ErrorRetry(
        message: state.errorMessage ?? s.error,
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
            // Which filter is showing, in the words of the chip that was
            // pressed: with one message for every tab, pressing «بانتظار
            // الدفع» on an empty list answered with the same screen it was
            // already on, and the customer could not tell it did anything.
            title: state.tab == StoreOrdersTab.all
                ? s.emptyAll
                : s.emptyTab(s.tabLabel(state.tab)),
            message: s.emptyMessage,
            hint: s.emptyHint,
            actionLabel: s.emptyAction,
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
          s: s,
          order: order,
          onTap: () => onOrderTap != null
              ? onOrderTap!(order.number)
              : cubit.openTracking(userId, order.number),
          onPrescription: onPrescriptionTap == null
              ? null
              : () => onPrescriptionTap!(order),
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
  const _OrderCard({
    this.s,
    required this.order,
    required this.onTap,
    this.onPrescription,
  });

  /// Null reads the app's own language.
  final StoreOrdersStrings? s;
  final StoreOrder order;
  final VoidCallback onTap;

  /// Null when the host has no prescription feature to open.
  final VoidCallback? onPrescription;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreOrdersStrings.forAppLanguage;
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
                    t.orderNumber(AppMoney.code(order.number)),
                    style: MidnightType.bodyStrong.copyWith(
                      color: Midnight.ink,
                    ),
                  ),
                ),
                _StatusBadge(
                  label: PlatformStatus.of(order.statusLabel),
                  style: order.badgeStyle,
                ),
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
                    PlatformText.of(order.etaLabel),
                    style: MidnightType.label.copyWith(color: Midnight.muted),
                  ),
                ),
                Text(
                  formatPrice(order.total),
                  style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
                ),
              ],
            ),
            // A canceled order takes no photo: the pharmacy will not fill it.
            if (onPrescription != null &&
                order.status != StoreOrderStatus.canceled) ...[
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: Key('orders.prescription.upload.${order.number}'),
                  onPressed: onPrescription,
                  icon: const Icon(Icons.upload_file, size: 16),
                  label: Text(
                    t.uploadPrescription,
                    style: MidnightType.label.copyWith(
                      color: Midnight.action,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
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
        color: moving ? Midnight.action : Midnight.muted,
        fontWeight: moving ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

/// True when the labels, at the size the tabs draw them, are wider than the
/// row: six English labels on a phone, but not the shorter Arabic ones.
bool _needsWrap(
  BuildContext context,
  StoreOrdersStrings s,
  List<StoreOrdersTab> tabs,
  double available,
) {
  final style = MidnightType.label.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  // The share one tab gets in a single row, less the room it spends on its
  // own border and padding.
  final share = (available - 6.0 * (tabs.length - 1)) / tabs.length - 8;
  for (final tab in tabs) {
    final painter = TextPainter(
      text: TextSpan(text: s.tabLabel(tab), style: style),
      textDirection: direction,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final tooWide = painter.width > share;
    painter.dispose();
    if (tooWide) return true;
  }
  return false;
}

/// One orders tab: a hairline square that fills its share of the row, the
/// label scaled down rather than clipped when the phone is narrow.
class _TabBox extends StatelessWidget {
  const _TabBox({
    required this.label,
    required this.selected,
    required this.onTap,
    this.autoWidth = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// A tab that takes the width its label needs, for the wrapped row.
  final bool autoWidth;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        // A wrapped tab hugs its label; a full-width one centres in its share.
        alignment: autoWidth ? null : Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: autoWidth ? 10 : 4),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? Midnight.action : Midnight.line),
        ),
        child: autoWidth
            ? Text(
                label,
                maxLines: 1,
                style: MidnightType.label.copyWith(
                  fontSize: 12,
                  color: selected ? Midnight.action : Midnight.muted,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: MidnightType.label.copyWith(
                    fontSize: 12,
                    color: selected ? Midnight.action : Midnight.muted,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
      ),
    );
  }
}
