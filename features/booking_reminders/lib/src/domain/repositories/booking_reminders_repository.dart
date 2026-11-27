import '../entities/reminders.dart';

abstract interface class BookingRemindersRepository {
  Future<RemindersView> load(String userId);

  Future<RemindersView> update(
    String userId, {
    required bool dayBefore,
    required bool twoHours,
    required bool travelAlert,
  });
}

final class BookingRemindersException implements Exception {
  const BookingRemindersException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'BookingRemindersException($code): $message';
}
