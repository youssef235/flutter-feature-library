import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/my_booking.dart';
import '../../my_bookings_config.dart';
import '../cubit/my_bookings_cubit.dart';
import 'my_booking_detail_screen.dart';

/// حجوزاتي (design b7): the قادمة / سابقة / ملغية tabs and booking
/// cards with إعادة جدولة / إلغاء / احجز تاني actions. Pure UI.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({
    super.key,
    required this.config,
    required this.userId,
  });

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
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: MyBookingDetailScreen(config: config, userId: userId),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'حجوزاتي'),
            Expanded(
              child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                builder: (context, state) {
                  if (state.status == MyBookingsStatus.failure) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? 'حصل خطأ',
                        style: TextStyle(color: Midnight.muted),
                      ),
                    );
                  }
                  if (state.status != MyBookingsStatus.ready) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cubit = context.read<MyBookingsCubit>();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                        child: Row(
                          children: [
                            for (final (tab, label) in _tabs)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 8,
                                ),
                                child: GestureDetector(
                                  onTap: () => cubit.selectTab(tab),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: state.tab == tab
                                          ? MidnightTint.sky.acc.withValues(
                                              alpha: 0.141,
                                            )
                                          : Midnight.glass2,
                                      borderRadius: BorderRadius.circular(13),
                                      border: Border.all(
                                        color: state.tab == tab
                                            ? _sky
                                            : Midnight.line,
                                      ),
                                    ),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: state.tab == tab
                                            ? _sky
                                            : Midnight.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: state.visible.isEmpty
                            ? Center(
                                child: Text(
                                  'مفيش حجوزات هنا',
                                  style: TextStyle(color: Midnight.muted),
                                ),
                              )
                            : ListView(
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  0,
                                  20,
                                  20,
                                ),
                                children: [
                                  for (final b in state.visible)
                                    _BookingCard(
                                      booking: b,
                                      config: config,
                                      onTap: () => _open(context, b),
                                      onReschedule: () =>
                                          cubit.requestReschedule(b.id),
                                      onRate: () => cubit.requestRate(b.id),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color get _sky => MidnightTint.sky.acc;

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.config,
    required this.onTap,
    required this.onReschedule,
    required this.onRate,
  });

  final MyBooking booking;
  final MyBookingsConfig config;
  final VoidCallback onTap;
  final VoidCallback onReschedule;
  final VoidCallback onRate;

  static (Color, Color) _badge(String label) {
    if (label.contains('اتلغى')) {
      return (const Color(0xFFF87171), const Color(0x26F87171));
    }
    if (label.contains('اتعمل')) {
      return (const Color(0xFF4ADE80), const Color(0x264ADE80));
    }
    return (_sky, MidnightTint.sky.acc.withValues(alpha: 0.149));
  }

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _badge(booking.statusLabel);
    Widget action(String label, VoidCallback onPressed, {bool accent = true}) =>
        GestureDetector(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: accent ? _sky : Midnight.muted,
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          radius: 18,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: MidnightTint.sky.acc.withValues(alpha: 0.141),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      booking.title.contains('حلاقة')
                          ? Icons.content_cut
                          : Icons.calendar_month_outlined,
                      size: 22,
                      color: _sky,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.title,
                          style: TextStyle(
                            color: Midnight.ink,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          booking.whenLabel,
                          style: TextStyle(fontSize: 10, color: Midnight.muted),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.statusLabel,
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, color: Midnight.line),
              const SizedBox(height: 11),
              Row(
                children: [
                  if (booking.reschedulable)
                    action('إعادة جدولة', onReschedule),
                  if (booking.cancelable) ...[
                    if (config.cancelEnabled)
                      action('إلغاء', onTap, accent: false),
                  ],
                  if (booking.rateable) action('قيّم', onRate),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      booking.note ?? booking.venueName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10, color: Midnight.muted),
                    ),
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
