import '../../domain/entities/reminders.dart';
import '../../domain/repositories/booking_reminders_repository.dart';

/// Offline reminders with the backend defaults (all switches on).
final class FakeBookingRemindersRepository
    implements BookingRemindersRepository {
  static const _delay = Duration(milliseconds: 50);

  bool _dayBefore = true;
  bool _twoHours = true;
  bool _travel = true;

  RemindersView _view() => RemindersView(
        enabledCount: (_dayBefore ? 1 : 0) + (_twoHours ? 1 : 0) + (_travel ? 1 : 0),
        options: [
          ReminderOption(
              key: 'dayBefore',
              title: 'تذكير قبل الموعد بيوم',
              channel: 'إشعار + رسالة واتساب',
              description: 'بيوصلك قبل الموعد بـ ٢٤ ساعة.',
              enabled: _dayBefore),
          ReminderOption(
              key: 'twoHours',
              title: 'تذكير قبل الموعد بساعتين',
              channel: 'إشعار فقط',
              description: 'معاك وقت تجهز وتتحرك.',
              enabled: _twoHours),
          ReminderOption(
              key: 'travelAlert',
              title: 'تنبيه وقت التحرك',
              channel: 'حسب المسافة والزحمة',
              description: 'بنحسب وقت وصولك للمكان وننبهك تمشي إمتى بالظبط.',
              enabled: _travel),
        ],
      );

  @override
  Future<RemindersView> load(String userId) async {
    await Future<void>.delayed(_delay);
    return _view();
  }

  @override
  Future<RemindersView> update(String userId,
      {required bool dayBefore,
      required bool twoHours,
      required bool travelAlert}) async {
    await Future<void>.delayed(_delay);
    _dayBefore = dayBefore;
    _twoHours = twoHours;
    _travel = travelAlert;
    return _view();
  }
}
