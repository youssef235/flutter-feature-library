import 'package:app_core/app_core.dart';

import '../../domain/entities/reminders.dart';
import '../../domain/repositories/booking_reminders_repository.dart';
import '../dto/reminders_dto.dart';

/// Reminders against `/api/v1/booking-reminders/{userId}`.
final class SpringBootBookingRemindersRepository
    implements BookingRemindersRepository {
  const SpringBootBookingRemindersRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<RemindersView> load(String userId) async {
    try {
      final json = await _apiClient.getJson('booking-reminders/$userId');
      return RemindersDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw BookingRemindersException('server', e.message);
    }
  }

  @override
  Future<RemindersView> update(
    String userId, {
    required bool dayBefore,
    required bool twoHours,
    required bool travelAlert,
  }) async {
    try {
      final json = await _apiClient.putJson(
        'booking-reminders/$userId',
        body: RemindersDto.requestJson(
          dayBefore: dayBefore,
          twoHours: twoHours,
          travelAlert: travelAlert,
        ),
      );
      return RemindersDto.fromJson(json).view;
    } on ApiException catch (e) {
      throw BookingRemindersException('server', e.message);
    }
  }
}
