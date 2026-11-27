import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_reminders_config.dart';
import '../cubit/booking_reminders_cubit.dart';
import '../widgets/reminders_format.dart';

/// تذكيرات المواعيد (design b9): the three reminder cards with their
/// switches and حجوزاتك الجاية. Pure UI (rule 12).
class BookingRemindersScreen extends StatelessWidget {
  const BookingRemindersScreen({
    super.key,
    required this.config,
    required this.userId,
  });

  final BookingRemindersConfig config;
  final String userId;

  static const _icons = {
    'dayBefore': Icons.notifications_none,
    'twoHours': Icons.schedule,
    'travelAlert': Icons.place_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: Column(
          children: [
            const MidnightAppBar(title: 'تذكيرات المواعيد'),
            Expanded(
              child: BlocBuilder<BookingRemindersCubit, BookingRemindersState>(
                builder: (context, state) {
                  final view = state.view;
                  if (state.status == BookingRemindersStatus.failure) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? 'حصل خطأ',
                        style: TextStyle(color: Midnight.muted),
                      ),
                    );
                  }
                  if (view == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final cubit = context.read<BookingRemindersCubit>();
                  final options = view.options
                      .where(
                        (o) =>
                            config.travelAlertEnabled || o.key != 'travelAlert',
                      )
                      .toList();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      for (final o in options)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GlassCard(
                            radius: 18,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 38,
                                      height: 38,
                                      decoration: BoxDecoration(
                                        color: MidnightTint.sky.acc.withValues(
                                          alpha: 0.141,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _icons[o.key] ??
                                            Icons.notifications_none,
                                        size: 18,
                                        color: _sky,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            o.title,
                                            style: TextStyle(
                                              color: Midnight.ink,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            o.channel,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: Midnight.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: Transform.scale(
                                        scale: .8,
                                        child: Switch(
                                          value: o.enabled,
                                          onChanged: (v) =>
                                              cubit.toggle(userId, o.key, v),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  o.description,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: Midnight.label,
                                    height: 1.7,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (state.upcoming.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Padding(
                          padding: EdgeInsets.only(bottom: 11),
                          child: Text(
                            'حجوزاتك الجاية',
                            style: TextStyle(
                              color: Midnight.ink,
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        for (final u in state.upcoming)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: GlassCard(
                              radius: 17,
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                14,
                                12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      color: MidnightTint.sky.acc.withValues(
                                        alpha: 0.141,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      u.title.contains('حلاقة')
                                          ? Icons.content_cut
                                          : Icons.calendar_month_outlined,
                                      size: 20,
                                      color: _sky,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          u.title,
                                          style: TextStyle(
                                            color: Midnight.ink,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                          ),
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          u.whenLabel,
                                          style: TextStyle(
                                            fontSize: 9.5,
                                            color: Midnight.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: MidnightTint.sky.acc.withValues(
                                        alpha: 0.141,
                                      ),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Text(
                                      remindersCountLabel(view.enabledCount),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: _sky,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                      if (state.errorMessage != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          state.errorMessage!,
                          style: const TextStyle(color: Color(0xFFF87171)),
                        ),
                      ],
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
