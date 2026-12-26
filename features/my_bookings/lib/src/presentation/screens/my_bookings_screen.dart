import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/my_booking.dart';
import '../../my_bookings_config.dart';
import '../../my_bookings_strings.dart';
import '../cubit/my_bookings_cubit.dart';
import 'my_booking_detail_screen.dart';

/// حجوزاتي (design b7): the قادمة / سابقة / ملغية tabs and booking
/// cards with إعادة جدولة / إلغاء / احجز تاني actions. Pure UI.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({
    super.key,
    required this.config,
    required this.userId,
    this.onReminders,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final MyBookingsStrings? strings;

  final MyBookingsConfig config;
  final String userId;

  /// Draws the bell in the bar when a host offers تذكيرات المواعيد.
  final VoidCallback? onReminders;

  List<(MyBookingsTab, String)> _tabs(MyBookingsStrings s) => [
    (MyBookingsTab.upcoming, s.tabUpcoming),
    (MyBookingsTab.past, s.tabPast),
    (MyBookingsTab.canceled, s.tabCanceled),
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
    final s = strings ?? MyBookingsStrings.forAppLanguage;
    return ScreenRefresh(
      onRefresh: () => context.read<MyBookingsCubit>().refresh(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        child: SafeArea(
          child: Column(
            children: [
              MidnightAppBar(
                title: s.title,
                trailing: onReminders == null
                    ? null
                    : IconButton(
                        key: const Key('bookings.reminders'),
                        tooltip: s.reminders,
                        onPressed: onReminders,
                        icon: Icon(
                          Icons.notifications_none,
                          color: Midnight.ink,
                        ),
                      ),
              ),
              Expanded(
                child: BlocBuilder<MyBookingsCubit, MyBookingsState>(
                  builder: (context, state) {
                    if (state.status == MyBookingsStatus.failure) {
                      return ErrorRetry(
                        message: state.errorMessage ?? s.error,
                        onRetry: context.read<MyBookingsCubit>().retry,
                      );
                    }
                    if (state.status != MyBookingsStatus.ready) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final cubit = context.read<MyBookingsCubit>();
                    return Column(
                      children: [
                        // b7: a row of chips, not an underline — 9 radius,
                        // 10.5/700, the chosen one on the tint's soft colour.
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                          child: Row(
                            children: [
                              for (final (tab, label) in _tabs(s)) ...[
                                GestureDetector(
                                  key: Key('bookings.tab.$tab'),
                                  onTap: () => cubit.selectTab(tab),
                                  behavior: HitTestBehavior.opaque,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 13,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: state.tab == tab
                                          ? MidnightTint.app.soft
                                          : Midnight.ink.withValues(alpha: .04),
                                      borderRadius: BorderRadius.circular(9),
                                      border: Border.all(
                                        color: state.tab == tab
                                            ? MidnightTint.app.acc.withValues(
                                                alpha: .5,
                                              )
                                            : Midnight.line,
                                      ),
                                    ),
                                    child: Text(
                                      label,
                                      style: MidnightType.bodyStrong.copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: state.tab == tab
                                            ? MidnightTint.app.acc
                                            : Midnight.muted,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                        Expanded(
                          child: state.visible.isEmpty
                              ? Center(
                                  child: Text(
                                    s.empty,
                                    style: MidnightType.body.copyWith(
                                      color: Midnight.muted,
                                    ),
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
      ),
    );
  }
}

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

  Color _statusColor(String label) {
    final t = MyBookingsStrings.forAppLanguage;
    if (label == t.statusCanceled) return Midnight.action;
    if (label == t.statusCompleted) return Midnight.muted;
    return Midnight.ink;
  }

  @override
  Widget build(BuildContext context) {
    Widget action(String label, VoidCallback onPressed, {bool accent = true}) =>
        // A card row holds several actions: each one needs its own name, or
        // the whole card becomes a single unlabelled target and a screen
        // reader cannot tell «قيّم» from «إلغاء».
        Semantics(
          label: label,
          button: true,
          // The name lives on the node, the tap on both the node (screen
          // readers) and the gesture detector (a finger).
          onTap: onPressed,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: onPressed,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 16),
              child: Text(
                label,
                style: MidnightType.label.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: accent ? Midnight.action : Midnight.muted,
                ),
              ),
            ),
          ),
        );
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      // b7: a 14-radius card, 20 from the sides, 9 apart.
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(MidnightAppRadius.card),
          border: Border.all(color: Midnight.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  key: Key('bookings.card.tile.${booking.id}'),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Midnight.ink.withValues(alpha: .06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.event_available,
                    size: 20,
                    color: Midnight.muted,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.title,
                        overflow: TextOverflow.ellipsis,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        // The server writes the date and the clock in Arabic
                        // digits; a number follows the app's language.
                        AppMoney.normalizeDigits(booking.whenLabel),
                        style: MidnightType.label.copyWith(
                          color: Midnight.muted,
                          fontSize: 11,
                        ),
                      ),
                      if (booking.badge != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          booking.badge!,
                          style: MidnightType.label.copyWith(
                            color: Midnight.action,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(
                      booking.statusText,
                    ).withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    booking.statusText,
                    style: MidnightType.bodyStrong.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _statusColor(booking.statusText),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: Midnight.line)),
              ),
              child: Row(
                children: [
                  if (booking.reschedulable)
                    action(
                      MyBookingsStrings.forAppLanguage.reschedule,
                      onReschedule,
                    ),
                  if (booking.cancelable && config.cancelEnabled)
                    action(
                      MyBookingsStrings.forAppLanguage.cancel,
                      onTap,
                      accent: false,
                    ),
                  if (booking.rateable)
                    action(MyBookingsStrings.forAppLanguage.rate, onRate)
                  else if (booking.status == 'completed' && booking.reviewed)
                    // Opens the same screen on the review they wrote and the
                    // owner's reply under it.
                    action(
                      MyBookingsStrings.forAppLanguage.yourRating,
                      onRate,
                      accent: false,
                    ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      booking.note == null
                          ? booking.venueName
                          : PlatformText.of(booking.note!),
                      overflow: TextOverflow.ellipsis,
                      style: MidnightType.label.copyWith(
                        color: Midnight.muted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
