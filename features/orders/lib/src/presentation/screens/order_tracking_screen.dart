import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';

/// The live tracking screen (design restaurant/r10): courier card plus
/// the four-step timeline. Arabic-first RTL, pure UI (rule 12) - steps,
/// states and time labels all arrive from the domain.
class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تتبع الطلب'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<OrdersCubit, OrdersState>(
            builder: (context, state) {
              final order = state.selected;
              if (order == null) {
                return const Center(child: Text('اختار طلب من السجل'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (order.courier != null)
                    _CourierCard(courier: order.courier!),
                  const SizedBox(height: 16),
                  _Timeline(steps: order.steps),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CourierCard extends StatelessWidget {
  const _CourierCard({required this.courier});

  final Courier courier;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الطيار في الطريق إليك', style: theme.titleMedium),
            const SizedBox(height: 8),
            Text(courier.name, style: theme.bodyLarge),
            Text('★ ${courier.rating}', style: theme.bodyMedium),
            Text(courier.vehicleLabel, style: theme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.steps});

  final List<TrackingStep> steps;

  @override
  Widget build(BuildContext context) {
    if (steps.isEmpty) {
      return const Center(child: Text('مفيش تتبع متاح للطلب ده'));
    }
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final step in steps)
              Padding(
                key: Key('orders.step.${step.label}'),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      switch (step.state) {
                        TrackingStepState.done => Icons.check_circle,
                        TrackingStepState.current =>
                          Icons.radio_button_checked,
                        TrackingStepState.upcoming =>
                          Icons.radio_button_off,
                      },
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        step.label,
                        style: switch (step.state) {
                          TrackingStepState.current => theme.titleSmall,
                          _ => theme.bodyMedium,
                        },
                      ),
                    ),
                    Text(step.timeLabel, style: theme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
