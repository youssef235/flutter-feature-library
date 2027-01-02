import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_reminders_config.dart';
import '../cubit/booking_reminders_cubit.dart';
import '../widgets/reminders_format.dart';
import '../../booking_reminders_strings.dart';

/// تذكيرات المواعيد (design b9): the three reminder cards with their
/// switches and حجوزاتك الجاية. Pure UI (rule 12).
/// The glyph a reminder's title stands for, in either language: an English
/// app's «Haircut» used to get the calendar glyph while the Arabic word got
/// the scissors.
IconData reminderIcon(String title) {
  if (saysWord(title, ['حلاقة', 'haircut', 'barber', 'hair'])) {
    return Icons.content_cut;
  }
  return Icons.calendar_month_outlined;
}

class BookingRemindersScreen extends StatelessWidget {
  const BookingRemindersScreen({
    super.key,
    required this.config,
    required this.userId,
    this.strings,
  });

  final BookingRemindersConfig config;
  final String userId;

  /// Null reads the app's own language at build time.
  final BookingRemindersStrings? strings;

  BookingRemindersStrings get _s =>
      strings ?? BookingRemindersStrings.forAppLanguage;

  static const _icons = {
    'dayBefore': Icons.notifications_none,
    'twoHours': Icons.schedule,
    'travelAlert': Icons.place_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.app,
      child: SafeArea(
        child: Column(
          children: [
            MidnightAppBar(title: _s.title),
            Expanded(
              child: BlocBuilder<BookingRemindersCubit, BookingRemindersState>(
                builder: (context, state) {
                  final view = state.view;
                  if (state.status == BookingRemindersStatus.failure) {
                    return ErrorRetry(
                      message: state.errorMessage ?? _s.error,
                      onRetry: context.read<BookingRemindersCubit>().retry,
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
                                        color: Midnight.action.withValues(
                                          alpha: 0.141,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _icons[o.key] ??
                                            Icons.notifications_none,
                                        size: 18,
                                        color: _accent,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppMoney.serverText(o.title),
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
                                              fontSize: 11,
                                              color: Midnight.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // No switch on a reminder that is not
                                    // delivered: a toggle that promises a
                                    // message nobody gets is the defect.
                                    if (o.available)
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
                                      )
                                    else
                                      Container(
                                        key: Key('reminder.soon.${o.key}'),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Midnight.action.withValues(
                                            alpha: .12,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          _s.soon,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: Midnight.action,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  AppMoney.serverText(o.description),
                                  style: TextStyle(
                                    fontSize: 11,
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
                            _s.upcoming,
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
                                      color: Midnight.action.withValues(
                                        alpha: 0.141,
                                      ),
                                      borderRadius: BorderRadius.circular(13),
                                    ),
                                    child: Icon(
                                      reminderIcon(u.title),
                                      size: 20,
                                      color: _accent,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppMoney.serverText(u.title),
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
                                            fontSize: 11,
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
                                      color: Midnight.action.withValues(
                                        alpha: 0.141,
                                      ),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Text(
                                      remindersCountLabel(
                                        view.enabledCount,
                                        strings: _s,
                                      ),
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _accent,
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
                          style: const TextStyle(color: SemanticColors.danger),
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

Color get _accent => Midnight.action;
