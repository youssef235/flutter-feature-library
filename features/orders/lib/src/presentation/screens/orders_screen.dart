import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/checkout_sections.dart';

/// The orders screen (design restaurant/r12): جارية / سابقة tabs with
/// order cards. Arabic-first RTL, pure UI (rule 12).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.onOpenOrder});

  /// Host navigation to the order detail screen.
  final ValueChanged<Order> onOpenOrder;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('طلباتي'),
            centerTitle: true,
            bottom: const TabBar(
              tabs: [Tab(text: 'جارية'), Tab(text: 'سابقة')],
            ),
          ),
          body: SafeArea(
            child: BlocBuilder<OrdersCubit, OrdersState>(
              builder: (context, state) {
                if (state.status == OrdersStatus.loading ||
                    state.status == OrdersStatus.initial) {
                  return const Center(child: CircularProgressIndicator());
                }
                return TabBarView(
                  children: [
                    _OrderList(orders: state.ongoing, onOpen: onOpenOrder),
                    _OrderList(orders: state.past, onOpen: onOpenOrder),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.onOpen});

  final List<Order> orders;
  final ValueChanged<Order> onOpen;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return const Center(child: Text('مفيش طلبات هنا لسه'));
    }
    return ListView(
      children: [
        for (final order in orders)
          OrderCard(order: order, onTap: () => onOpen(order)),
      ],
    );
  }
}
