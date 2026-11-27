import 'package:app_core/app_core.dart';

import '../../domain/entities/chat.dart';
import '../../domain/repositories/booking_chat_repository.dart';
import '../dto/chat_dto.dart';

/// Chat against `/api/v1/booking-chat/{userId}`.
final class SpringBootBookingChatRepository implements BookingChatRepository {
  const SpringBootBookingChatRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<ChatThread> load(String userId) async {
    try {
      return ChatDto.fromJson(await _apiClient.getJson('booking-chat/$userId'));
    } on ApiException catch (e) {
      throw BookingChatException(e.message);
    }
  }

  @override
  Future<ChatThread> send(String userId, String text) async {
    try {
      return ChatDto.fromJson(
        await _apiClient.postJson('booking-chat/$userId', body: {'text': text}),
      );
    } on ApiException catch (e) {
      throw BookingChatException(e.message);
    }
  }
}
