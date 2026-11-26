import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_reminders_config.dart';
import '../cubit/booking_reminders_cubit.dart';
import '../widgets/reminders_format.dart';

/// تذكيرات المواعيد (design b9): the three reminder cards with their
/// switches and حجوزاتك الجاية. Pure UI (rule 12).
class BookingRemindersScreen extends StatelessWidget {
  const BookingRemindersScreen(
      {super.key, required this.config, required this.userId});

  final BookingRemindersConfig config;
  final String userId;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('تذكيرات المواعيد')),
        body: SafeArea(
          child: BlocBuilder<BookingRemindersCubit, BookingRemindersState>(
            builder: (context, state) {
              final view = state.view;
              if (state.status == BookingRemindersStatus.failure) {
                return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
              }
              if (view == null) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<BookingRemindersCubit>();
              final options = view.options
                  .where((o) =>
                      config.travelAlertEnabled || o.key != 'travelAlert')
                  .toList();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final o in options)
                    Card(
                      child: SwitchListTile(
                        value: o.enabled,
                        onChanged: (v) => cubit.toggle(userId, o.key, v),
                        title: Text(o.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.channel,
                                style: const TextStyle(fontSize: 12)),
                            Text(o.description,
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
                  if (state.upcoming.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    const Text('حجوزاتك الجاية',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 8),
                    for (final u in state.upcoming)
                      Card(
                        child: ListTile(
                          title: Text(u.title,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text(u.whenLabel),
                          trailing: Text(
                              remindersCountLabel(view.enabledCount),
                              style: const TextStyle(fontSize: 12)),
                        ),
                      ),
                  ],
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(state.errorMessage!,
                        style: const TextStyle(color: Colors.red)),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
