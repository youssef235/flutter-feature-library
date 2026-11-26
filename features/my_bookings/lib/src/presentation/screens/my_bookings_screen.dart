import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/my_booking.dart';
import '../../my_bookings_config.dart';
import '../cubit/my_bookings_cubit.dart';
import 'my_booking_detail_screen.dart';

/// حجوزاتي (design b7): the قادمة / سابقة / ملغية tabs and booking
/// cards with إعادة جدولة / إلغاء / احجز تاني actions. Pure UI.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen(
      {super.key, required this.config, required this.userId});

  final MyBookingsConfig config;
  final String userId;

  static const _tabs = [
    (MyBookingsTab.upcoming, 'قادمة'),
    (MyBookingsTab.past, 'سابقة'),
    (MyBookingsTab.canceled, 'ملغية'),
  ];

  void _open(BuildContext context, MyBooking booking) {
    final cubit = context.read<MyBookingsCubit>();
    cubit.openDetail(userId, booking.id);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit,
          child: MyBookingDetailScreen(config: config, userId: userId)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حجوزاتي')),
        body: SafeArea(
          child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
            builder: (context, state) {
              if (state.status == MyBookingsStatus.failure) {
                return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              if (state.status != MyBookingsStatus.ready) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<MyBookingsCubit>();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        for (final (tab, label) in _tabs)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: ChoiceChip(
                              label: Text(label),
                              selected: state.tab == tab,
                              onSelected: (_) => cubit.selectTab(tab),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: state.visible.isEmpty
                        ? const Center(child: Text('مفيش حجوزات هنا'))
                        : ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              for (final b in state.visible)
                                _BookingCard(
                                  booking: b,
                                  config: config,
                                  onTap: () => _open(context, b),
                                ),
                            ],
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard(
      {required this.booking, required this.config, required this.onTap});

  final MyBooking booking;
  final MyBookingsConfig config;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MyBookingsCubit>();
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(booking.title,
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 14)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(booking.statusLabel,
                        style: const TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(booking.whenLabel, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 2),
              Text(booking.venueName,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (booking.note != null) ...[
                const SizedBox(height: 4),
                Text(booking.note!, style: const TextStyle(fontSize: 12)),
              ],
              const SizedBox(height: 8),
              if (booking.cancelable)
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () => cubit.requestReschedule(booking.id),
                      child: const Text('إعادة جدولة'),
                    ),
                    if (config.cancelEnabled) ...[
                      const SizedBox(width: 8),
                      OutlinedButton(
                        onPressed: onTap,
                        child: const Text('إلغاء'),
                      ),
                    ],
                  ],
                )
              else
                OutlinedButton(
                  onPressed: () => cubit.requestRebook(booking.id),
                  child: const Text('احجز تاني'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
