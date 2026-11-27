import 'package:app_core/app_core.dart';

import '../../domain/entities/support_message.dart';
import '../../domain/repositories/support_repository.dart';
import '../dto/support_dto.dart';

/// Support repository against the platform backend
/// (`/api/v1/support/{userId}/messages`).
final class SpringBootSupportRepository implements SupportRepository {
  const SpringBootSupportRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  SupportException _failure(ApiException e) =>
      SupportException('server', e.message);

  @override
  Future<List<SupportMessage>> conversation(String userId) async {
    try {
      final json = await _apiClient.getJson('support/$userId/messages');
      return SupportConversationDto.fromJson(json).messages;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<SupportSendOutcome> send(String userId, String body) async {
    try {
      final json = await _apiClient.postJson(
        'support/$userId/messages',
        body: {'body': body},
      );
      final dto = SupportSendDto.fromJson(json);
      return SupportSendOutcome(message: dto.message, reply: dto.reply);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
